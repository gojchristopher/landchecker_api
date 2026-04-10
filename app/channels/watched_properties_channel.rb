class WatchedPropertiesChannel < ApplicationCable::Channel
  def subscribed
    stream_from "watched_properties_user_#{current_user.id}"
  end
end

