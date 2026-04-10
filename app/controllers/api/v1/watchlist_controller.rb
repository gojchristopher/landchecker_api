module Api
  module V1
    class WatchlistController < BaseController
      after_action :verify_policy_scoped, only: [:index]

      before_action :require_authenticated_user

      def index
        authorize WatchlistItem
        items = policy_scope(WatchlistItem).includes(:property).order("watchlist_items.created_at DESC").page(page_number).per(per_page)
        render json: {
          data: items.map { |item| Api::V1::PropertySerializer.new(item.property, is_watched: true).serializable_hash },
          meta: Api::V1::PaginationMeta.serializable_hash(items)
        }, status: :ok
      end

      def create
        property = Property.find(params.require(:property_id))
        watchlist_item = current_user.watchlist_items.build(property: property)
        authorize watchlist_item
        unless watchlist_item.save
          render_validation_error(watchlist_item)
          return
        end
        render json: { data: { id: watchlist_item.id, property_id: property.id } }, status: :created
      end

      def destroy
        property = Property.find(params.require(:property_id))
        watchlist_item = current_user.watchlist_items.find_by(property_id: property.id)
        if watchlist_item.blank?
          skip_authorization
          return head(:no_content)
        end
        authorize watchlist_item
        watchlist_item.destroy!
        head :no_content
      end

      private

      def page_number
        value = params[:page].to_i
        value.positive? ? value : 1
      end

      def per_page
        value = params[:per_page].to_i
        value = 20 if value <= 0
        [value, 50].min
      end
    end
  end
end
