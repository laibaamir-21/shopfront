class SessionsController < ApplicationController
  def new
  end

  def create
    res = api.post("/api/v1/login", body: {
      email: params[:email],
      password: params[:password]
    })

    if res[:ok]
      guest_cart_id = session[:guest_cart_id]
      session[:auth_token] = res[:data]["token"]
      session[:user_data] = res[:data]["user"]
      session.delete(:guest_cart_id)

      # Merge guest cart into authenticated user's cart
      if guest_cart_id.present?
        ApiClient.new(token: session[:auth_token]).post("/api/v1/cart/merge", body: { guest_cart_id: guest_cart_id })
      end

      user = ApiModels::User.new(res[:data]["user"])
      if user.admin?
        redirect_to admin_root_path, notice: "Signed in as Administrator."
      else
        redirect_to products_path, notice: "Logged in successfully."
      end
    else
      flash.now[:alert] = res[:data]["error"] || "Invalid email or password."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    session.delete(:auth_token)
    session.delete(:user_data)
    session.delete(:guest_cart_id)
    flash[:notice] = "Logged out."
    redirect_to root_path
  end
end
