module Admin
  class CategoriesController < BaseController
    def index
      res = api.get("/api/v1/admin/categories")
      @categories = res[:ok] ? Array(res[:data]["categories"]).map { |c| ApiModels::Category.new(c) } : []
    end

    def show
      res = api.get("/api/v1/admin/categories/#{params[:id]}")
      if res[:ok]
        @category = ApiModels::Category.new(res[:data]["category"])
        @products = Array(res[:data]["products"]).map { |p| ApiModels::Product.new(p) }
      else
        redirect_to admin_categories_path, alert: "Category not found."
      end
    end

    def new
      @category = ApiModels::Category.new
    end

    def create
      attrs = category_params.to_h
      res = api.post("/api/v1/admin/categories", body: { category: attrs })

      if res[:ok]
        category = ApiModels::Category.new(res[:data]["category"])
        redirect_to admin_category_path(category), notice: "Category created."
      else
        @category = ApiModels::Category.new(attrs)
        Array(res[:data]["errors"] || res[:data]["error"]).each { |m| @category.errors.add(:base, m) }
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      res = api.get("/api/v1/admin/categories/#{params[:id]}")
      if res[:ok]
        @category = ApiModels::Category.new(res[:data]["category"])
      else
        redirect_to admin_categories_path, alert: "Category not found."
      end
    end

    def update
      attrs = category_params.to_h
      res = api.patch("/api/v1/admin/categories/#{params[:id]}", body: { category: attrs })

      if res[:ok]
        category = ApiModels::Category.new(res[:data]["category"])
        redirect_to admin_category_path(category), notice: "Category updated."
      else
        @category = ApiModels::Category.new(attrs.merge("id" => params[:id].to_i))
        Array(res[:data]["errors"] || res[:data]["error"]).each { |m| @category.errors.add(:base, m) }
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      api.delete("/api/v1/admin/categories/#{params[:id]}")
      redirect_to admin_categories_path, notice: "Category deleted."
    end

    private

    def category_params
      params.require(:category).permit(:name)
    end
  end
end
