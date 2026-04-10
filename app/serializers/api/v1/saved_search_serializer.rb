module Api
  module V1
    class SavedSearchSerializer
      def initialize(saved_search)
        @saved_search = saved_search
      end

      def serializable_hash
        {
          id: @saved_search.id,
          name: @saved_search.name,
          filters: @saved_search.normalized_filters,
          created_at: @saved_search.created_at&.iso8601,
          updated_at: @saved_search.updated_at&.iso8601
        }
      end
    end
  end
end
