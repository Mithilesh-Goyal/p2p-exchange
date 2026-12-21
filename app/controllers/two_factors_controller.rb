class TwoFactorsController < ApplicationController
  def show
    return if current_user.otp_enabled?

    session[:pending_otp_secret] ||= User.new_otp_secret
    @secret = session[:pending_otp_secret]
    @qr_svg = RQRCode::QRCode.new(current_user.otp_provisioning_uri(@secret)).as_svg(module_size: 4, standalone: true, use_path: true)
  end

  def create
    secret = session[:pending_otp_secret]
    if secret && current_user.verify_otp_code(params[:code], secret: secret)
      session.delete(:pending_otp_secret)
      @recovery_codes = current_user.enable_otp!(secret)
      render :recovery_codes
    else
      redirect_to two_factor_path, alert: "That code did not match. Try the current code from your app."
    end
  end

  def destroy
    if current_user.valid_password?(params[:current_password]) && current_user.verify_otp_code(params[:code])
      current_user.disable_otp!
      redirect_to two_factor_path, notice: "Two-factor authentication is off."
    else
      redirect_to two_factor_path, alert: "Wrong password or code. Two-factor authentication was not changed."
    end
  end

  def recovery_codes
    if current_user.otp_enabled? && current_user.valid_password?(params[:current_password])
      @recovery_codes = current_user.regenerate_recovery_codes!
      render :recovery_codes
    else
      redirect_to two_factor_path, alert: "Wrong password. Recovery codes were not changed."
    end
  end
end
