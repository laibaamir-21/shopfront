module Admin
  class ProductsController < BaseController
    before_action :load_categories, only: [ :new, :create, :edit, :update ]

    def index
      res = api.get("/api/v1/admin/products")
      if res[:ok]
        @products = Array(res[:data]["products"]).map { |p| ApiModels::Product.new(p) }
        @categories = Array(res[:data]["categories"]).map { |c| ApiModels::Category.new(c) }
      else
        @products = []
        @categories = []
      end
    end

    def show
      res = api.get("/api/v1/admin/products/#{params[:id]}")
      if res[:ok]
        @product = ApiModels::Product.new(res[:data]["product"])
      else
        redirect_to admin_products_path, alert: "Product not found."
      end
    end

    def new
      @product = ApiModels::Product.new
    end

    def create
      attrs = product_params.to_h
      image_upload = encode_image_upload(attrs.delete("image"))
      res = api.post("/api/v1/admin/products", body: { product: attrs, image_upload: image_upload })

      if res[:ok]
        product = ApiModels::Product.new(res[:data]["product"])
        redirect_to admin_product_path(product), notice: "Product created."
      else
        @product = ApiModels::Product.new(attrs)
        apply_errors(@product, res[:data])
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      res = api.get("/api/v1/admin/products/#{params[:id]}")
      if res[:ok]
        @product = ApiModels::Product.new(res[:data]["product"])
      else
        redirect_to admin_products_path, alert: "Product not found."
      end
    end

    def update
      attrs = product_params.to_h
      image_upload = encode_image_upload(attrs.delete("image"))
      res = api.patch("/api/v1/admin/products/#{params[:id]}", body: { product: attrs, image_upload: image_upload })

      if res[:ok]
        product = ApiModels::Product.new(res[:data]["product"])
        redirect_to admin_product_path(product), notice: "Product updated."
      else
        @product = ApiModels::Product.new(attrs.merge("id" => params[:id].to_i))
        apply_errors(@product, res[:data])
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      api.delete("/api/v1/admin/products/#{params[:id]}")
      redirect_to admin_products_path, notice: "Product deleted."
    end

    private

    def load_categories
      res = api.get("/api/v1/admin/categories")
      @categories = res[:ok] ? Array(res[:data]["categories"]).map { |c| ApiModels::Category.new(c) } : []
    end

    def product_params
      params.require(:product).permit(:name, :description, :price, :stock_quantity, :sku, :category_id, :image)
    end

    def apply_errors(model, data)
      if data["field_errors"].is_a?(Hash)
        data["field_errors"].each do |field, msgs|
          Array(msgs).each { |m| model.errors.add(field.to_sym, m) }
        end
      else
        Array(data["errors"] || data["error"]).each { |m| model.errors.add(:base, m) }
      end
    end
  end
end
