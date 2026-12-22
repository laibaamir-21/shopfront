require "will_paginate/collection"

class ProductsController < ApplicationController
  def index
    page = [ params.fetch(:page, 1).to_i, 1 ].max
    per_page = 6

    res = api.get("/api/v1/products", params: {
      query: params[:query],
      category_id: params[:category_id],
      page: page,
      per_page: per_page
    })

    if res[:ok]
      items = Array(res[:data]["products"]).map { |p| ApiModels::Product.new(p) }
      total = res[:data].dig("pagination", "total").to_i
      @products = WillPaginate::Collection.create(page, per_page, total) do |pager|
        pager.replace(items)
      end
      @categories = Array(res[:data]["categories"]).map { |c| ApiModels::Category.new(c) }
    else
      @products = WillPaginate::Collection.create(1, per_page, 0) { |p| p.replace([]) }
      @categories = []
      flash.now[:alert] = res[:data]["error"] || "Could not load products."
    end
  end

  def show
    res = api.get("/api/v1/products/#{params[:id]}")
    if res[:ok]
      @product = ApiModels::Product.new(res[:data]["product"])
      @related_products = Array(res[:data]["related_products"]).map { |p| ApiModels::Product.new(p) }
    else
      redirect_to products_path, alert: "Product not found."
    end
  end
end
