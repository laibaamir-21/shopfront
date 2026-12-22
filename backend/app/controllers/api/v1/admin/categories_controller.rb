module Api
  module V1
    module Admin
      class CategoriesController < BaseController
        before_action :set_category, only: [ :show, :update, :destroy ]

        def index
          categories = Category.order(:name).map do |c|
            { id: c.id, name: c.name, products_count: c.products.count }
          end
          render json: { categories: categories }
        end

        def show
          render json: {
            category: { id: @category.id, name: @category.name },
            products: @category.products.includes(:category).order(:id).map(&:as_api_json)
          }
        end

        def create
          category = Category.new(category_params)
          if category.save
            render json: {
              message: "Category created.",
              category: { id: category.id, name: category.name, products_count: 0 }
            }, status: :created
          else
            render json: { errors: category.errors.full_messages, field_errors: category.errors.to_hash(true) }, status: :unprocessable_entity
          end
        end

        def update
          if @category.update(category_params)
            render json: {
              message: "Category updated.",
              category: { id: @category.id, name: @category.name, products_count: @category.products.count }
            }
          else
            render json: { errors: @category.errors.full_messages, field_errors: @category.errors.to_hash(true) }, status: :unprocessable_entity
          end
        end

        def destroy
          @category.destroy!
          render json: { message: "Category deleted." }
        end

        private

        def set_category
          @category = Category.find(params[:id])
        end

        def category_params
          params.require(:category).permit(:name)
        end
      end
    end
  end
end
