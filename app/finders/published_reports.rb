# Returns only the published monitoring reports for a deal. Draft reports are
# never exposed to investors or investees.
class PublishedReports
  def self.for(deal)
    deal.monitoring_reports.published.order(published_at: :desc)
  end
end
