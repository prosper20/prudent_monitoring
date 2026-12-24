require "test_helper"

class DealTest < ActiveSupport::TestCase
  setup do
    @deal = Deal.create!(
      investor: Investor.create!(name: "Inv"),
      investee: Investee.create!(name: "Co"),
      reference: "T-1", commodity: "Sesame", capital_deployed: 100_000_000,
      expected_procurement_volume: 100, actual_procurement_volume: 80, deviation_threshold: 10
    )
  end

  test "outstanding exposure subtracts repayments from capital" do
    assert_equal 100_000_000, @deal.outstanding_exposure
    @deal.repayments.create!(amount: 20_000_000, recorded_on: Date.current)
    assert_equal 80_000_000, @deal.outstanding_exposure
  end

  test "procurement deviation and shortfall are computed dynamically" do
    assert_equal 20.0, @deal.procurement_deviation
    assert @deal.procurement_shortfall?
  end

  test "no shortfall when deviation is within threshold" do
    @deal.update!(actual_procurement_volume: 95)
    assert_equal 5.0, @deal.procurement_deviation
    assert_not @deal.procurement_shortfall?
  end

  test "reference must be unique" do
    dup = Deal.new(investor: @deal.investor, investee: @deal.investee, reference: "T-1", commodity: "Soy")
    assert_not dup.valid?
    assert_includes dup.errors[:reference], "has already been taken"
  end
end
