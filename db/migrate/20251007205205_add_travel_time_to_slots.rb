class AddTravelTimeToSlots < ActiveRecord::Migration[8.0]
  def change
    add_column :slots, :travel_time, :integer
  end
end
