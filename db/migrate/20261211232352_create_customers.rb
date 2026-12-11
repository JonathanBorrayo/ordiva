class CreateCustomers < ActiveRecord::Migration[8.1]
  def change
    create_table :customers do |t|
      t.string :name, null: false
      t.string :email
      t.string :phone
      t.string :tax_id
      t.integer :segment, null: false, default: 0
      t.text :notes

      t.timestamps
    end
    add_index :customers, :name
  end
end