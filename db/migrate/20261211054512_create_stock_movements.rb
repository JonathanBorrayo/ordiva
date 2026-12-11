class CreateStockMovements < ActiveRecord::Migration[8.1]
  def change
    create_table :stock_movements do |t|
      t.references :product, null: false, foreign_key: true
      t.integer :kind
      t.integer :quantity
      t.string :reason

      t.timestamps
    end
  end
end
