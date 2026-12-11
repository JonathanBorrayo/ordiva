class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.string :name, null: false
      t.string :sku, null: false
      t.text :description
      t.references :category, null: false, foreign_key: true
      t.references :supplier, null: true, foreign_key: true
      t.decimal :cost_price, precision: 10, scale: 2, null: false, default: 0
      t.decimal :sale_price, precision: 10, scale: 2, null: false, default: 0
      t.integer :stock, null: false, default: 0
      t.integer :min_stock, null: false, default: 0
      t.boolean :active, null: false, default: true

      t.timestamps
    end
    add_index :products, :sku, unique: true
  end
end