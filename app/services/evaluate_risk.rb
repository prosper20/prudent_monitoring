# Checks a deal against predefined risk conditions and keeps its automated
# alerts in sync. Idempotent: re-running never creates duplicates, and an alert
# is resolved automatically once its condition no longer holds.
class EvaluateRisk
  PROCUREMENT_DEVIATION = "procurement_deviation".freeze

  def self.call(deal)
    new(deal).call
  end

  def initialize(deal)
    @deal = deal
  end

  def call
    evaluate_procurement_deviation
    @deal.risk_alerts.open
  end

  private

  def evaluate_procurement_deviation
    if @deal.procurement_shortfall?
      raise_alert(
        PROCUREMENT_DEVIATION,
        title: "Procurement shortfall",
        description: "Verified procurement volume is #{@deal.actual_procurement_volume} #{@deal.unit} " \
                     "against #{@deal.expected_procurement_volume} #{@deal.unit} expected " \
                     "(#{@deal.procurement_deviation}% deviation, threshold #{@deal.deviation_threshold}%).",
        severity: :high
      )
    else
      resolve_alerts(PROCUREMENT_DEVIATION)
    end
  end

  def raise_alert(category, title:, description:, severity:)
    alert = @deal.risk_alerts.find_or_initialize_by(category: category, status: :open)
    alert.update!(title: title, description: description, severity: severity, source: :automated)
  end

  def resolve_alerts(category)
    @deal.risk_alerts.open.where(category: category, source: :automated).find_each(&:resolve!)
  end
end
