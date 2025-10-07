class CreateSlots < ActiveRecord::Migration[8.0]
  def change
    create_table :slots do |t|
      t.references :trainer, null: false, foreign_key: { to_table: :users }

      t.datetime :start_time, null: false
      t.datetime :end_time, null: false
      t.string :location, null: false
      t.integer :capacity, null: false, default: 10
      t.text :description
      t.string :status, null: false, default: "open"

      t.timestamps
    end

    add_index :slots, :start_time
    add_index :slots, :status
  end
end
