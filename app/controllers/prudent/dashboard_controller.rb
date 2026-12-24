module Prudent
  class DashboardController < BaseController
    MARKET_SLUGS = %w[gold silver crude_oil brent_crude_oil].freeze

    def index
      @deals = TransactionsFor.call(current_user)
      @total_deployed = @deals.sum(&:capital_deployed)
      @total_outstanding = @deals.sum(&:outstanding_exposure)
      @open_alerts = RiskAlert.open.order(created_at: :desc)
      @draft_reports = MonitoringReport.draft.count
      @market_prices = MARKET_SLUGS.filter_map { |slug| CommodityPrice.latest_for(slug) }
    end
  end
end
