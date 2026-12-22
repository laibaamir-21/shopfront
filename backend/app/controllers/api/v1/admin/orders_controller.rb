module Api
  module V1
    module Admin
      class OrdersController < BaseController
        def index
          orders = Order.includes(:user, line_items: :product).order(created_at: :desc)
          render json: { orders: orders.map { |o| serialize_order(o) } }
        end

        def show
          order = Order.includes(:user, line_items: :product).find(params[:id])
          render json: { order: serialize_order(order) }
        end

        def update
          order = Order.find(params[:id])
          if order.update(status: params[:status])
            render json: {
              message: "Order ##{order.id} marked as #{order.status}.",
              order: serialize_order(order)
            }
          else
            render json: { errors: order.errors.full_messages }, status: :unprocessable_entity
          end
        end
      end
    end
  end
end
