class Admin::InvitationsController < ApplicationController
  before_action { head :forbidden unless admin_signed_in? }
  before_action :disable_cache

  def index
  end

  def create
    token = Invitation.issue!(email: params.expect(:email), admin: current_user)
    @invite_url = invitation_url(invitation_token: token)
    render :index, status: :created
  rescue ActiveRecord::RecordInvalid
    flash.now[:alert] = "Проверьте адрес электронной почты."
    render :index, status: :unprocessable_entity
  end

  private

  def disable_cache
    no_store
  end
end
