class UsersController < ApplicationController
  before_action :require_login, only: [ :edit, :update, :show, :destroy ]

  def new
    @user = ApiModels::User.new
  end

  def show
    res = api.get("/api/v1/profile")
    if res[:ok]
      @user = ApiModels::User.new(res[:data]["user"])
      @orders = Array(res[:data]["orders"]).map { |o| ApiModels::Order.new(o) }
    else
      @user = current_user
      @orders = []
    end
  end

  def create
    user_attrs = params.require(:user).permit(:username, :email, :password, :password_confirmation)
    res = api.post("/api/v1/signup", body: user_attrs.to_h)

    if res[:ok]
      session[:auth_token] = res[:data]["token"]
      session[:user_data] = res[:data]["user"]
      flash[:notice] = "Welcome to Shopfront!"
      redirect_to root_path
    else
      @user = ApiModels::User.new(user_attrs.to_h)
      Array(res[:data]["errors"] || res[:data]["error"]).each { |msg| @user.errors.add(:base, msg) }
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @user = current_user
  end

  def update
    user_attrs = params.require(:user).permit(:username, :email, :password, :password_confirmation)
    res = api.patch("/api/v1/profile", body: { user: user_attrs.to_h })

    if res[:ok]
      session[:user_data] = res[:data]["user"]
      flash[:notice] = "Account updated."
      redirect_to user_path(current_user)
    else
      @user = ApiModels::User.new(session[:user_data].merge(user_attrs.to_h.except("password", "password_confirmation")))
      Array(res[:data]["errors"] || res[:data]["error"]).each { |msg| @user.errors.add(:base, msg) }
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    res = api.delete("/api/v1/profile")
    if res[:ok]
      reset_session
      flash[:notice] = "Your account has been permanently deleted."
      redirect_to root_path, status: :see_other
    else
      flash[:alert] = res[:data]["error"] || "Something went wrong. Could not delete account."
      redirect_to user_path(current_user)
    end
  end
end
