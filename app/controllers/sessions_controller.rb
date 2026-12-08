class SessionsController < ApplicationController
  def new
  end

  def create
    email = params[:email].to_s.strip.downcase
    user = User.find_by(email: email)

    if user&.authenticate(params[:password]) && user.role == "admin"
      reset_session
      session[:user_id] = user.id

      redirect_to admin_root_path, notice: "Вы успешно вошли как администратор."
    else
      flash.now[:alert] = "Неверный email, пароль или недостаточно прав."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    destination = current_user&.role == "user" ? member_login_path : login_path
    reset_session
    redirect_to destination, notice: "Вы вышли из аккаунта."
  end
end
