class Milestone < ApplicationRecord
  belongs_to :deal

  enum :status, { pending: 0, in_progress: 1, achieved: 2, missed: 3 }

  validates :name, presence: true
end
