module Api
  module V1
    class WorksController < CatalogController
      PAGE_SIZE = 18

      def index
        scope = catalog.includes(:user, :fandom, :tags, cover_attachment: :blob).order(id: :desc)
        terms = params[:q].to_s.first(80).unicode_normalize.downcase.split
        page = [ params[:page].to_i, 1 ].max.clamp(1, 1_000_000)
        if terms.any?
          scope = scope.select do |work|
            text = [ work.title, work.user.username, work.fandom.name ].join(" ").unicode_normalize.downcase
            terms.all? { |term| text.include?(term) }
          end
          items = scope.slice((page - 1) * PAGE_SIZE, PAGE_SIZE + 1) || []
        else
          items = scope.offset((page - 1) * PAGE_SIZE).limit(PAGE_SIZE + 1).to_a
        end
        render json: { works: items.first(PAGE_SIZE).map { |work| work_item(work) },
                       page: page, next_page: items.size > PAGE_SIZE ? page + 1 : nil }
      end

      def show
        work = catalog.includes(:user, :fandom, :tags, cover_attachment: :blob).find(params[:id])
        render json: { work: work_item(work).merge(
          chapters: work.chapters.order(:position, :id).map { |chapter| chapter_item(chapter) }
        ) }
      end

      def cover
        work = catalog.with_attached_cover.find(params[:id])
        return not_found unless work.cover.attached?

        send_data work.cover.download, type: work.cover.content_type, disposition: "inline"
      end

      private

      def work_item(work)
        warnings, tags = work.tags.sort_by(&:name).partition { |tag| tag.kind == "warning" }
        {
          id: work.id, title: work.title, summary: work.summary, author: work.user.username,
          fandom: work.fandom.name, rating: work.rating, status: work.status, work_type: work.work_type,
          tags: tags.map(&:name), warnings: warnings.map(&:name),
          cover_url: work.cover.attached? ? cover_api_v1_work_path(work) : nil
        }
      end
    end
  end
end
