class Rack::Attack
  throttle("api/ip", limit: 300, period: 5.minutes) do |request|
    next nil unless request.path.start_with?("/api/")
    request.ip
  end

  throttle("registrations/ip", limit: 10, period: 1.hour) do |request|
    next nil unless request.post? && request.path == "/api/v1/registrations"
    request.ip
  end
end

