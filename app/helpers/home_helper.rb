module HomeHelper
  def home_hot_works(works)
    published = works.select { |work| %w[ongoing completed].include?(work.status) }
    return [] if published.empty?

    ids = published.map(&:id)
    since = 30.days.ago
    chapters = Chapter.where(work_id: ids)

    work_comments = Comment.where(
      commentable_type: Work.polymorphic_name,
      commentable_id: ids,
      created_at: since..
    ).group(:commentable_id).count

    chapter_comments = chapters.joins(:comments)
                               .where(comments: { created_at: since.. })
                               .group("chapters.work_id").count

    new_chapters = chapters.where(created_at: since..).group(:work_id).count

    ranked = published.sort_by do |work|
      id = work.id
      comments = work_comments.fetch(id, 0) + chapter_comments.fetch(id, 0)
      [ -comments, -new_chapters.fetch(id, 0), -work.updated_at.to_i, -id ]
    end.first(3)

    chapter_counts = Chapter.where(work_id: ranked.map(&:id)).group(:work_id).count

    ranked.map do |work|
      id = work.id
      comments = work_comments.fetch(id, 0) + chapter_comments.fetch(id, 0)
      [ work, chapter_counts.fetch(id, 0), comments ]
    end
  end
end
