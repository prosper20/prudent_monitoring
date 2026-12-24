require "test_helper"

class EvaluateRiskTest < ActiveSupport::TestCase
  setup do
    @deal = Deal.create!(
      investor: Investor.create!(name: "Inv"),
      investee: Investee.create!(name: "Co"),
      reference: "T-1", commodity: "Sesame", capital_deployed: 100_000_000,
      expected_procurement_volume: 100, actual_procurement_volume: 80, deviation_threshold: 10
    )
  end

  test "generates a procurement shortfall alert when the threshold is exceeded" do
    EvaluateRisk.call(@deal)
    alert = @deal.risk_alerts.open.first
    assert alert
    assert_equal "procurement_deviation", alert.category
    assert alert.high?
    assert alert.automated?
  end

  test "is idempotent and does not duplicate alerts" do
    3.times { EvaluateRisk.call(@deal) }
    assert_equal 1, @deal.risk_alerts.open.count
  end

  test "resolves the alert once the shortfall clears" do
    EvaluateRisk.call(@deal)
    @deal.update!(actual_procurement_volume: 100)
    EvaluateRisk.call(@deal)
    assert_equal 0, @deal.risk_alerts.open.count
    assert_equal 1, @deal.risk_alerts.resolved.count
  end
end
