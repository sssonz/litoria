class HomeController < ApplicationController
  def index
    @works = visible_work_scope.includes(:user, :fandom, :tags).all
    @home_query = params[:q].is_a?(String) ? params[:q].strip.first(100) : ""
    @home_filters = params.permit(:category, :fandom, :pairing, :rating)
                          .to_h.reject { |_key, value| value.blank? }

    works = @works.to_a
    published = works.select { |work| %w[ongoing completed].include?(work.status) }
    pairings = published.flat_map(&:tags).uniq.select { |tag| tag.name.include?("/") }

    @home_filter_groups = [
      [ "Категории", "category", published.map(&:work_type).uniq.map { |type|
        [ type, { "fanfiction" => "Фанфики", "original" => "Ориджиналы" }.fetch(type, type) ]
      } ],
      [ "Популярные фэндомы", "fandom", published.filter_map(&:fandom).uniq.first(8).map { |fandom|
        [ fandom.id.to_s, fandom.name ]
      } ],
      [ "Популярные пейринги", "pairing", pairings.first(8).map { |tag| [ tag.id.to_s, tag.name ] } ],
      [ "Рейтинг", "rating", published.map(&:rating).compact.uniq.sort.map { |rating| [ rating, rating ] } ]
    ]

    terms = @home_query.downcase.split

    @works = works.select do |work|
      text = [ work.title, work.summary, work.fandom&.name, *work.tags.map(&:name) ]
        .compact.join(" ").downcase

      terms.all? { |term| text.include?(term) } &&
        (!@home_filters["category"] || work.work_type == @home_filters["category"]) &&
        (!@home_filters["fandom"] || work.fandom_id.to_s == @home_filters["fandom"]) &&
        (!@home_filters["rating"] || work.rating == @home_filters["rating"]) &&
        (!@home_filters["pairing"] || work.tags.any? { |tag| tag.id.to_s == @home_filters["pairing"] })
    end
    @rubrics = Rubric.includes(:works)
                     .order(created_at: :desc)
  end
end
