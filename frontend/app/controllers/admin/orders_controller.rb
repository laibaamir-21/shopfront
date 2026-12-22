module Admin
  class OrdersController < BaseController
    def index
      res = api.get("/api/v1/admin/orders")
      @orders = res[:ok] ? Array(res[:data]["orders"]).map { |o| ApiModels::Order.new(o) } : []
    end

    def show
      res = api.get("/api/v1/admin/orders/#{params[:id]}")
      if res[:ok]
        @order = ApiModels::Order.new(res[:data]["order"])
      else
        redirect_to admin_orders_path, alert: "Order not found."
      end
    end

    def update
      res = api.patch("/api/v1/admin/orders/#{params[:id]}", body: { status: params[:status] })
      if res[:ok]
        redirect_to admin_orders_path, notice: res[:data]["message"] || "Order updated."
      else
        redirect_to admin_orders_path, alert: Array(res[:data]["errors"] || res[:data]["error"]).join(", ")
      end
    end
  end
end
