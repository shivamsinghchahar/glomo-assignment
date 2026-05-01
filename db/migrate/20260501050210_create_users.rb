class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users, id: :uuid do |t|
      t.string :email, null: false
      t.string :pin_digest, null: false
      t.decimal :balance, precision: 12, scale: 2, default: 0, null: false

      t.timestamps
    end

    add_index :users, :email, unique: true
  end
end
