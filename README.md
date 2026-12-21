# README

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...

## Deploying to Render

`render.yaml` is a Blueprint: a Docker web service plus a free PostgreSQL database.

1. Push to GitHub, then in Render choose **New → Blueprint** and select this repo.
2. In the service's **Environment** tab set `BREVO_API_KEY` and `MAILER_SENDER`
   (accounts need email confirmation; Render's free plan blocks SMTP, so mail goes through Brevo's HTTPS API).
3. Migrations run on boot (`bin/docker-entrypoint` runs `db:prepare`).
4. Register in the app, confirm the email, then promote yourself to admin from a Rails console
   (`User.find_by!(email: "you@example.com").admin!`) or via your database client.

Cache, background jobs and Action Cable run in-process, which suits a single free web instance.
The encryption keys for two-factor secrets are generated once by Render; do not rotate them.
