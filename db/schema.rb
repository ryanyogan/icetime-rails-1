# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_10_07_211238) do
  create_table "bookings", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "slot_id", null: false
    t.string "status", default: "confirmed", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slot_id"], name: "index_bookings_on_slot_id"
    t.index ["user_id", "slot_id"], name: "index_bookings_on_user_id_and_slot_id", unique: true
    t.index ["user_id"], name: "index_bookings_on_user_id"
  end

  create_table "messages", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "slot_id", null: false
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slot_id", "created_at"], name: "index_messages_on_slot_id_and_created_at"
    t.index ["slot_id"], name: "index_messages_on_slot_id"
    t.index ["user_id"], name: "index_messages_on_user_id"
  end

  create_table "notifications", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "slot_id", null: false
    t.integer "booking_id", null: false
    t.string "notification_type"
    t.string "title"
    t.text "message"
    t.boolean "read"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["booking_id"], name: "index_notifications_on_booking_id"
    t.index ["slot_id"], name: "index_notifications_on_slot_id"
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "slots", force: :cascade do |t|
    t.integer "trainer_id", null: false
    t.datetime "start_time", null: false
    t.datetime "end_time", null: false
    t.string "location", null: false
    t.integer "capacity", default: 10, null: false
    t.text "description"
    t.string "status", default: "open", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "travel_time"
    t.decimal "fee", precision: 8, scale: 2
    t.index ["start_time"], name: "index_slots_on_start_time"
    t.index ["status"], name: "index_slots_on_status"
    t.index ["trainer_id"], name: "index_slots_on_trainer_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "role", default: "skater", null: false
    t.string "name"
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  add_foreign_key "bookings", "slots"
  add_foreign_key "bookings", "users"
  add_foreign_key "messages", "slots"
  add_foreign_key "messages", "users"
  add_foreign_key "notifications", "bookings"
  add_foreign_key "notifications", "slots"
  add_foreign_key "notifications", "users"
  add_foreign_key "sessions", "users"
  add_foreign_key "slots", "users", column: "trainer_id"
end
