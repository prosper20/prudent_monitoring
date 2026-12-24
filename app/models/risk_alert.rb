class RiskAlert < ApplicationRecord
  belongs_to :deal

  enum :severity, { low: 0, medium: 1, high: 2 }
  enum :source, { automated: 0, manual: 1 }
  enum :status, { open: 0, resolved: 1 }

  validates :category, :title, presence: true

  def resolve!
    update!(status: :resolved, resolved_at: Time.current)
  end
end
