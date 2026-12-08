class ChapterPollOption < ApplicationRecord
  belongs_to :chapter_poll, inverse_of: :options

  normalizes :label, with: ->(label) { label.squish }

  validates :label, presence: true, length: { maximum: 120 }
  validates :position, inclusion: { in: 1..4 }
end
