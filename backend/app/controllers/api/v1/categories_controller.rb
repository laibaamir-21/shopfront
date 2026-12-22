module Api
  module V1
    class CategoriesController < BaseController
      def index
        categories = Category.order(:name).map do |c|
          { id: c.id, name: c.name, products_count: c.products.count }
        end
        render json: { categories: categories }
      end

      def show
        category = Category.find(params[:id])
        render json: {
          category: { id: category.id, name: category.name },
          products: category.products.includes(:category).order(:id).map(&:as_api_json)
        }
      end
    end
  end
end
