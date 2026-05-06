class User < ApplicationRecord
  has_secure_password :pin, validations: false

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :pin, presence: true, on: :create
  validates :pin, length: { is: 4 }, on: :create
  validates :balance, numericality: { greater_than_or_equal_to: 0 }

  has_many :sent_transactions, class_name: "Transaction", foreign_key: "sender_id", inverse_of: :sender
  has_many :received_transactions, class_name: "Transaction", foreign_key: "recipient_id", inverse_of: :recipient
end
