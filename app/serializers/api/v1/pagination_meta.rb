module Api
  module V1
    class PaginationMeta
      def self.serializable_hash(scope)
        {
          current_page: scope.current_page,
          next_page: scope.next_page,
          prev_page: scope.prev_page,
          total_pages: scope.total_pages,
          total_count: scope.total_count
        }
      end
    end
  end
end
