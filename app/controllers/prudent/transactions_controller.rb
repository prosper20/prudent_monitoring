module Prudent
  class TransactionsController < BaseController
    def index
      @deals = TransactionsFor.call(current_user)
    end

    def show
      @deal = Deal.find(params[:id])
      authorize @deal
    end
  end
end
