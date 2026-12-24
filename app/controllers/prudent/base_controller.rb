module Prudent
  class BaseController < ApplicationController
    before_action :authenticate_user!
    before_action :require_prudent

    private

    def require_prudent
      redirect_to root_path, alert: "Not authorized." unless current_user.prudent?
    end
  end
end
