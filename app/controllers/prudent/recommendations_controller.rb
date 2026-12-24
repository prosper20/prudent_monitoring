module Prudent
  class RecommendationsController < BaseController
    def create
      @deal = Deal.find(params[:transaction_id])
      authorize @deal, :manage?
      recommendation = @deal.recommendations.new(recommendation_params.merge(created_by: current_user.name))

      if recommendation.save
        redirect_to prudent_transaction_path(@deal), notice: "Recommendation added."
      else
        redirect_to prudent_transaction_path(@deal), alert: recommendation.errors.full_messages.to_sentence
      end
    end

    private

    def recommendation_params
      params.require(:recommendation).permit(:body, :risk_alert_id)
    end
  end
end
