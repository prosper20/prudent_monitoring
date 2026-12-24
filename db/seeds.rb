# Idempotent seed data. Mirrors the sample transactions from the brief and
# creates one login per role (plus a second investor to demonstrate data
# separation). Run with: bin/rails db:seed

PASSWORD = "password"

puts "Clearing existing data..."
# Children first to satisfy foreign keys. destroy_all on reports purges their
# attached evidence too.
Recommendation.delete_all
RiskAlert.delete_all
MonitoringReport.destroy_all
Repayment.delete_all
Milestone.delete_all
Deal.delete_all
User.delete_all
Investor.delete_all
Investee.delete_all
CommodityPrice.delete_all

# --- Investors & Investees ---
investor_a = Investor.create!(name: "Investor A", contact_email: "investor.a@example.com")
investor_b = Investor.create!(name: "Investor B", contact_email: "investor.b@example.com")

alpha    = Investee.create!(name: "Alpha Commodities", contact_email: "ops@alpha.example.com")
horizon  = Investee.create!(name: "Horizon Trading", contact_email: "ops@horizon.example.com")
meridian = Investee.create!(name: "Meridian Minerals", contact_email: "ops@meridian.example.com")

# --- Users (one per role, two investors) ---
User.create!(name: "Prudent Admin", email: "admin@prudent.test", password: PASSWORD, role: :prudent)
User.create!(name: "Investor A User", email: "investor.a@prudent.test", password: PASSWORD, role: :investor, investor: investor_a)
User.create!(name: "Investor B User", email: "investor.b@prudent.test", password: PASSWORD, role: :investor, investor: investor_b)
User.create!(name: "Alpha User",    email: "alpha@prudent.test",    password: PASSWORD, role: :investee, investee: alpha)
User.create!(name: "Horizon User",  email: "horizon@prudent.test",  password: PASSWORD, role: :investee, investee: horizon)
User.create!(name: "Meridian User", email: "meridian@prudent.test", password: PASSWORD, role: :investee, investee: meridian)

# --- Deals (transactions) ---
deal_alpha = Deal.create!(
  investor: investor_a, investee: alpha,
  reference: "PM-2026-001", commodity: "Sesame", commercial_activity: "Export procurement",
  unit: "metric tonnes", capital_deployed: 100_000_000,
  expected_procurement_volume: 100, actual_procurement_volume: 80, deviation_threshold: 10,
  started_on: Date.new(2026, 10, 1), expected_completion_on: Date.new(2027, 1, 31)
)
deal_alpha.repayments.create!(amount: 20_000_000, recorded_on: Date.new(2026, 11, 15), note: "First tranche")
deal_alpha.milestones.create!(name: "Procurement complete", target_date: Date.new(2026, 12, 15), status: :in_progress)
deal_alpha.milestones.create!(name: "Export shipped", target_date: Date.new(2027, 1, 20), status: :pending)

deal_horizon = Deal.create!(
  investor: investor_a, investee: horizon,
  reference: "PM-2026-002", commodity: "Soybeans", commercial_activity: "Domestic trading",
  unit: "metric tonnes", capital_deployed: 50_000_000,
  expected_procurement_volume: 200, actual_procurement_volume: 195, deviation_threshold: 10,
  started_on: Date.new(2026, 11, 1), expected_completion_on: Date.new(2027, 2, 28)
)
deal_horizon.milestones.create!(name: "Procurement complete", target_date: Date.new(2027, 1, 15), status: :pending)

deal_meridian = Deal.create!(
  investor: investor_b, investee: meridian,
  reference: "PM-2026-003", commodity: "Lithium", commercial_activity: "Mining & offtake",
  unit: "metric tonnes", capital_deployed: 60_000_000,
  expected_procurement_volume: 50, actual_procurement_volume: 48, deviation_threshold: 10,
  started_on: Date.new(2026, 9, 1), expected_completion_on: Date.new(2027, 3, 31)
)
deal_meridian.repayments.create!(amount: 10_000_000, recorded_on: Date.new(2026, 11, 20), note: "First tranche")
deal_meridian.milestones.create!(name: "Extraction target", target_date: Date.new(2027, 2, 1), status: :in_progress)

# Run automated risk evaluation so the Alpha procurement shortfall is flagged.
[ deal_alpha, deal_horizon, deal_meridian ].each { |deal| EvaluateRisk.call(deal) }

# Backfill ~30 days of simulated price history (for trend charts) on the
# transaction commodities, then fetch the current prices.
%w[sesame soybeans lithium].each do |slug|
  meta = FetchCommodityPrices::CATALOG[slug]
  price = meta[:base].to_f
  30.downto(1).each do |days_ago|
    price *= 1 + (rand - 0.48) * 0.03
    CommodityPrice.create!(
      commodity: slug, name: meta[:name], price: price.round(2), currency: "USD",
      unit: meta[:unit], source: "Simulated", simulated: true, fetched_at: days_ago.days.ago
    )
  end
end

FetchCommodityPrices.call

puts "Seed complete:"
puts "  Investor A exposure: #{investor_a.outstanding_exposure.to_i} (expected 130,000,000)"
puts "  Investor B exposure: #{investor_b.outstanding_exposure.to_i} (expected 50,000,000)"
puts "  Alpha outstanding:   #{deal_alpha.outstanding_exposure.to_i} (expected 80,000,000)"
puts "  Alpha open alerts:   #{deal_alpha.risk_alerts.open.count} (expected 1 — procurement shortfall)"
puts "  Logins: admin@prudent.test / investor.a@prudent.test / investor.b@prudent.test / alpha@prudent.test (password: #{PASSWORD})"
