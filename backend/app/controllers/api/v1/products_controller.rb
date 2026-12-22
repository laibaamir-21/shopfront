module Api
  module V1
    class ProductsController < BaseController
      def index
        page = [ params.fetch(:page, 1).to_i, 1 ].max
        per_page = [ params.fetch(:per_page, 6).to_i, 1 ].max.clamp(1, 50)

        scope = Product.includes(:category)
                       .search(params[:query])
                       .in_category(params[:category_id])
                       .order(:id)

        total = scope.count
        products = scope.offset((page - 1) * per_page).limit(per_page)

        render json: {
          products: products.map(&:as_api_json),
          categories: Category.order(:name).map { |c| { id: c.id, name: c.name } },
          pagination: {
            page: page,
            per_page: per_page,
            total: total,
            total_pages: (total.to_f / per_page).ceil
          }
        }
      end

      def show
        product = Product.includes(:category).find(params[:id])
        related = if product.category
                    product.category.products.includes(:category).where.not(id: product.id).order(:id).limit(3)
                  else
                    Product.none
                  end

        render json: {
          product: product.as_api_json,
          related_products: related.map(&:as_api_json)
        }
      end
    end
  end
end
