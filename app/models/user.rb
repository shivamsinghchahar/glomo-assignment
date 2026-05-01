class User < ApplicationRecord
  has_secure_password :pin, validations: false

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :pin, presence: true, on: :create
  validates :pin, length: { is: 4 }, on: :create
  validates :balance, numericality: { greater_than_or_equal_to: 0 }
end
