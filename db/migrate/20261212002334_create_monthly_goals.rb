class CreateMonthlyGoals < ActiveRecord::Migration[8.1]
  def change
    create_table :monthly_goals do |t|
      t.date :month, null: false
      t.decimal :amount, precision: 12, scale: 2, null: false
      t.timestamps
    end
    add_index :monthly_goals, :month, unique: true
  end
end
