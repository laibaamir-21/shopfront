module Api
  module V1
    module Admin
      class ProductsController < BaseController
        before_action :set_product, only: [ :show, :update, :destroy ]

        def index
          products = Product.includes(:category, :line_items).order(:name)
          categories = Category.order(:name)
          render json: {
            products: products.map { |p| p.as_api_json(include_sales: true) },
            categories: categories.map { |c| { id: c.id, name: c.name } }
          }
        end

        def show
          render json: { product: @product.as_api_json(include_sales: true) }
        end

        def create
          product = Product.new(product_params)
          uploaded_url = save_uploaded_image(params[:image_upload])
          product.image_url = uploaded_url if uploaded_url.present?

          if product.save
            render json: { message: "Product created.", product: product.as_api_json(include_sales: true) }, status: :created
          else
            render json: { errors: product.errors.full_messages, field_errors: product.errors.to_hash(true) }, status: :unprocessable_entity
          end
        end

        def update
          attrs = product_params.to_h
          uploaded_url = save_uploaded_image(params[:image_upload])
          attrs["image_url"] = uploaded_url if uploaded_url.present?

          if @product.update(attrs)
            render json: { message: "Product updated.", product: @product.as_api_json(include_sales: true) }
          else
            render json: { errors: @product.errors.full_messages, field_errors: @product.errors.to_hash(true) }, status: :unprocessable_entity
          end
        end

        def destroy
          @product.destroy!
          render json: { message: "Product deleted." }
        end

        private

        def set_product
          @product = Product.includes(:category).find(params[:id])
        end

        def product_params
          params.require(:product).permit(:name, :description, :price, :stock_quantity, :sku, :category_id, :image_url)
        end
      end
    end
  end
end
