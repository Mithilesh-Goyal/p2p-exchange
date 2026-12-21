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

`render.yaml` is a Blueprint for a Docker web service. The database is an external free PostgreSQL
(Neon or Supabase), because Render allows only one free database per workspace.

1. Push to GitHub, then in Render choose **New → Blueprint** and select this repo.
2. Create the external database and copy its **direct (non-pooled)** connection string, ending in
   `?sslmode=require`. A pooled/PgBouncer URL can break `db:prepare`. Render asks for `DATABASE_URL` when
   the Blueprint is applied.
3. In the service's **Environment** tab set `BREVO_API_KEY` and `MAILER_SENDER`
   (accounts need email confirmation; Render's free plan blocks SMTP, so mail goes through Brevo's HTTPS API).
4. Migrations run on boot (`bin/docker-entrypoint` runs `db:prepare`).
5. Register in the app, confirm the email, then promote yourself to admin from a Rails console
   (`User.find_by!(email: "you@example.com").admin!`) or via your database client.

Cache, background jobs and Action Cable run in-process, which suits a single free web instance.
The encryption keys for two-factor secrets are generated once by Render; do not rotate them.
