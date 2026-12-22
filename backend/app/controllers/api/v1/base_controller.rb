require "base64"
require "fileutils"
require "securerandom"

module Api
  module V1
    class BaseController < ApplicationController
      TOKEN_PURPOSE = "shopfront_auth_v1".freeze
      TOKEN_TTL = 7.days

      private

      def token_verifier
        @token_verifier ||= ActiveSupport::MessageVerifier.new(
          ENV.fetch("SECRET_KEY_BASE") { Rails.application.secret_key_base },
          digest: "SHA256",
          serializer: JSON
        )
      end

      def generate_token(user)
        token_verifier.generate(
          { user_id: user.id, role: user.role },
          purpose: TOKEN_PURPOSE,
          expires_in: TOKEN_TTL
        )
      end

      def current_user
        return @current_user if defined?(@current_user)

        header = request.headers["Authorization"].to_s
        token = header.start_with?("Bearer ") ? header.delete_prefix("Bearer ").strip : nil
        return @current_user = nil if token.blank?

        payload = token_verifier.verified(token, purpose: TOKEN_PURPOSE)
        @current_user = payload && payload["user_id"] ? User.find_by(id: payload["user_id"]) : nil
      rescue StandardError
        @current_user = nil
      end

      def require_auth!
        return if current_user

        render json: { error: "Authentication required" }, status: :unauthorized
      end

      def require_admin!
        return if current_user&.admin?

        render json: { error: "Admin access required" }, status: :forbidden
      end

      def current_cart(create_if_missing: true)
        if current_user
          @current_cart ||= current_user.cart || (create_if_missing ? current_user.create_cart : nil)
        else
          cart_id = request.headers["X-Cart-Id"].presence || params[:cart_id].presence
          @current_cart ||= Cart.find_by(id: cart_id, user_id: nil) if cart_id.present?
          if @current_cart.nil? && create_if_missing
            @current_cart = Cart.create!
          end
          @current_cart
        end
      end

      def serialize_user(user)
        {
          id: user.id,
          username: user.username,
          email: user.email,
          role: user.role,
          created_at: user.created_at
        }
      end

      def serialize_order(order, include_items: true)
        data = {
          id: order.id,
          user_id: order.user_id,
          user_email: order.user&.email,
          status: order.status,
          total_price: order.total_price.to_f,
          created_at: order.created_at,
          updated_at: order.updated_at
        }
        if include_items
          data[:line_items] = order.line_items.includes(:product).map do |li|
            {
              id: li.id,
              product_id: li.product_id,
              product_name: li.product&.name,
              quantity: li.quantity,
              price: li.price.to_f,
              subtotal: (li.price * li.quantity).to_f
            }
          end
        end
        data
      end

      def serialize_cart(cart)
        return { id: nil, items: [], total_quantity: 0, total_price: 0.0 } if cart.nil?

        items = cart.cart_items.includes(:product).order(:id).map do |ci|
          {
            id: ci.id,
            product_id: ci.product_id,
            product_name: ci.product.name,
            product_price: ci.product.price.to_f,
            product_stock_quantity: ci.product.stock_quantity,
            product_image_url: ci.product.image_url,
            quantity: ci.quantity,
            subtotal: (ci.product.price * ci.quantity).to_f
          }
        end

        {
          id: cart.id,
          items: items,
          total_quantity: items.sum { |i| i[:quantity] },
          total_price: items.sum { |i| i[:subtotal] }.round(2)
        }
      end

      def save_uploaded_image(image_params)
        return nil if image_params.blank? || image_params[:data].blank?

        raw = Base64.decode64(image_params[:data].to_s)
        original_name = File.basename(image_params[:filename].to_s.presence || "upload.jpg")
        safe_ext = File.extname(original_name).downcase
        safe_ext = ".jpg" unless %w[.jpg .jpeg .png .webp .gif].include?(safe_ext)

        upload_dir = Rails.root.join("storage", "uploads")
        FileUtils.mkdir_p(upload_dir)

        filename = "#{SecureRandom.hex(12)}#{safe_ext}"
        File.binwrite(upload_dir.join(filename), raw)
        "/media/uploads/#{filename}"
      end
    end
  end
end
