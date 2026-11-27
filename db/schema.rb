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

ActiveRecord::Schema[8.1].define(version: 2026_11_18_120000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "accounts", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_accounts_on_email", unique: true
  end

  create_table "attendees", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "event_id", null: false
    t.bigint "docuseal_submitter_id", null: false
    t.string "name", null: false
    t.string "email", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_attendees_on_account_id"
    t.index ["docuseal_submitter_id"], name: "index_attendees_on_docuseal_submitter_id", unique: true
    t.index ["event_id"], name: "index_attendees_on_event_id"
  end

  create_table "documents", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "docuseal_template_id", null: false
    t.bigint "docuseal_submission_id"
    t.bigint "attendee_id"
    t.datetime "archived_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_documents_on_account_id"
    t.index ["attendee_id"], name: "index_documents_on_attendee_id", unique: true
    t.index ["docuseal_submission_id"], name: "index_documents_on_docuseal_submission_id", unique: true
    t.index ["docuseal_template_id"], name: "index_documents_on_docuseal_template_id"
  end

  create_table "docuseal_submissions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "docuseal_template_id", null: false
    t.integer "docuseal_id", null: false
    t.datetime "completed_at"
    t.datetime "expired_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_docuseal_submissions_on_account_id"
    t.index ["docuseal_id"], name: "index_docuseal_submissions_on_docuseal_id", unique: true
    t.index ["docuseal_template_id"], name: "index_docuseal_submissions_on_docuseal_template_id"
  end

  create_table "docuseal_submitters", force: :cascade do |t|
    t.bigint "docuseal_submission_id", null: false
    t.integer "docuseal_id", null: false
    t.string "slug", null: false
    t.string "external_id", null: false
    t.string "name", null: false
    t.string "email"
    t.string "role"
    t.datetime "opened_at"
    t.datetime "started_at"
    t.datetime "declined_at"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["docuseal_id"], name: "index_docuseal_submitters_on_docuseal_id", unique: true
    t.index ["docuseal_submission_id"], name: "index_docuseal_submitters_on_docuseal_submission_id"
    t.index ["external_id"], name: "index_docuseal_submitters_on_external_id", unique: true
    t.index ["slug"], name: "index_docuseal_submitters_on_slug", unique: true
  end

  create_table "docuseal_templates", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "name", null: false
    t.integer "docuseal_id", null: false
    t.string "slug", null: false
    t.string "external_id", null: false
    t.boolean "reusable", default: true, null: false
    t.text "roles", default: "[]", null: false
    t.datetime "archived_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_docuseal_templates_on_account_id"
    t.index ["docuseal_id"], name: "index_docuseal_templates_on_docuseal_id", unique: true
    t.index ["external_id"], name: "index_docuseal_templates_on_external_id", unique: true
    t.index ["slug"], name: "index_docuseal_templates_on_slug", unique: true
  end

  create_table "events", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "docuseal_template_id"
    t.string "slug", null: false
    t.string "name", null: false
    t.string "kind", null: false
    t.date "starts_on", null: false
    t.text "description"
    t.datetime "archived_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_events_on_account_id"
    t.index ["docuseal_template_id"], name: "index_events_on_docuseal_template_id"
    t.index ["slug"], name: "index_events_on_slug", unique: true
  end

  add_foreign_key "attendees", "accounts"
  add_foreign_key "attendees", "docuseal_submitters"
  add_foreign_key "attendees", "events"
  add_foreign_key "documents", "accounts"
  add_foreign_key "documents", "attendees"
  add_foreign_key "documents", "docuseal_submissions"
  add_foreign_key "documents", "docuseal_templates"
  add_foreign_key "docuseal_submissions", "accounts"
  add_foreign_key "docuseal_submissions", "docuseal_templates"
  add_foreign_key "docuseal_submitters", "docuseal_submissions"
  add_foreign_key "docuseal_templates", "accounts"
  add_foreign_key "events", "accounts"
  add_foreign_key "events", "docuseal_templates"
end
