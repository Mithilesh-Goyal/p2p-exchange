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

  it "accepts several known languages and ignores blanks and repeats" do
    profile.languages = [ "", "hi", "en", "hi", "mr" ]
    expect(profile).to be_valid
    expect(profile.languages).to eq(%w[hi en mr])
    expect(profile.language_names).to eq(%w[Hindi English Marathi])
  end

  it "rejects a language that is not on the list" do
    profile.languages = [ "en", "xx" ]
    expect(profile).not_to be_valid
  end
end
