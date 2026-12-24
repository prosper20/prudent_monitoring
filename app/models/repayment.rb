class Repayment < ApplicationRecord
  belongs_to :deal

  validates :amount, numericality: { greater_than: 0 }
  validates :recorded_on, presence: true
end
