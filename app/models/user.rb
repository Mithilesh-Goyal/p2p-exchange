class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :rememberable,
         :validatable, :confirmable, :lockable, :trackable

  audited except: %i[encrypted_password reset_password_token confirmation_token unlock_token
                     otp_secret otp_recovery_digests last_otp_at current_sign_in_at last_sign_in_at
                     current_sign_in_ip last_sign_in_ip sign_in_count]

  encrypts :otp_secret

  has_one :profile, dependent: :destroy
  has_many :exchange_requests, dependent: :destroy
  has_many :sent_offers, class_name: "Offer", foreign_key: :responder_id, inverse_of: :responder, dependent: :destroy

  enum :role, { member: 0, moderator: 1, admin: 2 }
  enum :status, { active: 0, suspended: 1, banned: 2 }

  validates :phone, format: { with: /\A\+91[6-9]\d{9}\z/, message: "must be an Indian mobile number like +919876543210" },
                    allow_blank: true

  after_create :build_default_profile

  # Suspended and banned users cannot sign in.
  def active_for_authentication?
    super && active?
  end

  def inactive_message
    active? ? super : :account_suspended
  end

  # Must have a complete profile and phone before posting or answering requests.
  def ready_to_transact?
    phone.present? && profile&.complete?
  end

  # --- Two-factor authentication (TOTP) ---------------------------------

  OTP_ISSUER = "P2P Exchange".freeze
  RECOVERY_CODE_COUNT = 10

  def self.new_otp_secret
    ROTP::Base32.random
  end

  def otp_provisioning_uri(secret)
    ROTP::TOTP.new(secret, issuer: OTP_ISSUER).provisioning_uri(email)
  end

  # True if the code is valid for `secret` and has not been used already.
  def verify_otp_code(code, secret: otp_secret)
    return false if secret.blank?

    matched_at = ROTP::TOTP.new(secret).verify(code.to_s.delete(" "), drift_behind: 15, drift_ahead: 15, after: last_otp_at)
    return false unless matched_at

    update_columns(last_otp_at: matched_at)
    true
  end

  # Turns 2FA on and returns the plaintext recovery codes (shown once, stored hashed).
  def enable_otp!(secret)
    codes = Array.new(RECOVERY_CODE_COUNT) { SecureRandom.alphanumeric(10).downcase }
    update!(otp_secret: secret, otp_enabled: true, otp_recovery_digests: codes.map { |c| digest_recovery_code(c) })
    codes
  end

  def regenerate_recovery_codes!
    codes = Array.new(RECOVERY_CODE_COUNT) { SecureRandom.alphanumeric(10).downcase }
    update!(otp_recovery_digests: codes.map { |c| digest_recovery_code(c) })
    codes
  end

  def disable_otp!
    update!(otp_enabled: false, otp_secret: nil, otp_recovery_digests: [], last_otp_at: nil)
  end

  # Single use: a matching code is removed.
  def consume_recovery_code(code)
    digest = digest_recovery_code(code.to_s.strip.downcase)
    return false unless otp_recovery_digests.any? { |d| ActiveSupport::SecurityUtils.secure_compare(d, digest) }

    update!(otp_recovery_digests: otp_recovery_digests - [ digest ])
    true
  end

  private

  def digest_recovery_code(code)
    OpenSSL::HMAC.hexdigest("SHA256", Rails.application.secret_key_base, code)
  end

  def build_default_profile
    create_profile! unless profile
  end
end
