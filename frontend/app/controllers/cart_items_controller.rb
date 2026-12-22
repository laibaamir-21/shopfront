class CartItemsController < ApplicationController
  def create
    res = api.post("/api/v1/cart_items", body: { product_id: params[:product_id] })

    if res[:data]["cart"] && !current_user
      session[:guest_cart_id] = res[:data]["cart"]["id"]
    end

    if res[:ok]
      flash[:notice] = res[:data]["message"] || "Added to your cart."
    else
      flash[:alert] = Array(res[:data]["errors"] || res[:data]["error"]).join(", ")
    end

    redirect_back fallback_location: product_path(params[:product_id])
  end

  def update
    qty = params.require(:cart_item).permit(:quantity)[:quantity]
    res = api.patch("/api/v1/cart_items/#{params[:id]}", body: { cart_item: { quantity: qty } })

    if res[:ok]
      redirect_to cart_path, notice: "Cart updated."
    else
      redirect_to cart_path, alert: Array(res[:data]["errors"] || res[:data]["error"]).join(", ")
    end
  end

  def destroy
    api.delete("/api/v1/cart_items/#{params[:id]}")
    redirect_to cart_path
  end
end
