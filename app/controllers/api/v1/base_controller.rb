module Api
  module V1
    class BaseController < ApplicationController
      # JSON clients (SPA, mobile, curl) do not send Rails HTML CSRF tokens. Session cookies still apply.
      skip_forgery_protection

      after_action :verify_authorized

      private

      def current_user
        return @current_user if defined?(@current_user)
        user_id = session[:user_id]
        @current_user = user_id.present? ? User.find_by(id: user_id) : nil
      end

      def require_authenticated_user
        return if current_user.present?
        skip_authorization
        render json: { error: { code: "unauthenticated", message: "Authentication required" } }, status: :unauthorized
      end

      def render_validation_error(record)
        render json: { error: { code: "validation_error", message: "Validation failed", details: record.errors.to_hash(true) } }, status: :unprocessable_entity
      end
    end
  end
end
