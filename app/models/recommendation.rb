class Recommendation < ApplicationRecord
  belongs_to :deal
  belongs_to :risk_alert, optional: true

  validates :body, presence: true
end
