module InvesteePortal
  class BaseController < ApplicationController
    before_action :authenticate_user!
    before_action :require_investee

    private

    def require_investee
      redirect_to root_path, alert: "Not authorized." unless current_user.investee?
    end
  end
end
