module Api
  module V1
    class SavedSearchesController < BaseController
      after_action :verify_policy_scoped, only: [:index]

      before_action :require_authenticated_user
      before_action :set_saved_search, only: [:show, :update, :destroy]

      def index
        authorize SavedSearch
        searches = policy_scope(SavedSearch).order(updated_at: :desc)
        render json: {
          data: searches.map { |s| Api::V1::SavedSearchSerializer.new(s).serializable_hash }
        }, status: :ok
      end

      def show
        authorize @saved_search
        render json: { data: Api::V1::SavedSearchSerializer.new(@saved_search).serializable_hash }, status: :ok
      end

      def create
        saved = current_user.saved_searches.new(saved_search_params)
        authorize saved
        unless saved.save
          render_validation_error(saved)
          return
        end
        render json: { data: Api::V1::SavedSearchSerializer.new(saved).serializable_hash }, status: :created
      end

      def update
        authorize @saved_search
        unless @saved_search.update(saved_search_params)
          render_validation_error(@saved_search)
          return
        end
        render json: { data: Api::V1::SavedSearchSerializer.new(@saved_search).serializable_hash }, status: :ok
      end

      def destroy
        authorize @saved_search
        @saved_search.destroy!
        head :no_content
      end

      private

      def set_saved_search
        @saved_search = policy_scope(SavedSearch).find(params[:id])
      end

      def saved_search_params
        filter_keys = SavedSearch::ALLOWED_FILTER_KEYS.map(&:to_sym)
        params.permit(:name, filters: filter_keys)
      end
    end
  end
end
