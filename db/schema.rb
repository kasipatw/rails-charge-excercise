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

ActiveRecord::Schema[8.1].define(version: 2026_04_27_084020) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "charges", force: :cascade do |t|
    t.string "card_city", null: false
    t.string "card_expiration_month", limit: 2, null: false
    t.string "card_expiration_year", limit: 4, null: false
    t.string "card_name", null: false
    t.string "card_number", null: false
    t.string "card_postal", null: false
    t.string "card_security_code", null: false
    t.decimal "charge_amount", precision: 12, scale: 2, null: false
    t.string "charge_currency", limit: 3, null: false
    t.datetime "created_at", null: false
    t.bigint "csv_file_id", null: false
    t.string "pkey"
    t.string "skey", null: false
    t.integer "status", default: 0, null: false
    t.string "sub_merchant_id"
    t.datetime "updated_at", null: false
    t.index ["csv_file_id"], name: "index_charges_on_csv_file_id"
    t.index ["status"], name: "index_charges_on_status"
  end

  create_table "csv_files", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "file_name", null: false
    t.integer "status", null: false
    t.datetime "updated_at", null: false
    t.index ["status"], name: "index_csv_files_on_status"
  end

  create_table "transactions", force: :cascade do |t|
    t.json "api_charge_resp"
    t.json "api_token_resp"
    t.bigint "charge_id", null: false
    t.datetime "created_at", null: false
    t.integer "status", default: 0, null: false
    t.string "token"
    t.datetime "updated_at", null: false
    t.index ["charge_id"], name: "index_transactions_on_charge_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "charges", "csv_files"
  add_foreign_key "transactions", "charges"
end
