class CreateSales < ActiveRecord::Migration[8.1]
  def change
    create_table :sales do |t|
      t.references :customer, null: true, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :number
      t.integer :status, null: false, default: 0
      t.integer :payment_method, null: false, default: 0
      t.decimal :subtotal, precision: 10, scale: 2, null: false, default: 0
      t.decimal :tax, precision: 10, scale: 2, null: false, default: 0
      t.decimal :total, precision: 10, scale: 2, null: false, default: 0
      t.text :notes

      t.timestamps
    end
    add_index :sales, :number, unique: true
  end
end