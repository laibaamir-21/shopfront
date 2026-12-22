module Admin
  class DashboardController < BaseController
    def index
      res = api.get("/api/v1/admin/dashboard")
      if res[:ok]
        @total_revenue = res[:data]["total_revenue"].to_f
        @order_count = res[:data]["order_count"].to_i
        @low_stock_products = Array(res[:data]["low_stock_products"]).map { |p| ApiModels::Product.new(p) }
        @recent_orders = Array(res[:data]["recent_orders"]).map { |o| ApiModels::Order.new(o) }
      else
        @total_revenue = 0.0
        @order_count = 0
        @low_stock_products = []
        @recent_orders = []
        flash.now[:alert] = res[:data]["error"] || "Could not load dashboard."
      end
    end
  end
end
