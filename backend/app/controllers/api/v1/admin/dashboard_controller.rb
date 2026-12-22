module Api
  module V1
    module Admin
      class DashboardController < BaseController
        def index
          total_revenue = Order.where(status: %w[paid shipped delivered]).sum(:total_price).to_f
          order_count = Order.count
          low_stock = Product.includes(:category).where("stock_quantity <= ?", 5).order(:stock_quantity)
          recent_orders = Order.includes(:user, line_items: :product).order(created_at: :desc).limit(5)

          render json: {
            total_revenue: total_revenue,
            order_count: order_count,
            low_stock_products: low_stock.map(&:as_api_json),
            recent_orders: recent_orders.map { |o| serialize_order(o) }
          }
        end
      end
    end
  end
end
