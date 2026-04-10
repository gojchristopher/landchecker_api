module Api
  module V1
    class UserPayloadSerializer
      def initialize(user)
        @user = user
      end

      def serializable_hash
        { user: { id: @user.id, email: @user.email } }
      end
    end
  end
end
