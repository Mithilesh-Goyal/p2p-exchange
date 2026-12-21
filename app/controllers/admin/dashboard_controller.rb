module Admin
  class DashboardController < ApplicationController
    before_action { authorize :admin_dashboard, :show? }

    def show
      @user_count = User.count
      @suspended_count = User.where.not(status: :active).count
      @recent_audits = Audited::Audit.order(created_at: :desc).limit(20)
    end
  end
end
