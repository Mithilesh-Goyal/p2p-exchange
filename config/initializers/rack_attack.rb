class Rack::Attack
  throttle("logins/ip", limit: 10, period: 1.minute) do |req|
    req.ip if req.path == "/users/sign_in" && req.post?
  end

  throttle("logins/email", limit: 5, period: 1.minute) do |req|
    req.params.dig("user", "email").to_s.downcase.strip.presence if req.path == "/users/sign_in" && req.post?
  end

  throttle("signups/ip", limit: 5, period: 1.hour) do |req|
    req.ip if req.path == "/users" && req.post?
  end

  throttle("password_resets/ip", limit: 5, period: 1.hour) do |req|
    req.ip if req.path == "/users/password" && req.post?
  end

  throttle("otp/ip", limit: 10, period: 1.minute) do |req|
    req.ip if req.path == "/users/otp" && req.post?
  end

  throttle("messages/ip", limit: 30, period: 1.minute) do |req|
    req.ip if req.path.match?(%r{\A/offers/\d+/messages\z}) && req.post?
  end
end
