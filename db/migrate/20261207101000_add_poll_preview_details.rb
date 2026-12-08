class AddPollPreviewDetails < ActiveRecord::Migration[8.1]
  def change
    add_column :chapter_polls, :ends_at, :datetime
    add_column :chapter_polls, :author_comment, :text
  end
end
