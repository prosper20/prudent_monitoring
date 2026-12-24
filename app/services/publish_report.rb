# Publishes a draft monitoring report: records who verified it and when, and
# promotes its verified volume onto the deal. Draft data never touches the
# deal's metrics until this runs.
class PublishReport
  def self.call(report:, verified_by:)
    new(report, verified_by).call
  end

  def initialize(report, verified_by)
    @report = report
    @verified_by = verified_by
  end

  def call
    return @report if @report.published?

    ApplicationRecord.transaction do
      @report.update!(status: :published, published_at: Time.current, verified_by: @verified_by)
      apply_verified_metrics
      EvaluateRisk.call(@report.deal)
    end

    @report
  end

  private

  def apply_verified_metrics
    return if @report.reported_actual_volume.blank?

    @report.deal.update!(actual_procurement_volume: @report.reported_actual_volume)
  end
end
