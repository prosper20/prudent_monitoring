module InvesteePortal
  class TransactionsController < BaseController
    def index
      @deals = TransactionsFor.call(current_user)
    end

    def show
      @deal = Deal.find(params[:id])
      authorize @deal, :show?
    end
  end
end
