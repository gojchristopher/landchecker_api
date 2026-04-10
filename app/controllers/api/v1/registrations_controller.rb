module Api
  module V1
    class RegistrationsController < BaseController
      def create
        new_user = User.new(registration_params)
        authorize new_user
        unless new_user.save
          render_validation_error(new_user)
          return
        end
        reset_session
        session[:user_id] = new_user.id
        render json: { data: Api::V1::UserPayloadSerializer.new(new_user).serializable_hash }, status: :created
      end

      private

      def registration_params
        params.permit(:email, :password, :password_confirmation)
      end
    end
  end
end
