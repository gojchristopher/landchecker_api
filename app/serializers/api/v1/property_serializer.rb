module Api
  module V1
    class PropertySerializer
      def initialize(property, is_watched:)
        @property = property
        @is_watched = is_watched
      end

      def serializable_hash
        {
          id: @property.id,
          title: @property.title,
          address: @property.address,
          price_cents: @property.price_cents,
          bedrooms: @property.bedrooms,
          property_type: @property.property_type,
          status: @property.status,
          latitude: @property.latitude&.to_f,
          longitude: @property.longitude&.to_f,
          is_watched: @is_watched
        }
      end
    end
  end
end
