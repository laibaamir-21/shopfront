module Api
  module V1
    class CartsController < BaseController
      def show
        cart = current_cart(create_if_missing: true)
        render json: { cart: serialize_cart(cart) }
      end

      def merge
        require_auth!
        return if performed?

        guest_cart_id = params[:guest_cart_id].presence
        user_cart = current_user.cart || current_user.create_cart!

        if guest_cart_id.present?
          guest_cart = Cart.find_by(id: guest_cart_id, user_id: nil)
          if guest_cart
            ActiveRecord::Base.transaction do
              guest_cart.cart_items.each do |item|
                existing = user_cart.cart_items.find_by(product_id: item.product_id)
                if existing
                  new_qty = [ existing.quantity + item.quantity, item.product.stock_quantity ].min
                  existing.update!(quantity: new_qty) if new_qty > 0
                else
                  item.update!(cart: user_cart)
                end
              end
              guest_cart.destroy!
            end
          end
        end

        render json: { cart: serialize_cart(user_cart) }
      end
    end
  end
end
