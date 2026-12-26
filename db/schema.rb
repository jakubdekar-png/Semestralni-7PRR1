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

ActiveRecord::Schema[8.1].define(version: 2026_11_01_100010) do
  create_table "action_text_rich_texts", force: :cascade do |t|
    t.string "name", null: false
    t.text "body"
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["record_type", "record_id", "name"], name: "index_action_text_rich_texts_uniqueness", unique: true
  end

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

  create_table "exam_terms", force: :cascade do |t|
    t.integer "room_id", null: false
    t.integer "teacher_id", null: false
    t.integer "subject_id", null: false
    t.datetime "starts_at", null: false
    t.datetime "registration_deadline"
    t.integer "max_students", null: false
    t.string "note", limit: 255, default: "", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["room_id"], name: "index_exam_terms_on_room_id"
    t.index ["starts_at"], name: "index_exam_terms_on_starts_at"
    t.index ["subject_id", "starts_at"], name: "index_exam_terms_on_subject_id_and_starts_at"
    t.index ["subject_id"], name: "index_exam_terms_on_subject_id"
    t.index ["teacher_id"], name: "index_exam_terms_on_teacher_id"
  end

  create_table "grades", force: :cascade do |t|
    t.string "label", limit: 20, null: false
    t.string "grade_type", default: "Zp", null: false
    t.boolean "passing", default: true, null: false
    t.integer "sort_order", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["grade_type"], name: "index_grades_on_grade_type"
    t.index ["label", "grade_type"], name: "index_grades_on_label_and_grade_type", unique: true
  end

  create_table "rooms", force: :cascade do |t|
    t.string "code", limit: 5, null: false
    t.string "description", limit: 30, null: false
    t.integer "capacity", null: false
    t.string "building"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_rooms_on_code", unique: true
  end

  create_table "student_subjects", force: :cascade do |t|
    t.integer "student_id", null: false
    t.integer "subject_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["student_id", "subject_id"], name: "index_student_subjects_on_student_id_and_subject_id", unique: true
    t.index ["student_id"], name: "index_student_subjects_on_student_id"
    t.index ["subject_id"], name: "index_student_subjects_on_subject_id"
  end

  create_table "students", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "student_code", limit: 10, null: false
    t.string "first_name", limit: 30, null: false
    t.string "last_name", limit: 30, null: false
    t.string "study_program"
    t.integer "study_year", default: 1, null: false
    t.boolean "gdpr_consent", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["last_name"], name: "index_students_on_last_name"
    t.index ["student_code"], name: "index_students_on_student_code", unique: true
    t.index ["user_id"], name: "index_students_on_user_id", unique: true
  end

  create_table "subjects", force: :cascade do |t|
    t.string "code", limit: 10, null: false
    t.string "name", limit: 50, null: false
    t.integer "credits", default: 5, null: false
    t.integer "lecture_hours", default: 2, null: false
    t.integer "seminar_hours", default: 2, null: false
    t.string "completion_type", default: "Zp", null: false
    t.text "annotation", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_subjects_on_code", unique: true
    t.index ["completion_type"], name: "index_subjects_on_completion_type"
  end

  create_table "teacher_subjects", force: :cascade do |t|
    t.integer "teacher_id", null: false
    t.integer "subject_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["subject_id"], name: "index_teacher_subjects_on_subject_id"
    t.index ["teacher_id", "subject_id"], name: "index_teacher_subjects_on_teacher_id_and_subject_id", unique: true
    t.index ["teacher_id"], name: "index_teacher_subjects_on_teacher_id"
  end

  create_table "teachers", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "teacher_code", limit: 20, null: false
    t.string "first_name", limit: 30, null: false
    t.string "last_name", limit: 30, null: false
    t.string "title_before", limit: 20, default: ""
    t.string "title_after", limit: 20, default: ""
    t.string "department"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["last_name"], name: "index_teachers_on_last_name"
    t.index ["teacher_code"], name: "index_teachers_on_teacher_code", unique: true
    t.index ["user_id"], name: "index_teachers_on_user_id", unique: true
  end

  create_table "term_registrations", force: :cascade do |t|
    t.integer "exam_term_id", null: false
    t.integer "student_id", null: false
    t.integer "grade_id"
    t.string "note", default: ""
    t.datetime "registered_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["exam_term_id", "student_id"], name: "index_term_registrations_on_exam_term_id_and_student_id", unique: true
    t.index ["exam_term_id"], name: "index_term_registrations_on_exam_term_id"
    t.index ["grade_id"], name: "index_term_registrations_on_grade_id"
    t.index ["student_id"], name: "index_term_registrations_on_student_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "role", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "exam_terms", "rooms"
  add_foreign_key "exam_terms", "subjects"
  add_foreign_key "exam_terms", "teachers"
  add_foreign_key "student_subjects", "students"
  add_foreign_key "student_subjects", "subjects"
  add_foreign_key "students", "users"
  add_foreign_key "teacher_subjects", "subjects"
  add_foreign_key "teacher_subjects", "teachers"
  add_foreign_key "teachers", "users"
  add_foreign_key "term_registrations", "exam_terms"
  add_foreign_key "term_registrations", "grades"
  add_foreign_key "term_registrations", "students"
end
