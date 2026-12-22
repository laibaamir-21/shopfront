module Api
  module V1
    class HealthController < BaseController
      def show
        ActiveRecord::Base.connection.execute("SELECT 1")
        render json: {
          status: "ok",
          service: "shopfront-backend",
          database: "connected",
          products_count: Product.count,
          categories_count: Category.count,
          timestamp: Time.current.iso8601
        }
      rescue StandardError => e
        render json: {
          status: "error",
          service: "shopfront-backend",
          database: "disconnected",
          error: e.message
        }, status: :service_unavailable
      end
    end
  end
end
