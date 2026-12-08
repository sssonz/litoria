class ChapterPoll < ApplicationRecord
  belongs_to :chapter, inverse_of: :chapter_poll
  has_many :options, -> { order(:position) }, class_name: "ChapterPollOption", inverse_of: :chapter_poll
  has_many :votes, class_name: "ChapterPollVote", inverse_of: :chapter_poll

  normalizes :question, with: ->(question) { question.squish }

  validates :chapter_id, uniqueness: true
  validates :question, presence: true, length: { maximum: 200 }
  validate :valid_options, on: :create

  def closed?
    closed_at.present? || (ends_at.present? && ends_at <= Time.current)
  end

  def close!
    with_lock { update!(closed_at: Time.current) unless closed? }
  end

  def cast_vote!(reader:, option:)
    with_lock { votes.create!(user: reader, chapter_poll_option: option) }
  end

  private

  def valid_options
    unless options.size.in?(2..4)
      errors.add(:base, "Добавь от 2 до 4 вариантов продолжения.")
    end

    labels = options.map { |option| option.label.to_s.unicode_normalize.downcase(:fold) }
    if labels.uniq.size != labels.size
      errors.add(:base, "Варианты продолжения должны отличаться друг от друга.")
    end
  end
end
