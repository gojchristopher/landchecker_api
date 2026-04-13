require "digest"

module Api
  module V1
    class PropertiesController < BaseController
      INDEX_CACHE_TTL = 2.minutes

      def index
        authorize Property
        version = Property.where(status: "active").maximum(:updated_at)
        etag_source = [version&.to_i || 0, index_cache_params.to_json, current_user&.id || 0, page_number, per_page].join("/")
        etag = Digest::MD5.hexdigest(etag_source)
        stale_opts = { etag: etag, public: current_user.blank? }
        stale_opts[:last_modified] = version if version.present?
        return unless stale?(**stale_opts)
        cache_key = index_cache_key(version: version)
        payload = Rails.cache.fetch(cache_key, expires_in: INDEX_CACHE_TTL) do
          build_index_payload
        end
        response.set_header("Cache-Control", current_user.present? ? "private, max-age=60" : "public, max-age=60")
        render json: payload, status: :ok
      end

      def show
        property = Property.find(params[:id])
        authorize property
        watched_ids = watched_property_ids_for(property)
        is_watched = watched_ids.include?(property.id)
        show_etag = [property.id, property.updated_at.to_i, current_user&.id || 0, is_watched]
        return unless stale?(etag: show_etag, last_modified: property.updated_at, public: current_user.blank?)
        response.set_header("Cache-Control", current_user.present? ? "private, max-age=60" : "public, max-age=60")
        render json: {
          data: Api::V1::PropertySerializer.new(property, is_watched: is_watched).serializable_hash
        }, status: :ok
      end

      private

      def build_index_payload
        filtered = PropertiesSearchQuery.new(
          scope: Property.where(status: "active"),
          params: search_params
        ).call
        ordered = order_properties_index(filtered)
        paged = ordered.page(page_number).per(per_page)
        watched_ids = current_user.present? ? current_user.watched_properties.pluck(:id) : []
        Properties::IndexPayloadBuilder.call(scope: paged, watched_property_ids: watched_ids)
      end

      def order_properties_index(relation)
        return relation.order(created_at: :desc) if current_user.blank?
        join_sql = ActiveRecord::Base.sanitize_sql_array([
          <<~SQL.squish,
            LEFT OUTER JOIN watchlist_items AS watchlist_sort
              ON watchlist_sort.property_id = properties.id
              AND watchlist_sort.user_id = ?
          SQL
          current_user.id
        ])
        relation
          .joins(join_sql)
          .select("properties.*")
          .order(Arel.sql("CASE WHEN watchlist_sort.id IS NOT NULL THEN 0 ELSE 1 END ASC, properties.created_at DESC"))
      end

      def watched_property_ids_for(property)
        return [] unless current_user.present?
        current_user.watched_properties.where(id: property.id).pluck(:id)
      end

      def search_params
        params.permit(
          :min_price, :max_price, :min_price_cents, :max_price_cents,
          :bedrooms, :property_type, :q, :lat, :lng, :radius_km,
          :page, :per_page
        )
      end

      def index_cache_key(version:)
        digest = Digest::SHA256.hexdigest(JSON.generate(index_cache_params))
        user_part = current_user&.id || 0
        ["api/v1/properties/index/v3", user_part, page_number, per_page, digest, version&.to_i || 0].join(":")
      end

      def index_cache_params
        {
          "min_price" => params[:min_price].to_s,
          "max_price" => params[:max_price].to_s,
          "bedrooms" => params[:bedrooms].to_s,
          "property_type" => params[:property_type].to_s.strip,
          "q" => params[:q].to_s.strip,
          "lat" => params[:lat].to_s,
          "lng" => params[:lng].to_s,
          "radius_km" => params[:radius_km].to_s
        }
      end

      def page_number
        value = parse_integer(params[:page])
        value.present? && value.positive? ? value : 1
      end

      def per_page
        value = parse_integer(params[:per_page])
        default = 20
        return default if value.blank?
        [value, 50].min
      end

      def parse_integer(value)
        return nil if value.blank?
        s = value.to_s.strip
        return nil unless s.match?(/\A\d+\z/)
        s.to_i
      end
    end
  end
end
