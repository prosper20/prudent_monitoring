module InvesteePortal
  class DashboardController < BaseController
    def index
      @deals = TransactionsFor.call(current_user)
      @total_deployed = @deals.sum(&:capital_deployed)
      @total_repaid = @deals.sum(&:principal_repaid)
      @total_outstanding = @deals.sum(&:outstanding_exposure)
      @open_alerts = RiskAlert.where(deal: @deals, status: :open).order(created_at: :desc)
      @access_by_investor = @deals.group_by(&:investor)
    end
  end
end
