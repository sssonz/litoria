class MemberSessionsController < ApplicationController
  def new
  end

  def create
    user = User.find_by("LOWER(email) = ?", params[:email].to_s.strip.downcase)
    if user&.invited? && user.authenticate(params[:password])
      reset_session
      session[:user_id] = user.id
      redirect_to root_path
    else
      flash.now[:alert] = "Проверьте почту и пароль. Доступ открывается после принятия приглашения."
      render :new, status: :unprocessable_entity
    end
  end
end
