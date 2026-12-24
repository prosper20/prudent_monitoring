module Prudent
  class ReportsController < BaseController
    before_action :set_deal
    before_action :set_report, only: %i[show publish]

    def new
      authorize @deal, :manage?
      @report = @deal.monitoring_reports.new
    end

    def create
      authorize @deal, :manage?
      @report = @deal.monitoring_reports.new(report_params)
      if @report.save
        redirect_to prudent_transaction_report_path(@deal, @report), notice: "Draft report created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def show
      authorize @deal, :show?
    end

    def publish
      authorize @deal, :manage?
      PublishReport.call(report: @report, verified_by: current_user.name)
      redirect_to prudent_transaction_report_path(@deal, @report), notice: "Report published."
    end

    private

    def set_deal
      @deal = Deal.find(params[:transaction_id])
    end

    def set_report
      @report = @deal.monitoring_reports.find(params[:id])
    end

    def report_params
      params.require(:monitoring_report)
            .permit(:title, :observations, :findings, :reported_actual_volume, evidence: [])
    end
  end
end
