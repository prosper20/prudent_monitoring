require "test_helper"

class RecordRepaymentTest < ActiveSupport::TestCase
  setup do
    @deal = Deal.create!(
      investor: Investor.create!(name: "Inv"),
      investee: Investee.create!(name: "Co"),
      reference: "T-1", commodity: "Sesame", capital_deployed: 100_000_000
    )
  end

  test "records a repayment and reduces outstanding exposure" do
    RecordRepayment.call(deal: @deal, amount: 30_000_000, recorded_on: Date.current)
    assert_equal 70_000_000, @deal.reload.outstanding_exposure
  end

  test "rejects a repayment that exceeds outstanding exposure" do
    repayment = RecordRepayment.call(deal: @deal, amount: 200_000_000, recorded_on: Date.current)
    assert_not repayment.persisted?
    assert_equal 100_000_000, @deal.reload.outstanding_exposure
  end

  test "completes the deal once fully repaid" do
    RecordRepayment.call(deal: @deal, amount: 100_000_000, recorded_on: Date.current)
    assert @deal.reload.completed?
    assert_equal 0, @deal.outstanding_exposure
  end
end
