class User < ApplicationRecord
  EMAIL_REGEX = URI::MailTo::EMAIL_REGEXP

  has_many :orders, dependent: :restrict_with_exception

  before_validation :normalize_email

  validates :name, presence: true
  validates :email, presence: true,
                    format: { with: EMAIL_REGEX },
                    uniqueness: { case_sensitive: false }

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end
