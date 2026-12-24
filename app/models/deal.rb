# Represents a monitored financing transaction. Named "Deal" internally to
# avoid clashing with ActiveRecord's reserved `transaction`; shown as
# "Transaction" throughout the UI, per the product brief.
class Deal < ApplicationRecord
  has_paper_trail

  belongs_to :investor
  belongs_to :investee

  has_many :repayments, dependent: :destroy
  has_many :milestones, dependent: :destroy
  has_many :monitoring_reports, dependent: :destroy
  has_many :risk_alerts, dependent: :destroy
  has_many :recommendations, dependent: :destroy

  enum :status, { active: 0, completed: 1, defaulted: 2 }

  validates :reference, presence: true, uniqueness: true
  validates :commodity, presence: true
  validates :capital_deployed, numericality: { greater_than_or_equal_to: 0 }
  validates :deviation_threshold, numericality: { greater_than_or_equal_to: 0 }

  # --- Dynamic financial metrics (never stored) ---

  def principal_repaid
    repayments.sum(:amount)
  end

  def outstanding_exposure
    capital_deployed - principal_repaid
  end

  # Percentage shortfall of verified volume against the expected volume.
  def procurement_deviation
    return nil if expected_procurement_volume.to_d.zero? || actual_procurement_volume.nil?

    shortfall = expected_procurement_volume - actual_procurement_volume
    ((shortfall / expected_procurement_volume) * 100).round(2)
  end

  def procurement_shortfall?
    deviation = procurement_deviation
    deviation.present? && deviation > deviation_threshold
  end

  def commodity_slug
    commodity.to_s.downcase.strip.gsub(/\s+/, "_")
  end

  def latest_price
    CommodityPrice.latest_for(commodity_slug)
  end

  def price_history
    CommodityPrice.where(commodity: commodity_slug).order(fetched_at: :asc)
  end
end
