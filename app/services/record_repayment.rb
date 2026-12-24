# Records a principal repayment against a deal. Outstanding exposure is derived
# from repayments, so simply persisting one updates every metric. Guards against
# repaying more than is outstanding and completes a fully repaid deal.
class RecordRepayment
  def self.call(deal:, amount:, recorded_on:, note: nil)
    new(deal, amount, recorded_on, note).call
  end

  def initialize(deal, amount, recorded_on, note)
    @deal = deal
    @amount = amount
    @recorded_on = recorded_on
    @note = note
  end

  def call
    repayment = @deal.repayments.new(amount: @amount, recorded_on: @recorded_on, note: @note)

    if repayment.amount.to_d > @deal.outstanding_exposure
      repayment.errors.add(:amount, "exceeds the outstanding exposure of #{@deal.outstanding_exposure}")
      return repayment
    end

    ApplicationRecord.transaction do
      repayment.save!
      complete_deal_if_settled
    end

    repayment
  end

  private

  def complete_deal_if_settled
    @deal.update!(status: :completed) if @deal.active? && @deal.outstanding_exposure <= 0
  end
end
