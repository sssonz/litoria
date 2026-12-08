class HomeController < ApplicationController
  def index
    @works = visible_work_scope.includes(:user, :fandom, :tags).all

    @rubrics = Rubric.includes(:works)
                     .order(created_at: :desc)
  end
end
