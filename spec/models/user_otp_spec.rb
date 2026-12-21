require "rails_helper"

RSpec.describe User, "two-factor" do
  let(:user) { create(:user) }
  let(:secret) { User.new_otp_secret }

  it "enables 2FA and returns 10 recovery codes stored only as digests" do
    codes = user.enable_otp!(secret)
    expect(codes.size).to eq(10)
    expect(user.reload).to be_otp_enabled
    expect(user.otp_recovery_digests).not_to include(*codes)
  end

  it "accepts a valid code once and rejects its replay" do
    user.enable_otp!(secret)
    code = ROTP::TOTP.new(secret).now
    expect(user.verify_otp_code(code)).to be(true)
    expect(user.reload.verify_otp_code(code)).to be(false)
  end

  it "rejects a wrong code" do
    user.enable_otp!(secret)
    expect(user.verify_otp_code("000000")).to be(false)
  end

  it "accepts each recovery code only once" do
    code = user.enable_otp!(secret).first
    expect(user.consume_recovery_code(code)).to be(true)
    expect(user.reload.consume_recovery_code(code)).to be(false)
    expect(user.otp_recovery_digests.size).to eq(9)
  end

  it "wipes secrets when disabled" do
    user.enable_otp!(secret)
    user.disable_otp!
    expect(user.reload).to have_attributes(otp_enabled: false, otp_secret: nil, otp_recovery_digests: [])
  end

  it "never writes secrets into the audit trail" do
    user.enable_otp!(secret)
    expect(user.audits.map(&:audited_changes).to_s).not_to include(secret, "otp_recovery_digests", "otp_secret")
  end
end
