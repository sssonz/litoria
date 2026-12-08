class User < ApplicationRecord
  has_many :works, dependent: :destroy
  has_many :comments, dependent: :destroy

  has_many :accepted_invitations, class_name: "Invitation", foreign_key: :recipient_id

  def invited?
    accepted_invitations.where.not(accepted_at: nil).exists?
  end

  has_secure_password

  validates :username, presence: true, uniqueness: true
  validates :email, presence: true, uniqueness: true
  validates :role, inclusion: { in: %w[user admin] }
end
