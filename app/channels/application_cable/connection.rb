module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    def connect
      self.current_user = find_verified_user
    end

    private

    def find_verified_user
      userId = request.session[:user_id]
      user = userId.present? ? User.find_by(id: userId) : nil
      return user if user.present?
      reject_unauthorized_connection
    end
  end
end

