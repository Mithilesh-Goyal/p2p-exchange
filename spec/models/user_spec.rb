require "rails_helper"

RSpec.describe User do
  it "creates a profile automatically" do
    expect(create(:user).profile).to be_persisted
  end

  it "rejects short passwords" do
    expect(build(:user, password: "short")).not_to be_valid
  end

  it "accepts only Indian mobile numbers" do
    expect(build(:user, phone: "+919876543210")).to be_valid
    expect(build(:user, phone: "+14155550123")).not_to be_valid
  end

  it "does not let suspended users sign in" do
    expect(create(:user, :suspended).active_for_authentication?).to be(false)
  end

  it "locks the account after 5 failed attempts" do
    user = create(:user)
    5.times { user.valid_for_authentication? { false } }
    expect(user.reload.access_locked?).to be(true)
  end

  it "stores the OTP secret encrypted and out of the audit trail" do
    user = create(:user, otp_secret: "JBSWY3DPEHPK3PXP")
    expect(User.connection.select_value("select otp_secret from users where id = #{user.id}")).not_to include("JBSWY3")
    user.update!(phone: "+919876543210")
    expect(user.audits.map(&:audited_changes).to_s).not_to include("otp_secret", "encrypted_password")
  end
end
