class FandomsController < ApplicationController
  before_action :require_member_access, except: :index

  def index
    @fandoms = Fandom.order(:name)
  end

  def show
    @fandom = Fandom.find(params[:id])
    @works = @fandom.works.merge(visible_work_scope).includes(:user, :tags)
  end
end
