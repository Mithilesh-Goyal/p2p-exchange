module Admin
  class UsersController < ApplicationController
    before_action { authorize User, :index? }

    def index
      @users = User.includes(:profile).order(created_at: :desc)
      @users = @users.where("email ILIKE ?", "%#{User.sanitize_sql_like(params[:q])}%") if params[:q].present?
      @users = @users.where(status: params[:status]) if User.statuses.key?(params[:status])
    end

    def update
      user = User.find(params[:id])
      authorize user
      status = params.expect(:status)
      return redirect_to(admin_users_path, alert: t("flash.unknown_status")) unless User.statuses.key?(status)

      user.update!(status: status)
      redirect_to admin_users_path(q: params[:q]), notice: t("flash.user_status_changed", email: user.email, status: t("enums.user.status.#{status}"))
    end
  end
end
