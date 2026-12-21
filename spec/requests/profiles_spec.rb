require "rails_helper"

RSpec.describe "Profiles" do
  let(:user) { create(:user) }

  before { sign_in user }

  it "shows the profile" do
    get profile_path
    expect(response).to have_http_status(:ok)
  end

  it "updates profile and phone" do
    patch profile_path, params: { phone: "+919876543210",
                                  profile: { full_name: "Ravi Kumar", city: "Pune", languages: [ "", "hi", "en" ], date_of_birth: "1990-01-01" } }
    expect(response).to redirect_to(profile_path)
    expect(user.reload.phone).to eq("+919876543210")
    expect(user.profile.full_name).to eq("Ravi Kumar")
    expect(user.profile.reload.languages).to eq(%w[hi en])
  end

  it "rejects under-18 birth dates" do
    patch profile_path, params: { phone: "", profile: { date_of_birth: 10.years.ago.to_date.to_s } }
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "rejects a non-Indian phone number and does not save the profile" do
    patch profile_path, params: { phone: "+14155550123", profile: { full_name: "Nope" } }
    expect(response).to have_http_status(:unprocessable_content)
    expect(user.profile.reload.full_name).not_to eq("Nope")
  end

  it "requires sign-in" do
    sign_out user
    get profile_path
    expect(response).to redirect_to(new_user_session_path)
  end
end
