class CheckoutsController < ApplicationController
  before_action :require_login

  def new
    cart = current_cart_data
    @cart_items = Array(cart["items"]).map { |i| ApiModels::CartItem.new(i) }
    redirect_to cart_path, alert: "Your cart is empty." if @cart_items.empty?
  end

  def create
    res = api.post("/api/v1/checkout")

    if res[:ok] && res[:data]["order"]
      order = ApiModels::Order.new(res[:data]["order"])
      flash[:notice] = "Order placed successfully!"
      redirect_to order_path(order)
    else
      flash[:alert] = res[:data]["error"] || "Checkout failed — one or more items are out of stock."
      redirect_to cart_path
    end
  end
end
