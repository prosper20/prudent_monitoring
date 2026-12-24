namespace :commodity do
  desc "Fetch latest commodity prices from external sources"
  task refresh: :environment do
    prices = FetchCommodityPrices.call
    live = prices.reject(&:simulated).size
    puts "Recorded #{prices.size} commodity prices (#{live} live, #{prices.size - live} simulated)."
  end
end
