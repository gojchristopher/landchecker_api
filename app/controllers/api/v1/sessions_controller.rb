module Api
  module V1
    class SessionsController < BaseController
      skip_after_action :verify_authorized, only: [:create, :destroy]

      def create
        email = params[:email].to_s.strip.downcase
        password = params[:password].to_s
        user = User.find_by(email: email)
        is_authenticated = user&.authenticate(password).present?
        unless is_authenticated
          render json: { error: { code: "invalid_credentials", message: "Invalid email or password" } }, status: :unauthorized
          return
        end
        reset_session
        session[:user_id] = user.id
        render json: { data: Api::V1::UserPayloadSerializer.new(user).serializable_hash }, status: :ok
      end

      def destroy
        reset_session
        head :no_content
      end
    end
  end
end
