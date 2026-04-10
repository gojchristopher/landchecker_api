module Properties
  class IndexPayloadBuilder
    def self.call(scope:, watched_property_ids:)
      new(scope: scope, watched_property_ids: watched_property_ids).call
    end

    def initialize(scope:, watched_property_ids:)
      @scope = scope
      @watched_property_ids = watched_property_ids
    end

    def call
      {
        data: @scope.map do |property|
          Api::V1::PropertySerializer.new(
            property,
            is_watched: @watched_property_ids.include?(property.id)
          ).serializable_hash
        end,
        meta: Api::V1::PaginationMeta.serializable_hash(@scope)
      }
    end
  end
end
