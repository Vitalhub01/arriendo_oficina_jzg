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

ActiveRecord::Schema[8.0].define(version: 2026_11_25_120000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "btree_gist"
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

  create_table "amenity_tags", force: :cascade do |t|
    t.string "name", null: false
    t.integer "position", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_amenity_tags_on_name", unique: true
  end

  create_table "availability_blocks", force: :cascade do |t|
    t.bigint "box_id", null: false
    t.datetime "start_at", null: false
    t.datetime "end_at", null: false
    t.string "reason"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["box_id", "start_at", "end_at"], name: "index_availability_blocks_on_box_id_and_start_at_and_end_at"
    t.index ["box_id"], name: "index_availability_blocks_on_box_id"
  end

  create_table "availability_rules", force: :cascade do |t|
    t.bigint "box_id", null: false
    t.integer "day_of_week", null: false
    t.time "start_time", null: false
    t.time "end_time", null: false
    t.date "valid_from"
    t.date "valid_until"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["box_id", "day_of_week"], name: "index_availability_rules_on_box_id_and_day_of_week"
    t.index ["box_id"], name: "index_availability_rules_on_box_id"
  end

  create_table "booking_series", force: :cascade do |t|
    t.bigint "box_id", null: false
    t.bigint "renter_id", null: false
    t.integer "day_of_week", null: false
    t.time "start_time", null: false
    t.time "end_time", null: false
    t.date "starts_on", null: false
    t.date "ends_on", null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["box_id", "status"], name: "index_booking_series_on_box_id_and_status"
    t.index ["box_id"], name: "index_booking_series_on_box_id"
    t.index ["renter_id"], name: "index_booking_series_on_renter_id"
  end

  create_table "bookings", force: :cascade do |t|
    t.bigint "box_id", null: false
    t.bigint "renter_id", null: false
    t.bigint "booking_series_id"
    t.datetime "start_at", null: false
    t.datetime "end_at", null: false
    t.integer "hours", null: false
    t.integer "status", default: 0, null: false
    t.integer "total_amount_cents", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "payment_expires_at"
    t.integer "booking_type", default: 0, null: false
    t.bigint "jornada_definition_id"
    t.bigint "reschedule_credit_id"
    t.integer "discount_cents", default: 0, null: false
    t.jsonb "pricing_breakdown", default: {}, null: false
    t.integer "duration_minutes", null: false
    t.datetime "manually_confirmed_at"
    t.bigint "discount_code_id"
    t.integer "promo_discount_cents", default: 0, null: false
    t.datetime "terms_accepted_at"
    t.bigint "spot_offer_id"
    t.integer "reschedule_modifications_count", default: 0, null: false
    t.integer "promo_discount_uses", default: 0, null: false
    t.index ["booking_series_id"], name: "index_bookings_on_booking_series_id"
    t.index ["box_id", "start_at", "end_at"], name: "index_bookings_on_box_id_and_start_at_and_end_at"
    t.index ["box_id"], name: "index_bookings_on_box_id"
    t.index ["discount_code_id"], name: "index_bookings_on_discount_code_id"
    t.index ["jornada_definition_id"], name: "index_bookings_on_jornada_definition_id"
    t.index ["renter_id", "status"], name: "index_bookings_on_renter_id_and_status"
    t.index ["renter_id"], name: "index_bookings_on_renter_id"
    t.index ["reschedule_credit_id"], name: "index_bookings_on_reschedule_credit_id"
    t.index ["spot_offer_id"], name: "index_bookings_on_spot_offer_id"
    t.index ["status", "payment_expires_at"], name: "index_bookings_on_status_and_payment_expires_at"
    t.exclusion_constraint "box_id WITH =, tsrange(start_at, end_at, '[)'::text) WITH &&", where: "status = ANY (ARRAY[0, 1])", using: :gist, name: "bookings_no_overlap"
  end

  create_table "boxes", force: :cascade do |t|
    t.bigint "owner_id"
    t.string "title", null: false
    t.text "description"
    t.string "address", null: false
    t.string "commune", null: false
    t.string "city", default: "Santiago", null: false
    t.decimal "latitude", precision: 10, scale: 7
    t.decimal "longitude", precision: 10, scale: 7
    t.integer "box_type", default: 0, null: false
    t.integer "price_per_hour_cents", default: 0, null: false
    t.integer "minimum_hours", default: 1, null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "office_id"
    t.integer "capacity"
    t.string "dimensions"
    t.integer "slot_duration_minutes", default: 60, null: false
    t.integer "minimum_slots", default: 1, null: false
    t.integer "reschedule_notice_hours"
    t.integer "display_position", default: 0, null: false
    t.index ["box_type"], name: "index_boxes_on_box_type"
    t.index ["city"], name: "index_boxes_on_city"
    t.index ["commune"], name: "index_boxes_on_commune"
    t.index ["office_id"], name: "index_boxes_on_office_id"
    t.index ["owner_id"], name: "index_boxes_on_owner_id"
    t.index ["status"], name: "index_boxes_on_status"
  end

  create_table "discount_codes", force: :cascade do |t|
    t.string "code", null: false
    t.integer "discount_type", default: 0, null: false
    t.integer "percent"
    t.integer "amount_cents"
    t.datetime "starts_at", null: false
    t.datetime "ends_at", null: false
    t.boolean "active", default: true, null: false
    t.integer "max_uses"
    t.integer "redemptions_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "applies_to_hourly", default: true, null: false
    t.boolean "applies_to_slot_based", default: true, null: false
    t.boolean "applies_to_jornada", default: true, null: false
    t.integer "max_uses_per_user"
    t.integer "allowed_weekdays", default: [], null: false, array: true
    t.bigint "allowed_space_ids", default: [], null: false, array: true
    t.time "allowed_start_time"
    t.time "allowed_end_time"
    t.index "lower((code)::text)", name: "index_discount_codes_on_lower_code", unique: true
  end

  create_table "equipment_items", force: :cascade do |t|
    t.string "name", null: false
    t.integer "position", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "price_per_hour_cents"
    t.index ["name"], name: "index_equipment_items_on_name", unique: true
  end

  create_table "faqs", force: :cascade do |t|
    t.string "question", null: false
    t.text "answer", null: false
    t.integer "position", default: 0, null: false
    t.boolean "visible", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "favorites", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "box_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["box_id"], name: "index_favorites_on_box_id"
    t.index ["user_id", "box_id"], name: "index_favorites_on_user_id_and_box_id", unique: true
    t.index ["user_id"], name: "index_favorites_on_user_id"
  end

  create_table "gallery_items", force: :cascade do |t|
    t.integer "position", default: 0, null: false
    t.string "tag"
    t.string "alt_text"
    t.boolean "visible", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["position"], name: "index_gallery_items_on_position"
  end

  create_table "gallery_tags", force: :cascade do |t|
    t.string "label", null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["label"], name: "index_gallery_tags_on_label", unique: true
  end

  create_table "home_highlights", force: :cascade do |t|
    t.string "title", null: false
    t.string "description", null: false
    t.integer "position", default: 0, null: false
    t.boolean "visible", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "icon_key", default: "check_circle", null: false
  end

  create_table "invoices", force: :cascade do |t|
    t.bigint "payment_id", null: false
    t.bigint "user_id", null: false
    t.string "folio"
    t.string "provider", null: false
    t.string "provider_id"
    t.string "pdf_url"
    t.integer "status", default: 0, null: false
    t.jsonb "raw_response", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["payment_id"], name: "index_invoices_on_payment_id", unique: true
    t.index ["user_id"], name: "index_invoices_on_user_id"
  end

  create_table "jornada_definitions", force: :cascade do |t|
    t.bigint "space_id"
    t.bigint "office_id"
    t.string "name", null: false
    t.time "start_time", null: false
    t.time "end_time", null: false
    t.integer "price_cents", null: false
    t.boolean "active", default: true, null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["office_id"], name: "index_jornada_definitions_on_office_id"
    t.index ["space_id"], name: "index_jornada_definitions_on_space_id"
  end

  create_table "membership_plans", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.text "benefits"
    t.integer "price_cents", null: false
    t.integer "billing_period", default: 0, null: false
    t.integer "discount_percent", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "memberships", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "membership_plan_id", null: false
    t.integer "status", default: 0, null: false
    t.datetime "starts_at", null: false
    t.datetime "expires_at", null: false
    t.string "mercadopago_payment_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["membership_plan_id"], name: "index_memberships_on_membership_plan_id"
    t.index ["user_id", "status"], name: "index_memberships_on_user_id_and_status"
    t.index ["user_id"], name: "index_memberships_on_user_id"
  end

  create_table "offices", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.string "address", null: false
    t.string "commune", null: false
    t.string "city", default: "Santiago", null: false
    t.decimal "latitude", precision: 10, scale: 7
    t.decimal "longitude", precision: 10, scale: 7
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "password_reset_requests", force: :cascade do |t|
    t.string "email", null: false
    t.bigint "user_id"
    t.integer "status", default: 0, null: false
    t.datetime "resolved_at"
    t.bigint "resolved_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_password_reset_requests_on_created_at"
    t.index ["resolved_by_id"], name: "index_password_reset_requests_on_resolved_by_id"
    t.index ["status"], name: "index_password_reset_requests_on_status"
    t.index ["user_id"], name: "index_password_reset_requests_on_user_id"
  end

  create_table "payments", force: :cascade do |t|
    t.bigint "booking_id"
    t.bigint "payer_id", null: false
    t.string "mercadopago_preference_id"
    t.string "mercadopago_payment_id"
    t.integer "status", default: 0, null: false
    t.integer "amount_cents", default: 0, null: false
    t.jsonb "raw_webhook", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "payment_kind", default: 0, null: false
    t.bigint "membership_id"
    t.bigint "spot_offer_id"
    t.index ["booking_id"], name: "index_payments_on_booking_id", unique: true
    t.index ["membership_id"], name: "index_payments_on_membership_id"
    t.index ["mercadopago_payment_id"], name: "index_payments_on_mercadopago_payment_id"
    t.index ["mercadopago_preference_id"], name: "index_payments_on_mercadopago_preference_id"
    t.index ["payer_id"], name: "index_payments_on_payer_id"
    t.index ["spot_offer_id"], name: "index_payments_on_spot_offer_id"
  end

  create_table "pricing_rules", force: :cascade do |t|
    t.string "name", null: false
    t.integer "rule_type", null: false
    t.jsonb "config", default: {}, null: false
    t.boolean "active", default: true, null: false
    t.boolean "stackable", default: true, null: false
    t.integer "priority", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "space_id"
    t.index ["space_id"], name: "index_pricing_rules_on_space_id"
  end

  create_table "professional_profiles", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "rut", null: false
    t.integer "validation_status", default: 0, null: false
    t.jsonb "superintendencia_data", default: {}
    t.text "rejection_reason"
    t.integer "age"
    t.string "gender"
    t.boolean "interested_in_networking"
    t.boolean "onboarding_completed", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "profession"
    t.index ["rut"], name: "index_professional_profiles_on_rut", unique: true
    t.index ["user_id"], name: "index_professional_profiles_on_user_id", unique: true
    t.index ["validation_status"], name: "index_professional_profiles_on_validation_status"
  end

  create_table "reschedule_credits", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "source_booking_id"
    t.bigint "applied_booking_id"
    t.integer "amount_cents", null: false
    t.integer "hours", null: false
    t.integer "status", default: 0, null: false
    t.datetime "expires_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["applied_booking_id"], name: "index_reschedule_credits_on_applied_booking_id"
    t.index ["source_booking_id"], name: "index_reschedule_credits_on_source_booking_id"
    t.index ["user_id"], name: "index_reschedule_credits_on_user_id"
  end

  create_table "schedule_block_overrides", force: :cascade do |t|
    t.bigint "schedule_block_id", null: false
    t.bigint "space_id", null: false
    t.date "date", null: false
    t.boolean "blocked", default: false, null: false
    t.integer "price_cents"
    t.string "reason"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.time "start_time"
    t.time "end_time"
    t.index ["schedule_block_id", "date"], name: "index_schedule_block_overrides_on_schedule_block_id_and_date", unique: true
    t.index ["schedule_block_id"], name: "index_schedule_block_overrides_on_schedule_block_id"
    t.index ["space_id", "date"], name: "index_schedule_block_overrides_on_space_id_and_date"
    t.index ["space_id"], name: "index_schedule_block_overrides_on_space_id"
  end

  create_table "schedule_blocks", force: :cascade do |t|
    t.bigint "space_id", null: false
    t.integer "day_of_week", null: false
    t.time "start_time", null: false
    t.time "end_time", null: false
    t.integer "price_cents", null: false
    t.string "name"
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.date "effective_until"
    t.index ["space_id", "day_of_week", "position"], name: "index_schedule_blocks_on_space_id_and_day_of_week_and_position"
    t.index ["space_id"], name: "index_schedule_blocks_on_space_id"
  end

  create_table "site_settings", force: :cascade do |t|
    t.string "key", null: false
    t.text "value"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_site_settings_on_key", unique: true
  end

  create_table "slot_rates", force: :cascade do |t|
    t.bigint "space_id", null: false
    t.string "name", null: false
    t.time "start_time", null: false
    t.time "end_time", null: false
    t.integer "price_per_slot_cents", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "block_price_cents"
    t.index ["space_id", "position"], name: "index_slot_rates_on_space_id_and_position"
    t.index ["space_id"], name: "index_slot_rates_on_space_id"
  end

  create_table "social_contacts", force: :cascade do |t|
    t.string "name", null: false
    t.string "username"
    t.string "url", null: false
    t.integer "position", default: 0, null: false
    t.boolean "visible", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "space_amenity_assignments", force: :cascade do |t|
    t.bigint "space_id", null: false
    t.bigint "amenity_tag_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["amenity_tag_id"], name: "index_space_amenity_assignments_on_amenity_tag_id"
    t.index ["space_id", "amenity_tag_id"], name: "index_space_amenity_assignments_on_space_and_tag", unique: true
    t.index ["space_id"], name: "index_space_amenity_assignments_on_space_id"
  end

  create_table "space_equipment_items", force: :cascade do |t|
    t.bigint "space_id", null: false
    t.bigint "equipment_item_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["equipment_item_id"], name: "index_space_equipment_items_on_equipment_item_id"
    t.index ["space_id", "equipment_item_id"], name: "index_space_equipment_items_on_space_id_and_equipment_item_id", unique: true
    t.index ["space_id"], name: "index_space_equipment_items_on_space_id"
  end

  create_table "space_photos", force: :cascade do |t|
    t.bigint "box_id", null: false
    t.integer "position", default: 0, null: false
    t.string "caption"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["box_id", "position"], name: "index_space_photos_on_box_id_and_position"
  end

  create_table "spot_offers", force: :cascade do |t|
    t.bigint "space_id", null: false
    t.bigint "created_by_id", null: false
    t.bigint "profesional_id"
    t.string "token", null: false
    t.string "title"
    t.integer "total_price_cents", null: false
    t.date "starts_on", null: false
    t.date "ends_on", null: false
    t.time "daily_start_time", null: false
    t.time "daily_end_time", null: false
    t.integer "status", default: 0, null: false
    t.integer "occurrence_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "weekdays", default: [0, 1, 2, 3, 4, 5, 6], null: false, array: true
    t.index ["created_by_id"], name: "index_spot_offers_on_created_by_id"
    t.index ["profesional_id"], name: "index_spot_offers_on_profesional_id"
    t.index ["space_id"], name: "index_spot_offers_on_space_id"
    t.index ["token"], name: "index_spot_offers_on_token", unique: true
  end

  create_table "testimonials", force: :cascade do |t|
    t.bigint "box_id"
    t.bigint "profesional_id"
    t.bigint "booking_id"
    t.integer "rating"
    t.text "body"
    t.boolean "visible", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "author_name"
    t.index ["booking_id"], name: "index_testimonials_on_booking_id", unique: true
    t.index ["box_id"], name: "index_testimonials_on_box_id"
    t.index ["profesional_id"], name: "index_testimonials_on_profesional_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", default: "", null: false
    t.integer "role", default: 2, null: false
    t.string "mercadopago_user_id"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "banned_at"
    t.datetime "professional_verified_at"
    t.index ["banned_at"], name: "index_users_on_banned_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["professional_verified_at"], name: "index_users_on_professional_verified_at"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  add_foreign_key "availability_blocks", "boxes"
  add_foreign_key "availability_rules", "boxes"
  add_foreign_key "booking_series", "boxes"
  add_foreign_key "booking_series", "users", column: "renter_id"
  add_foreign_key "bookings", "booking_series"
  add_foreign_key "bookings", "boxes"
  add_foreign_key "bookings", "discount_codes"
  add_foreign_key "bookings", "jornada_definitions"
  add_foreign_key "bookings", "reschedule_credits"
  add_foreign_key "bookings", "spot_offers"
  add_foreign_key "bookings", "users", column: "renter_id"
  add_foreign_key "boxes", "offices"
  add_foreign_key "boxes", "users", column: "owner_id"
  add_foreign_key "favorites", "boxes"
  add_foreign_key "favorites", "users"
  add_foreign_key "invoices", "payments"
  add_foreign_key "invoices", "users"
  add_foreign_key "jornada_definitions", "boxes", column: "space_id"
  add_foreign_key "jornada_definitions", "offices"
  add_foreign_key "memberships", "membership_plans"
  add_foreign_key "memberships", "users"
  add_foreign_key "password_reset_requests", "users"
  add_foreign_key "password_reset_requests", "users", column: "resolved_by_id"
  add_foreign_key "payments", "bookings"
  add_foreign_key "payments", "memberships"
  add_foreign_key "payments", "spot_offers"
  add_foreign_key "payments", "users", column: "payer_id"
  add_foreign_key "pricing_rules", "boxes", column: "space_id"
  add_foreign_key "professional_profiles", "users"
  add_foreign_key "reschedule_credits", "bookings", column: "applied_booking_id"
  add_foreign_key "reschedule_credits", "bookings", column: "source_booking_id"
  add_foreign_key "reschedule_credits", "users"
  add_foreign_key "schedule_block_overrides", "boxes", column: "space_id"
  add_foreign_key "schedule_block_overrides", "schedule_blocks"
  add_foreign_key "schedule_blocks", "boxes", column: "space_id"
  add_foreign_key "slot_rates", "boxes", column: "space_id"
  add_foreign_key "space_amenity_assignments", "amenity_tags"
  add_foreign_key "space_amenity_assignments", "boxes", column: "space_id"
  add_foreign_key "space_equipment_items", "boxes", column: "space_id"
  add_foreign_key "space_equipment_items", "equipment_items"
  add_foreign_key "space_photos", "boxes"
  add_foreign_key "spot_offers", "boxes", column: "space_id"
  add_foreign_key "spot_offers", "users", column: "created_by_id"
  add_foreign_key "spot_offers", "users", column: "profesional_id"
  add_foreign_key "testimonials", "bookings"
  add_foreign_key "testimonials", "boxes"
  add_foreign_key "testimonials", "users", column: "profesional_id"
end
