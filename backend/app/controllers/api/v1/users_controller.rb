module Api
  module V1
    class UsersController < BaseController
      before_action :require_auth!

      def show
        orders = current_user.orders.includes(line_items: :product).order(created_at: :desc)
        render json: {
          user: serialize_user(current_user),
          orders: orders.map { |o| serialize_order(o) }
        }
      end

      def update
        attrs = user_params.to_h
        if attrs["password"].blank?
          attrs.delete("password")
          attrs.delete("password_confirmation")
        end

        if current_user.update(attrs)
          render json: { message: "Account updated.", user: serialize_user(current_user) }
        else
          render json: { errors: current_user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        if current_user.destroy
          render json: { message: "Your account has been permanently deleted." }
        else
          render json: { error: "Could not delete account." }, status: :unprocessable_entity
        end
      end

      private

      def user_params
        params.require(:user).permit(:username, :email, :password, :password_confirmation)
      end
    end
  end
end
