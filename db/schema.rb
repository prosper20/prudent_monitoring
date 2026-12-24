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

ActiveRecord::Schema[8.1].define(version: 2026_12_24_183859) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "commodity_prices", force: :cascade do |t|
    t.string "commodity", null: false
    t.string "name"
    t.decimal "price", precision: 15, scale: 4, null: false
    t.string "currency", default: "USD", null: false
    t.string "unit"
    t.string "source", null: false
    t.boolean "simulated", default: false, null: false
    t.decimal "change_24h_percent", precision: 8, scale: 4
    t.datetime "fetched_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["commodity", "fetched_at"], name: "index_commodity_prices_on_commodity_and_fetched_at"
  end

  create_table "deals", force: :cascade do |t|
    t.bigint "investor_id", null: false
    t.bigint "investee_id", null: false
    t.string "reference", null: false
    t.string "commodity", null: false
    t.string "commercial_activity"
    t.string "unit", default: "metric tonnes", null: false
    t.decimal "capital_deployed", precision: 15, scale: 2, default: "0.0", null: false
    t.decimal "expected_procurement_volume", precision: 15, scale: 2
    t.decimal "actual_procurement_volume", precision: 15, scale: 2
    t.decimal "deviation_threshold", precision: 5, scale: 2, default: "10.0", null: false
    t.decimal "procurement_price", precision: 15, scale: 2
    t.decimal "projected_selling_price", precision: 15, scale: 2
    t.integer "status", default: 0, null: false
    t.date "started_on"
    t.date "expected_completion_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["investee_id"], name: "index_deals_on_investee_id"
    t.index ["investor_id"], name: "index_deals_on_investor_id"
    t.index ["reference"], name: "index_deals_on_reference", unique: true
  end

  create_table "investees", force: :cascade do |t|
    t.string "name", null: false
    t.string "contact_email"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "investors", force: :cascade do |t|
    t.string "name", null: false
    t.string "contact_email"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "milestones", force: :cascade do |t|
    t.bigint "deal_id", null: false
    t.string "name", null: false
    t.date "target_date"
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["deal_id"], name: "index_milestones_on_deal_id"
  end

  create_table "monitoring_reports", force: :cascade do |t|
    t.bigint "deal_id", null: false
    t.string "title", null: false
    t.text "observations"
    t.text "findings"
    t.integer "status", default: 0, null: false
    t.decimal "reported_actual_volume", precision: 15, scale: 2
    t.datetime "published_at"
    t.string "verified_by"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["deal_id"], name: "index_monitoring_reports_on_deal_id"
  end

  create_table "recommendations", force: :cascade do |t|
    t.bigint "deal_id", null: false
    t.bigint "risk_alert_id"
    t.text "body", null: false
    t.string "created_by"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["deal_id"], name: "index_recommendations_on_deal_id"
    t.index ["risk_alert_id"], name: "index_recommendations_on_risk_alert_id"
  end

  create_table "repayments", force: :cascade do |t|
    t.bigint "deal_id", null: false
    t.decimal "amount", precision: 15, scale: 2, null: false
    t.date "recorded_on", null: false
    t.string "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["deal_id"], name: "index_repayments_on_deal_id"
  end

  create_table "risk_alerts", force: :cascade do |t|
    t.bigint "deal_id", null: false
    t.string "category", null: false
    t.string "title", null: false
    t.text "description"
    t.integer "severity", default: 1, null: false
    t.integer "source", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.datetime "resolved_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["deal_id", "category", "status"], name: "index_risk_alerts_on_deal_id_and_category_and_status"
    t.index ["deal_id"], name: "index_risk_alerts_on_deal_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.integer "role", default: 0, null: false
    t.bigint "investor_id"
    t.bigint "investee_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["investee_id"], name: "index_users_on_investee_id"
    t.index ["investor_id"], name: "index_users_on_investor_id"
  end

  create_table "versions", force: :cascade do |t|
    t.string "whodunnit"
    t.datetime "created_at"
    t.bigint "item_id", null: false
    t.string "item_type", null: false
    t.string "event", null: false
    t.text "object"
    t.index ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "deals", "investees"
  add_foreign_key "deals", "investors"
  add_foreign_key "milestones", "deals"
  add_foreign_key "monitoring_reports", "deals"
  add_foreign_key "recommendations", "deals"
  add_foreign_key "recommendations", "risk_alerts"
  add_foreign_key "repayments", "deals"
  add_foreign_key "risk_alerts", "deals"
  add_foreign_key "users", "investees"
  add_foreign_key "users", "investors"
end
