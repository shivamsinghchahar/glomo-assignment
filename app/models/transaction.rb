class Transaction < ApplicationRecord
  belongs_to :sender, class_name: "User", inverse_of: :sent_transactions
  belongs_to :recipient, class_name: "User", inverse_of: :received_transactions

  enum :status, { pending: 0, completed: 1, failed: 2 }, default: :pending

  validates :amount, numericality: { greater_than: 0 }
  validates :sender_id, :recipient_id, presence: true

  scope :for_user, ->(user) {
    where("sender_id = ? OR recipient_id = ?", user.id, user.id)
  }
end
