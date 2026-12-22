module Api
  module V1
    class OrdersController < BaseController
      before_action :require_auth!

      def index
        orders = current_user.orders.includes(line_items: :product).order(created_at: :desc)
        render json: { orders: orders.map { |o| serialize_order(o) } }
      end

      def show
        order = current_user.orders.includes(line_items: :product).find(params[:id])
        render json: { order: serialize_order(order) }
      end

      def checkout
        cart = current_cart(create_if_missing: true)
        cart_items = cart.cart_items.includes(:product)

        if cart_items.empty?
          return render json: { error: "Your cart is empty." }, status: :unprocessable_entity
        end

        order = nil
        error_message = nil

        ActiveRecord::Base.transaction do
          order = current_user.orders.create!(total_price: 0, status: "paid")

          cart_items.each do |item|
            if item.product.stock_quantity < item.quantity
              error_message = "Not enough stock for #{item.product.name}."
              raise ActiveRecord::Rollback
            end

            order.line_items.create!(
              product: item.product,
              quantity: item.quantity,
              price: item.product.price
            )

            item.product.update!(stock_quantity: item.product.stock_quantity - item.quantity)
          end

          order.update!(total_price: order.line_items.sum { |li| li.price * li.quantity })
          cart.cart_items.destroy_all
        end

        if error_message.nil? && order&.persisted? && order.line_items.any?
          render json: {
            message: "Order placed successfully!",
            order: serialize_order(order.reload)
          }, status: :created
        else
          render json: {
            error: error_message || "Checkout failed — one or more items are out of stock."
          }, status: :unprocessable_entity
        end
      end
    end
  end
end
