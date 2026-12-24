require "net/http"
require "json"

# Fetches commodity prices and stores a CommodityPrice row per commodity.
# Supported commodities come live from API Ninjas; the rest (and any failed
# request) fall back to clearly-labelled simulated data.
class FetchCommodityPrices
  ENDPOINT = "https://api.api-ninjas.com/v1/commodityprice".freeze

  # slug => metadata. `api:` is the API Ninjas name when a live price exists;
  # `base:` is the reference price used to simulate uncovered commodities.
  CATALOG = {
    "sesame"          => { name: "Sesame",          unit: "metric tonne", base: 1_850 },
    "soybeans"        => { name: "Soybeans",        unit: "metric tonne", base: 430 },
    "lithium"         => { name: "Lithium",         unit: "metric tonne", base: 14_000 },
    "gold"            => { name: "Gold",            api: "gold",            unit: "troy ounce", base: 3_600 },
    "silver"          => { name: "Silver",          api: "silver",          unit: "troy ounce", base: 41 },
    "crude_oil"       => { name: "WTI Crude Oil",   api: "crude_oil",       unit: "barrel",     base: 80 },
    "brent_crude_oil" => { name: "Brent Crude Oil", api: "brent_crude_oil", unit: "barrel",     base: 88 }
  }.freeze

  def self.call
    new.call
  end

  def call
    CATALOG.map { |slug, meta| record_price(slug, meta) }
  end

  private

  def record_price(slug, meta)
    data = meta[:api] ? fetch_live(meta[:api]) : nil
    attrs = data ? live_attrs(slug, meta, data) : simulated_attrs(slug, meta)
    CommodityPrice.create!(attrs)
  end

  def fetch_live(api_name)
    return nil if api_key.blank?

    uri = URI("#{ENDPOINT}?name=#{api_name}")
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 5) do |http|
      request = Net::HTTP::Get.new(uri)
      request["X-Api-Key"] = api_key
      http.request(request)
    end

    return nil unless response.is_a?(Net::HTTPSuccess)

    json = JSON.parse(response.body)
    json["price"] ? json : nil
  rescue StandardError
    nil
  end

  def live_attrs(slug, meta, data)
    {
      commodity: slug, name: meta[:name],
      price: data["price"], currency: data["currency_unit"], unit: data["unit"],
      change_24h_percent: data["change_24h_percent"],
      source: "API Ninjas (#{data["exchange"]})", simulated: false, fetched_at: Time.current
    }
  end

  def simulated_attrs(slug, meta)
    drift = ((Date.current.yday % 10) - 5) / 100.0 # deterministic daily -5%..+4%
    {
      commodity: slug, name: meta[:name],
      price: (meta[:base] * (1 + drift)).round(2), currency: "USD", unit: meta[:unit],
      change_24h_percent: (drift * 100).round(2),
      source: "Simulated", simulated: true, fetched_at: Time.current
    }
  end

  def api_key
    ENV["COMMODITY_API_KEY"]
  end
end
