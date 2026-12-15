class User < ApplicationRecord
  has_secure_password

  has_many :sessions, dependent: :destroy
  has_many :cart_items, dependent: :destroy
  has_many :orders, dependent: :nullify

  normalizes :email_address, with: ->(email) { email.strip.downcase }

  validates :name, presence: true, length: { maximum: 50 }
  validates :email_address, presence: true, uniqueness: true
  validates :email_address, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :password, length: { minimum: 6 }, allow_nil: true
end
