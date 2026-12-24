require "test_helper"

class PublishReportTest < ActiveSupport::TestCase
  setup do
    @deal = Deal.create!(
      investor: Investor.create!(name: "Inv"),
      investee: Investee.create!(name: "Co"),
      reference: "T-1", commodity: "Sesame", capital_deployed: 100_000_000,
      expected_procurement_volume: 100, actual_procurement_volume: 100, deviation_threshold: 10
    )
    @report = @deal.monitoring_reports.create!(title: "Inspection", reported_actual_volume: 80, status: :draft)
  end

  test "draft reports are not visible to investors or investees" do
    assert_empty PublishedReports.for(@deal)
  end

  test "publishing applies the verified volume and reveals the report" do
    PublishReport.call(report: @report, verified_by: "Prudent")

    assert @report.reload.published?
    assert_equal "Prudent", @report.verified_by
    assert_equal 80, @deal.reload.actual_procurement_volume
    assert_includes PublishedReports.for(@deal), @report
  end

  test "publishing triggers automated risk evaluation" do
    assert_equal 0, @deal.risk_alerts.open.count
    PublishReport.call(report: @report, verified_by: "Prudent")
    # verified volume 80 vs expected 100 => 20% deviation > 10% threshold
    assert_equal 1, @deal.risk_alerts.open.count
  end

  test "records a traceable version history" do
    PublishReport.call(report: @report, verified_by: "Prudent")
    assert_operator @report.versions.count, :>=, 2
  end
end
