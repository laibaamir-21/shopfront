class CartsController < ApplicationController
  def show
    cart = current_cart_data
    @cart_items = Array(cart["items"]).map { |item| ApiModels::CartItem.new(item) }
  end
end
