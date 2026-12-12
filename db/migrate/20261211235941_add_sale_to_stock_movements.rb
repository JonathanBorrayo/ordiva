class AddSaleToStockMovements < ActiveRecord::Migration[8.1]
  def change
    add_reference :stock_movements, :sale, null: true, foreign_key: true
  end
end