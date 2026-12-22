require "api_client"

class ApplicationController < ActionController::Base
  helper_method :current_user, :current_cart_count

  private

  def api
    @api ||= ApiClient.new(
      token: session[:auth_token],
      cart_id: session[:guest_cart_id]
    )
  end

  def current_user
    return @current_user if defined?(@current_user)

    @current_user = session[:user_data].present? ? ApiModels::User.new(session[:user_data]) : nil
  end

  def current_cart_data
    return @current_cart_data if defined?(@current_cart_data)

    res = api.get("/api/v1/cart")
    if res[:ok] && res[:data]["cart"]
      @current_cart_data = res[:data]["cart"]
      session[:guest_cart_id] = @current_cart_data["id"] unless current_user
    else
      @current_cart_data = { "id" => nil, "items" => [], "total_quantity" => 0, "total_price" => 0.0 }
    end
    @current_cart_data
  end

  def current_cart_count
    current_cart_data["total_quantity"].to_i
  end

  def require_login
    unless current_user
      session[:return_to] = request.fullpath
      flash[:alert] = "Please log in to continue."
      redirect_to login_path
    end
  end

  def require_admin
    unless current_user&.admin?
      flash[:alert] = "You are not authorized to access this page."
      redirect_to root_path
    end
  end

  def encode_image_upload(uploaded_file)
    return nil unless uploaded_file.respond_to?(:read)

    require "base64"
    {
      filename: uploaded_file.original_filename,
      content_type: uploaded_file.content_type,
      data: Base64.strict_encode64(uploaded_file.read)
    }
  end
end
