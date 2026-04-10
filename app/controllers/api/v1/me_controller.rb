module Api
  module V1
    class MeController < BaseController
      before_action :require_authenticated_user

      def show
        authorize current_user
        render json: { data: Api::V1::UserPayloadSerializer.new(current_user).serializable_hash }, status: :ok
      end
    end
  end
end
