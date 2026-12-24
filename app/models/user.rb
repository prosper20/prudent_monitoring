class User < ApplicationRecord
  has_secure_password

  belongs_to :investor, optional: true
  belongs_to :investee, optional: true

  enum :role, { prudent: 0, investor: 1, investee: 2 }

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :investor, presence: true, if: :investor?
  validates :investee, presence: true, if: :investee?
end
