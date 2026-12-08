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

ActiveRecord::Schema[8.1].define(version: 2026_12_08_110000) do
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

  create_table "chapter_poll_options", force: :cascade do |t|
    t.integer "chapter_poll_id", null: false
    t.string "label", null: false
    t.integer "position", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chapter_poll_id", "id"], name: "index_chapter_poll_options_on_chapter_poll_id_and_id", unique: true
    t.index ["chapter_poll_id", "position"], name: "index_chapter_poll_options_on_chapter_poll_id_and_position", unique: true
    t.check_constraint "position BETWEEN 1 AND 4", name: "chapter_poll_option_position_range"
  end

  create_table "chapter_poll_votes", force: :cascade do |t|
    t.integer "chapter_poll_id", null: false
    t.integer "chapter_poll_option_id", null: false
    t.integer "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chapter_poll_id", "user_id"], name: "one_vote_per_chapter_poll_and_reader", unique: true
    t.index ["chapter_poll_option_id"], name: "index_chapter_poll_votes_on_chapter_poll_option_id"
    t.index ["user_id"], name: "index_chapter_poll_votes_on_user_id"
  end

  create_table "chapter_polls", force: :cascade do |t|
    t.integer "chapter_id", null: false
    t.string "question", null: false
    t.datetime "closed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "ends_at"
    t.text "author_comment"
    t.index ["chapter_id"], name: "index_chapter_polls_on_chapter_id", unique: true
  end

  create_table "chapters", force: :cascade do |t|
    t.string "title"
    t.text "body"
    t.integer "position"
    t.integer "work_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["work_id"], name: "index_chapters_on_work_id"
  end

  create_table "comments", force: :cascade do |t|
    t.text "body"
    t.integer "user_id", null: false
    t.string "commentable_type", null: false
    t.integer "commentable_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["commentable_type", "commentable_id"], name: "index_comments_on_commentable"
    t.index ["user_id"], name: "index_comments_on_user_id"
  end

  create_table "fandoms", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "invitations", force: :cascade do |t|
    t.string "email", null: false
    t.string "token_digest", null: false
    t.datetime "expires_at", null: false
    t.integer "issued_by_id", null: false
    t.integer "recipient_id"
    t.datetime "accepted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["issued_by_id"], name: "index_invitations_on_issued_by_id"
    t.index ["recipient_id"], name: "index_invitations_on_recipient_id"
    t.index ["token_digest"], name: "index_invitations_on_token_digest", unique: true
  end

  create_table "rubric_works", force: :cascade do |t|
    t.integer "rubric_id", null: false
    t.integer "work_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["rubric_id", "work_id"], name: "index_rubric_works_on_rubric_id_and_work_id", unique: true
    t.index ["rubric_id"], name: "index_rubric_works_on_rubric_id"
    t.index ["work_id"], name: "index_rubric_works_on_work_id"
  end

  create_table "rubrics", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "subscribers", force: :cascade do |t|
    t.string "email", null: false
    t.datetime "consented_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_subscribers_on_email", unique: true
  end

  create_table "tags", force: :cascade do |t|
    t.string "name"
    t.string "kind"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "users", force: :cascade do |t|
    t.string "username"
    t.string "email"
    t.text "bio"
    t.string "role"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "password_digest"
  end

  create_table "work_tags", force: :cascade do |t|
    t.integer "work_id", null: false
    t.integer "tag_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tag_id"], name: "index_work_tags_on_tag_id"
    t.index ["work_id"], name: "index_work_tags_on_work_id"
  end

  create_table "works", force: :cascade do |t|
    t.string "title"
    t.text "summary"
    t.string "work_type"
    t.string "rating"
    t.string "status"
    t.integer "user_id", null: false
    t.integer "fandom_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["fandom_id"], name: "index_works_on_fandom_id"
    t.index ["user_id"], name: "index_works_on_user_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "chapter_poll_options", "chapter_polls", on_delete: :cascade
  add_foreign_key "chapter_poll_votes", "chapter_poll_options", column: ["chapter_poll_id", "chapter_poll_option_id"], primary_key: ["chapter_poll_id", "id"], on_delete: :cascade
  add_foreign_key "chapter_poll_votes", "chapter_polls", on_delete: :cascade
  add_foreign_key "chapter_poll_votes", "users", on_delete: :cascade
  add_foreign_key "chapter_polls", "chapters", on_delete: :cascade
  add_foreign_key "chapters", "works"
  add_foreign_key "comments", "users"
  add_foreign_key "invitations", "users", column: "issued_by_id"
  add_foreign_key "invitations", "users", column: "recipient_id"
  add_foreign_key "rubric_works", "rubrics"
  add_foreign_key "rubric_works", "works"
  add_foreign_key "work_tags", "tags"
  add_foreign_key "work_tags", "works"
  add_foreign_key "works", "fandoms"
  add_foreign_key "works", "users"
end
