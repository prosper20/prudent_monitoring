class Investor < ApplicationRecord
  has_many :users, dependent: :nullify
  has_many :deals, dependent: :restrict_with_error

  validates :name, presence: true

  def outstanding_exposure
    deals.sum(&:outstanding_exposure)
  end
end
