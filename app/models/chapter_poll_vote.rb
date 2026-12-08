class ChapterPollVote < ApplicationRecord
  belongs_to :chapter_poll, inverse_of: :votes
  belongs_to :chapter_poll_option
  belongs_to :user

  validates :user_id, uniqueness: { scope: :chapter_poll_id }, on: :create
  validate :poll_open, :option_belongs_to_poll, on: :create

  private

  def poll_open
    errors.add(:base, :poll_closed) if chapter_poll&.closed?
  end

  def option_belongs_to_poll
    if chapter_poll_option && chapter_poll_option.chapter_poll_id != chapter_poll_id
      errors.add(:chapter_poll_option, :wrong_poll)
    end
  end
end
