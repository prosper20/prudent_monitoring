module Prudent
  class TransactionsController < BaseController
    def index
      @deals = TransactionsFor.call(current_user)
    end

    def show
      @deal = Deal.find(params[:id])
      authorize @deal
    end

    def new
      authorize Deal, :manage?
      @form = TransactionForm.new
      load_collections
    end

    def create
      authorize Deal, :manage?
      @form = TransactionForm.new(transaction_form_params)
      if @form.save
        redirect_to prudent_transaction_path(@form.deal), notice: "Transaction created."
      else
        load_collections
        render :new, status: :unprocessable_entity
      end
    end

    private

    def load_collections
      @investors = Investor.order(:name)
      @investees = Investee.order(:name)
    end

    def transaction_form_params
      params.require(:transaction_form).permit(
        :investor_id, :investee_id, :reference, :commodity, :commercial_activity, :unit,
        :capital_deployed, :expected_procurement_volume, :actual_procurement_volume,
        :deviation_threshold, :started_on, :expected_completion_on,
        milestones_attributes: [ %i[name target_date] ]
      )
    end
  end
end
