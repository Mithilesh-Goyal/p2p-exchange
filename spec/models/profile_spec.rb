require "rails_helper"

RSpec.describe Profile do
  let(:profile) { create(:user).profile }

  it "blocks users under 18" do
    profile.date_of_birth = 17.years.ago.to_date
    expect(profile).not_to be_valid
  end

  it "allows adults" do
    profile.date_of_birth = 30.years.ago.to_date
    expect(profile).to be_valid
  end

  it "restricts languages to English and Hindi" do
    profile.preferred_language = "fr"
    expect(profile).not_to be_valid
  end
end
