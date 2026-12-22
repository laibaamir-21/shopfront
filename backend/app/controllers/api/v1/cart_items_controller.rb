module Api
  module V1
    class CartItemsController < BaseController
      def create
        cart = current_cart(create_if_missing: true)
        product = Product.find(params[:product_id])
        item = cart.cart_items.find_or_initialize_by(product: product)
        item.quantity = (item.quantity || 0) + 1

        if item.save
          render json: {
            message: "Added #{product.name} to your cart.",
            cart: serialize_cart(cart)
          }, status: :created
        else
          render json: { errors: item.errors.full_messages, cart: serialize_cart(cart) }, status: :unprocessable_entity
        end
      end

      def update
        cart = current_cart(create_if_missing: true)
        item = cart.cart_items.find(params[:id])

        if item.update(cart_item_params)
          render json: { message: "Cart updated.", cart: serialize_cart(cart) }
        else
          render json: { errors: item.errors.full_messages, cart: serialize_cart(cart) }, status: :unprocessable_entity
        end
      end

      def destroy
        cart = current_cart(create_if_missing: true)
        item = cart.cart_items.find(params[:id])
        item.destroy!
        render json: { message: "Item removed.", cart: serialize_cart(cart) }
      end

      private

      def cart_item_params
        params.require(:cart_item).permit(:quantity)
      end
    end
  end
end
