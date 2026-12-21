require "rails_helper"

RSpec.describe "Access control" do
  it "shows the home page to visitors" do
    get root_path
    expect(response).to have_http_status(:ok)
  end

  it "sends visitors away from the admin area" do
    get admin_root_path
    expect(response).to redirect_to(new_user_session_path)
  end

  it "blocks ordinary members from the admin area" do
    sign_in create(:user)
    get admin_root_path
    expect(response).to redirect_to(root_path)
  end

  it "lets admins in" do
    sign_in create(:user, :admin)
    get admin_root_path
    expect(response).to have_http_status(:ok)
  end
end
