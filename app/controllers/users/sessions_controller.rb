module Users
  # Password step of sign-in. Users with 2FA enabled are not signed in here;
  # they continue to the OTP challenge instead.
  class SessionsController < Devise::SessionsController
    def create
      user = warden.authenticate!(auth_options.merge(store: false))
      unless user.otp_enabled?
        set_flash_message!(:notice, :signed_in)
        sign_in(resource_name, user, force: true) # authenticated above with store: false
        return respond_with(user, location: after_sign_in_path_for(user))
      end

      sign_out(user) # nothing is stored yet, but make sure no session survives
      session[:otp_pending] = { "user_id" => user.id, "at" => Time.current.to_i,
                                "remember" => params.dig(:user, :remember_me) == "1" }
      redirect_to new_otp_challenge_path
    end
  end
end
