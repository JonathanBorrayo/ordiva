class TightenStockMovements < ActiveRecord::Migration[8.1]
  def change
    change_column_null :stock_movements, :kind, false
    change_column_null :stock_movements, :quantity, false
  end
end
