# Multi-field form object: creates a Deal together with its milestones in one
# submission, and surfaces validation errors from both.
class TransactionForm
  include ActiveModel::Model

  attr_accessor :investor_id, :investee_id, :reference, :commodity, :commercial_activity,
                :unit, :capital_deployed, :expected_procurement_volume,
                :actual_procurement_volume, :deviation_threshold, :started_on,
                :expected_completion_on, :milestones_attributes

  attr_reader :deal

  validates :investor_id, :investee_id, :reference, :commodity, presence: true
  validates :capital_deployed, numericality: { greater_than_or_equal_to: 0 }, allow_blank: true

  def initialize(attributes = {})
    super
    @milestones_attributes ||= [ {}, {}, {} ]
  end

  def save
    return false unless valid?

    deal = Deal.new(deal_attributes)
    build_milestones(deal)

    if deal.save
      EvaluateRisk.call(deal)
      @deal = deal
      true
    else
      deal.errors.each { |error| errors.add(error.attribute, error.message) }
      false
    end
  end

  private

  def deal_attributes
    {
      investor_id:, investee_id:, reference:, commodity:, commercial_activity:,
      unit: unit.presence || "metric tonnes",
      capital_deployed: capital_deployed.presence || 0,
      expected_procurement_volume: expected_procurement_volume.presence,
      actual_procurement_volume: actual_procurement_volume.presence,
      deviation_threshold: deviation_threshold.presence || 10,
      started_on: started_on.presence,
      expected_completion_on: expected_completion_on.presence
    }
  end

  def build_milestones(deal)
    Array(milestones_attributes).each do |attrs|
      name = attrs[:name] || attrs["name"]
      next if name.blank?

      deal.milestones.build(name: name, target_date: attrs[:target_date] || attrs["target_date"])
    end
  end
end
