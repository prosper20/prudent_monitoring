class CommodityPrice < ApplicationRecord
  STALE_AFTER = 24.hours

  validates :commodity, :price, :source, :fetched_at, presence: true

  scope :recent, -> { order(fetched_at: :desc) }

  def self.latest_for(commodity)
    where(commodity: commodity).recent.first
  end

  def stale?
    fetched_at < STALE_AFTER.ago
  end
end
