class MonitoringReport < ApplicationRecord
  has_paper_trail

  belongs_to :deal
  has_many_attached :evidence

  enum :status, { draft: 0, published: 1 }

  validates :title, presence: true

  scope :published, -> { where(status: :published) }

  def published?
    status == "published"
  end
end
