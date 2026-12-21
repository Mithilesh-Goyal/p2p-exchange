# Email delivery is configured with environment variables (see README "Deploying to Render").
#
#   MAIL_DELIVERY=brevo  + BREVO_API_KEY          HTTPS API, works on any host (incl. Render free)
#   MAIL_DELIVERY=smtp   + SMTP_ADDRESS, SMTP_PORT, SMTP_USERNAME, SMTP_PASSWORD
#   MAILER_SENDER="P2P Exchange <you@example.com>"  must be an address your provider allows
#
# Tests use the :test delivery method; development uses the default Rails behaviour.
require Rails.root.join("lib/brevo_delivery")

ActiveSupport.on_load(:action_mailer) do
  next unless Rails.env.production?

  add_delivery_method :brevo, BrevoDelivery, api_key: ENV["BREVO_API_KEY"]
  self.raise_delivery_errors = true

  case ENV["MAIL_DELIVERY"]
  when "brevo"
    self.delivery_method = :brevo
  when "smtp"
    self.delivery_method = :smtp
    self.smtp_settings = {
      address: ENV.fetch("SMTP_ADDRESS", "localhost"),
      port: ENV.fetch("SMTP_PORT", "587").to_i,
      user_name: ENV["SMTP_USERNAME"].presence,
      password: ENV["SMTP_PASSWORD"].presence,
      authentication: ENV["SMTP_USERNAME"].present? ? :plain : nil,
      enable_starttls_auto: ENV["SMTP_USERNAME"].present?,
      open_timeout: 5,
      read_timeout: 15
    }.compact
  else
    # Production without configuration: fail loudly instead of silently "sending" nothing.
    self.delivery_method = :smtp
    self.smtp_settings = { address: "email-not-configured.invalid", port: 587, open_timeout: 2, read_timeout: 2 }
  end
end
