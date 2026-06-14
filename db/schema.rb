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

ActiveRecord::Schema[8.1].define(version: 2026_06_14_093021) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.boolean "required", default: false, null: false
    t.datetime "updated_at", null: false
  end

  create_table "tags_tasks", id: false, force: :cascade do |t|
    t.bigint "tag_id", null: false
    t.bigint "task_id", null: false
    t.index ["tag_id", "task_id"], name: "index_tags_tasks_on_tag_id_and_task_id"
    t.index ["task_id", "tag_id"], name: "index_tags_tasks_on_task_id_and_tag_id"
  end

  create_table "task_occurrences", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name"
    t.date "occurrence_date", null: false
    t.datetime "scheduled_at"
    t.string "status", default: "new", null: false
    t.bigint "task_id", null: false
    t.datetime "updated_at", null: false
    t.index ["occurrence_date"], name: "index_task_occurrences_on_occurrence_date"
    t.index ["status"], name: "index_task_occurrences_on_status"
    t.index ["task_id", "occurrence_date"], name: "index_task_occurrences_on_task_id_and_occurrence_date", unique: true
    t.index ["task_id"], name: "index_task_occurrences_on_task_id"
  end

  create_table "tasks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "default_status", default: "new", null: false
    t.text "description"
    t.date "ends_on"
    t.string "name", null: false
    t.jsonb "recurrence_config", default: {}, null: false
    t.integer "recurrence_interval", default: 1, null: false
    t.string "recurrence_type", default: "none", null: false
    t.time "scheduled_time"
    t.date "starts_on", null: false
    t.datetime "updated_at", null: false
    t.index ["ends_on"], name: "index_tasks_on_ends_on"
    t.index ["recurrence_type"], name: "index_tasks_on_recurrence_type"
    t.index ["starts_on"], name: "index_tasks_on_starts_on"
  end

  add_foreign_key "task_occurrences", "tasks"
end
