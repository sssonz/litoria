class InvitationsController < ApplicationController
  before_action :load_invitation

  def show
  end

  def create
    user = @invitation.accept!(username: params[:username], password: params[:password])
    reset_session
    session[:user_id] = user.id
    redirect_to root_path, notice: "Добро пожаловать в Литорию!"
  rescue ActiveRecord::RecordInvalid => error
    @errors = error.record.errors.full_messages
    render :show, status: :unprocessable_entity
  end

  private

  def load_invitation
    no_store
    response.set_header("Referrer-Policy", "no-referrer")
    @token = params[:invitation_token]
    @invitation = Invitation.for_token!(@token)
  rescue ActiveRecord::RecordNotFound
    render :unavailable, status: :gone
  end
end
