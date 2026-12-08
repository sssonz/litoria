module Api
  module V1
    class CatalogController < ActionController::API
      before_action :local_preview
      rescue_from ActiveRecord::RecordNotFound, with: :not_found

      private

      def catalog
        Work.where(status: %w[ongoing completed])
      end

      def local_preview
        response.set_header("Cache-Control", "private, no-store")
        secret = ENV["LITORIA_PREVIEW_TOKEN"].to_s
        supplied = request.headers["X-Litoria-Preview"].to_s
        enabled = (Rails.env.development? || Rails.env.test?) && secret.bytesize >= 32
        return if enabled && request.local? && ActiveSupport::SecurityUtils.secure_compare(secret, supplied)

        not_found
      end

      def not_found
        render json: { error: "Запись не найдена" }, status: :not_found
      end

      def chapter_item(chapter)
        { id: chapter.id, title: chapter.title, position: chapter.position }
      end
    end
  end
end
