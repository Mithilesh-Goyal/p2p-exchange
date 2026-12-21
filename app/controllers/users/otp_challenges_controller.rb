module Users
  class OtpChallengesController < ApplicationController
    PENDING_TTL = 5.minutes
    MAX_ATTEMPTS = 5

    skip_before_action :authenticate_user!
    before_action :load_pending_user

    def new
    end

    def create
      code = params[:code].to_s
      if @user.verify_otp_code(code) || @user.consume_recovery_code(code)
        finish_sign_in
      else
        register_failure
      end
    end

    private

    def load_pending_user
      pending = session[:otp_pending]
      @user = User.find_by(id: pending["user_id"]) if pending && Time.current.to_i - pending["at"] < PENDING_TTL
      return if @user

      session.delete(:otp_pending)
      redirect_to new_user_session_path, alert: "Please sign in again."
    end

    def finish_sign_in
      remember = session[:otp_pending]["remember"]
      session.delete(:otp_pending)
      unless @user.active_for_authentication?
        return redirect_to new_user_session_path, alert: I18n.t("devise.failure.#{@user.inactive_message}")
      end

      sign_in(:user, @user)
      remember_me(@user) if remember
      redirect_to after_sign_in_path_for(@user), notice: "Signed in."
    end

    def register_failure
      @user.valid_for_authentication? { false } # counts towards the Devise account lock
      pending = session[:otp_pending]
      pending["attempts"] = pending["attempts"].to_i + 1
      if pending["attempts"] >= MAX_ATTEMPTS || @user.access_locked?
        session.delete(:otp_pending)
        return redirect_to new_user_session_path, alert: "Too many wrong codes. Please sign in again."
      end

      flash.now[:alert] = "That code is not valid."
      render :new, status: :unprocessable_content
    end
  end
end
