class OrdersController < ApplicationController
  before_action :require_login

  def index
    res = api.get("/api/v1/orders")
    @orders = res[:ok] ? Array(res[:data]["orders"]).map { |o| ApiModels::Order.new(o) } : []
  end

  def show
    res = api.get("/api/v1/orders/#{params[:id]}")
    if res[:ok]
      @order = ApiModels::Order.new(res[:data]["order"])
    else
      redirect_to orders_path, alert: "Order not found."
    end
  end
end
