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

ActiveRecord::Schema[8.1].define(version: 2026_12_21_170000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "audits", force: :cascade do |t|
    t.integer "auditable_id"
    t.string "auditable_type"
    t.integer "associated_id"
    t.string "associated_type"
    t.integer "user_id"
    t.string "user_type"
    t.string "username"
    t.string "action"
    t.jsonb "audited_changes"
    t.integer "version", default: 0
    t.string "comment"
    t.string "remote_address"
    t.string "request_uuid"
    t.datetime "created_at"
    t.index ["associated_type", "associated_id"], name: "associated_index"
    t.index ["auditable_type", "auditable_id", "version"], name: "auditable_index"
    t.index ["created_at"], name: "index_audits_on_created_at"
    t.index ["request_uuid"], name: "index_audits_on_request_uuid"
    t.index ["user_id", "user_type"], name: "user_index"
  end

  create_table "exchange_requests", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.integer "direction", null: false
    t.integer "amount_inr", null: false
    t.string "city", null: false
    t.string "area"
    t.text "note"
    t.integer "status", default: 0, null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((city)::text)", name: "index_exchange_requests_on_lower_city"
    t.index ["status", "direction"], name: "index_exchange_requests_on_status_and_direction"
    t.index ["user_id"], name: "index_exchange_requests_on_user_id"
    t.check_constraint "amount_inr > 0", name: "exchange_requests_amount_positive"
  end

  create_table "messages", force: :cascade do |t|
    t.bigint "offer_id", null: false
    t.bigint "sender_id", null: false
    t.text "body", null: false
    t.datetime "read_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["offer_id", "created_at"], name: "index_messages_on_offer_id_and_created_at"
    t.index ["offer_id"], name: "index_messages_on_offer_id"
    t.index ["sender_id"], name: "index_messages_on_sender_id"
  end

  create_table "offers", force: :cascade do |t|
    t.bigint "exchange_request_id", null: false
    t.bigint "responder_id", null: false
    t.text "message"
    t.integer "status", default: 0, null: false
    t.datetime "requester_done_at"
    t.datetime "responder_done_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "requester_phone_shared_at"
    t.datetime "responder_phone_shared_at"
    t.index ["exchange_request_id", "responder_id"], name: "index_offers_on_exchange_request_id_and_responder_id", unique: true
    t.index ["exchange_request_id"], name: "index_offers_on_exchange_request_id"
    t.index ["responder_id"], name: "index_offers_on_responder_id"
  end

  create_table "profiles", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "full_name"
    t.string "city"
    t.date "date_of_birth"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "languages", default: [], null: false, array: true
    t.index ["user_id"], name: "index_profiles_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "confirmation_sent_at"
    t.string "unconfirmed_email"
    t.integer "failed_attempts", default: 0, null: false
    t.string "unlock_token"
    t.datetime "locked_at"
    t.string "phone"
    t.integer "role", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.string "otp_secret"
    t.boolean "otp_enabled", default: false, null: false
    t.bigint "last_otp_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "otp_recovery_digests", default: [], null: false, array: true
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["phone"], name: "index_users_on_phone", unique: true, where: "(phone IS NOT NULL)"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["unlock_token"], name: "index_users_on_unlock_token", unique: true
  end

  add_foreign_key "exchange_requests", "users"
  add_foreign_key "messages", "offers"
  add_foreign_key "messages", "users", column: "sender_id"
  add_foreign_key "offers", "exchange_requests"
  add_foreign_key "offers", "users", column: "responder_id"
  add_foreign_key "profiles", "users"
end
