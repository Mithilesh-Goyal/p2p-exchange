require "rails_helper"

RSpec.describe "Two-factor authentication" do
  let(:password) { "correct-horse-battery" }
  let(:user) { create(:user, password: password) }
  let(:secret) { User.new_otp_secret }

  def password_step
    post user_session_path, params: { user: { email: user.email, password: password } }
  end

  context "when the user has no 2FA" do
    it "signs in with the password alone" do
      password_step
      expect(response).to redirect_to(root_path)
      get profile_path
      expect(response).to have_http_status(:ok)
    end
  end

  context "when 2FA is enabled" do
    before { user.enable_otp!(secret) }

    it "does not sign in after the password step" do
      password_step
      expect(response).to redirect_to(new_otp_challenge_path)
      get profile_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "signs in with a correct code" do
      password_step
      travel_to(30.seconds.from_now) { post otp_challenge_path, params: { code: ROTP::TOTP.new(secret).now } }
      expect(response).to redirect_to(root_path)
      get profile_path
      expect(response).to have_http_status(:ok)
    end

    it "rejects a wrong code and stays signed out" do
      password_step
      post otp_challenge_path, params: { code: "123456" }
      expect(response).to have_http_status(:unprocessable_content)
      get profile_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "signs in with a recovery code, once" do
      code = user.regenerate_recovery_codes!.first
      password_step
      post otp_challenge_path, params: { code: code }
      expect(response).to redirect_to(root_path)
      delete destroy_user_session_path
      password_step
      post otp_challenge_path, params: { code: code }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "ends the attempt after 5 wrong codes" do
      password_step
      5.times { post otp_challenge_path, params: { code: "000000" } }
      expect(response).to redirect_to(new_user_session_path)
      post otp_challenge_path, params: { code: ROTP::TOTP.new(secret).now }
      expect(response).to redirect_to(new_user_session_path)
    end

    it "expires the pending challenge after 5 minutes" do
      password_step
      travel_to(6.minutes.from_now) { post otp_challenge_path, params: { code: ROTP::TOTP.new(secret).now } }
      expect(response).to redirect_to(new_user_session_path)
    end

    it "does not accept an OTP page visit without the password step" do
      get new_otp_challenge_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "settings" do
    before { sign_in user }

    it "turns 2FA on after a correct code and shows recovery codes" do
      get two_factor_path
      pending_secret = session[:pending_otp_secret]
      post two_factor_path, params: { code: ROTP::TOTP.new(pending_secret).now }
      expect(response).to have_http_status(:ok)
      expect(user.reload).to be_otp_enabled
    end

    it "does not turn on 2FA with a wrong code" do
      get two_factor_path
      post two_factor_path, params: { code: "000000" }
      expect(user.reload).not_to be_otp_enabled
    end

    it "turns 2FA off only with password and code" do
      user.enable_otp!(secret)
      delete two_factor_path, params: { current_password: "wrong", code: ROTP::TOTP.new(secret).now }
      expect(user.reload).to be_otp_enabled
      delete two_factor_path, params: { current_password: password, code: ROTP::TOTP.new(secret).now }
      expect(user.reload).not_to be_otp_enabled
    end

    it "needs the password to regenerate recovery codes" do
      user.enable_otp!(secret)
      old = user.otp_recovery_digests
      post recovery_codes_two_factor_path, params: { current_password: "wrong" }
      expect(user.reload.otp_recovery_digests).to eq(old)
      post recovery_codes_two_factor_path, params: { current_password: password }
      expect(user.reload.otp_recovery_digests).not_to eq(old)
    end
  end
end
