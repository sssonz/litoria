module Api
  module V1
    class ChaptersController < CatalogController
      def index
        work = catalog.find(params[:work_id])
        chapters = work.chapters.select(:id, :title, :position).order(:position, :id)
        render json: { chapters: chapters.map { |chapter| chapter_item(chapter) } }
      end

      def show
        work = catalog.find(params[:work_id])
        chapter = work.chapters.find(params[:id])
        ordered_ids = work.chapters.order(:position, :id).pluck(:id)
        index = ordered_ids.index(chapter.id)
        render json: {
          chapter: chapter_item(chapter).merge(
            poll: poll_item(chapter.chapter_poll),
            body: chapter.body, work_id: work.id, work_title: work.title,
            previous_id: index.positive? ? ordered_ids[index - 1] : nil,
            next_id: ordered_ids[index + 1]
          )
        }
      end

      private

      def poll_item(poll)
        return unless poll

        counts = poll.votes.group(:chapter_poll_option_id).count
        {
          question: poll.question, status: poll.closed? ? "closed" : "open",
          ends_at: poll.ends_at&.iso8601, author_comment: poll.closed? ? poll.author_comment.presence : nil,
          total_votes: counts.values.sum,
          options: poll.options.map { |option| { id: option.id, label: option.label, votes: poll.closed? ? counts.fetch(option.id, 0) : nil } }
        }
      end
    end
  end
end
