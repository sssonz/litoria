class Invitation < ApplicationRecord
  belongs_to :issued_by, class_name: "User"
  belongs_to :recipient, class_name: "User", optional: true
  normalizes :email, with: ->(value) { value.strip.downcase }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, length: { maximum: 254 }
  scope :available, -> { where(accepted_at: nil).where("expires_at > ?", Time.current) }

  def self.issue!(email:, admin:)
    token = SecureRandom.urlsafe_base64(32)
    create!(email: email, issued_by: admin, expires_at: 7.days.from_now,
            token_digest: Digest::SHA256.hexdigest(token))
    token
  end

  def self.for_token!(token)
    available.find_by!(token_digest: Digest::SHA256.hexdigest(token.to_s))
  end

  def accept!(password:, username:)
    with_lock do
      raise ActiveRecord::RecordNotFound unless accepted_at.nil? && expires_at.future?
      matches = User.where("LOWER(email) = ?", email).limit(2).to_a
      account = matches.first
      if account
        unless matches.one? && account.role == "user" && account.authenticate(password)
          errors.add(:base, "Для существующего аккаунта нужен его пароль.")
          raise ActiveRecord::RecordInvalid, self
        end
      else
        account = User.create!(email: email, username: username, password: password, role: "user")
      end
      update!(recipient: account, accepted_at: Time.current)
      account
    end
  end
end
