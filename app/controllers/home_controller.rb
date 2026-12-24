class HomeController < ApplicationController
  before_action :authenticate_user!

  def index
    case current_user.role
    when "prudent"  then redirect_to prudent_root_path
    when "investor" then redirect_to investor_root_path
    when "investee" then redirect_to investee_root_path
    end
  end
end
