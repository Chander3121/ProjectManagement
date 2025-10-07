# README

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

* Ruby version
  >= 3.2.0 (recommended: 3.3.x). Rails 8 requires Ruby 3.2+.

* Rails version
	8.0.3

* Clone url
	git clone https://github.com/Chander3121/ProjectManagement.git

* System dependencies
  - Ruby (3.2+)
  - Bundler
  - SQLite3
  - OpenSSL (for JWT)

* Configuration
  No extra env vars required for development. JWT uses `Rails.application.secret_key_base`.

* Database creation
  Run:
  - `bundle install`
  - `bin/rails db:create`

* Database initialization
	Run: `bin/rails db:migrate db:seed`

* How to run the test suite
  - Ensure Ruby is 3.2+
  - Install deps: `bundle install`
  - Prepare test DB: `bin/rails db:test:prepare`
  - Run all tests: `bundle exec rspec`
  - Run a single file: `bundle exec rspec spec/requests/projects_spec.rb`

* How to run the application
  - Start server: `bin/rails s`
  - Health check: `GET /up`
  - Login: `POST /login` with `email` and `password`
  - Use the returned JWT in header: `Authorization: Bearer <token>`

* API documentation
  See `docs/api.md` for all endpoints, params, and responses.

* Services (job queues, cache servers, search engines, etc.)
  Solid Cache/Queue/Cable are present but not required for local dev in this API-only usage.

* Deployment instructions
  - Ensure environment Ruby 3.2+
  - Configure database and secrets as needed
  - Run `bundle install`, `bin/rails db:migrate`, then start via Puma

* ...
