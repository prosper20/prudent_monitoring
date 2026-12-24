module InvestorPortal
  class BaseController < ApplicationController
    before_action :authenticate_user!
    before_action :require_investor

    private

    def require_investor
      redirect_to root_path, alert: "Not authorized." unless current_user.investor?
    end
  end
end
