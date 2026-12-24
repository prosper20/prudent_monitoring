module Prudent
  class RepaymentsController < BaseController
    def create
      @deal = Deal.find(params[:transaction_id])
      authorize @deal, :manage?
      repayment = RecordRepayment.call(
        deal: @deal,
        amount: repayment_params[:amount],
        recorded_on: repayment_params[:recorded_on].presence || Date.current,
        note: repayment_params[:note]
      )

      if repayment.persisted?
        redirect_to prudent_transaction_path(@deal), notice: "Repayment recorded."
      else
        redirect_to prudent_transaction_path(@deal), alert: repayment.errors.full_messages.to_sentence
      end
    end

    private

    def repayment_params
      params.require(:repayment).permit(:amount, :recorded_on, :note)
    end
  end
end
