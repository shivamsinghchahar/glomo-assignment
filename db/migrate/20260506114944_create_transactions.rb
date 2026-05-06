class CreateTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :transactions, id: :uuid do |t|
      t.references :sender, foreign_key: { to_table: :users }, type: :uuid, null: false
      t.references :recipient, foreign_key: { to_table: :users }, type: :uuid, null: false
      t.decimal :amount, precision: 12, scale: 2, null: false
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :transactions, :status
  end
end
