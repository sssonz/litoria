class Chapter < ApplicationRecord
  belongs_to :work
  has_one :chapter_poll, inverse_of: :chapter

  has_many :comments, as: :commentable, dependent: :destroy

  def poll_manageable_by?(user)
    user && (user.role == "admin" || work.user_id == user.id)
  end

  validates :title, presence: true
  validates :body, presence: true
  validates :position, presence: true
end
