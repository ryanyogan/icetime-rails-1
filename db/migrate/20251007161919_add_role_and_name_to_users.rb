class AddRoleAndNameToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :role, :string, default: "skater", null: false
    add_column :users, :name, :string

    add_index :users, :role
  end
end
