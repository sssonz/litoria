class CreateChapterPolls < ActiveRecord::Migration[8.1]
  def change
    create_table :chapter_polls do |t|
      t.references :chapter, null: false, index: { unique: true }, foreign_key: { on_delete: :cascade }
      t.string :question, null: false
      t.datetime :closed_at
      t.timestamps
    end

    create_table :chapter_poll_options do |t|
      t.references :chapter_poll, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.string :label, null: false
      t.integer :position, null: false
      t.timestamps

      t.index [ :chapter_poll_id, :position ], unique: true
      t.index [ :chapter_poll_id, :id ], unique: true
      t.check_constraint "position BETWEEN 1 AND 4", name: "chapter_poll_option_position_range"
    end

    create_table :chapter_poll_votes do |t|
      t.references :chapter_poll, null: false, index: false, foreign_key: { on_delete: :cascade }
      t.references :chapter_poll_option, null: false
      t.references :user, null: false, foreign_key: { on_delete: :cascade }
      t.timestamps

      t.index [ :chapter_poll_id, :user_id ], unique: true, name: "one_vote_per_chapter_poll_and_reader"
      t.foreign_key :chapter_poll_options,
                    column: [ :chapter_poll_id, :chapter_poll_option_id ],
                    primary_key: [ :chapter_poll_id, :id ],
                    on_delete: :cascade
    end
  end
end
