class CategoriesController < ApplicationController
  def index
    res = api.get("/api/v1/categories")
    @categories = res[:ok] ? Array(res[:data]["categories"]).map { |c| ApiModels::Category.new(c) } : []
  end

  def show
    res = api.get("/api/v1/categories/#{params[:id]}")
    if res[:ok]
      @category = ApiModels::Category.new(res[:data]["category"])
      @products = Array(res[:data]["products"]).map { |p| ApiModels::Product.new(p) }
    else
      redirect_to categories_path, alert: "Category not found."
    end
  end
end
