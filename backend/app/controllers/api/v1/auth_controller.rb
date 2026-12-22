module Api
  module V1
    class AuthController < BaseController
      before_action :require_auth!, only: [ :me ]

      def login
        email = params[:email].to_s.strip.downcase
        user = User.find_by(email: email)

        if user&.authenticate(params[:password].to_s)
          render json: {
            token: generate_token(user),
            user: serialize_user(user)
          }
        else
          render json: { error: "Invalid email or password." }, status: :unauthorized
        end
      end

      def signup
        user = User.new(
          username: params[:username],
          email: params[:email],
          password: params[:password],
          password_confirmation: params[:password_confirmation],
          role: "customer"
        )

        if user.save
          render json: {
            token: generate_token(user),
            user: serialize_user(user)
          }, status: :created
        else
          render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def me
        render json: { user: serialize_user(current_user) }
      end
    end
  end
end
