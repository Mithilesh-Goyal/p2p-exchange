class ProfilesController < ApplicationController
  before_action :set_profile

  def show
  end

  def edit
  end

  def update
    Profile.transaction do
      current_user.update!(phone: params[:phone].presence)
      @profile.update!(profile_params)
    end
    redirect_to profile_path, notice: t("flash.profile_updated")
  rescue ActiveRecord::RecordInvalid => e
    @profile.errors.merge!(e.record.errors) if e.record.is_a?(User)
    render :edit, status: :unprocessable_content
  end

  private

  def set_profile
    @profile = current_user.profile || current_user.create_profile!
  end

  def profile_params
    params.expect(profile: [ :full_name, :city, :date_of_birth, { languages: [] } ])
  end
end
