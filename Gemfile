source "https://rubygems.org"

# Rails 8.1 defaults (rails new --css tailwind, see osu-rails-base/bin/generate)
gem "rails", "~> 8.1.4"
gem "propshaft"
gem "sqlite3", ">= 2.1"
gem "puma", ">= 5.0"
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "tailwindcss-rails"
gem "tzinfo-data", platforms: %i[ windows jruby ]
gem "image_processing", "~> 2.0"
gem "ruby-vips", require: false # lazy-loaded so app boots cleanly on Windows without libvips DLL

# Course gems - installed in the shared Docker image, each one is configured
# by the exercise that introduces it.
gem "simple_form"
gem "rails-i18n"
gem "ransack"
gem "kaminari"
gem "devise"
gem "cancancan"
gem "haml"
gem "jbuilder", require: false # required only by exercise 11

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "rubocop-rails-omakase", require: false
  gem "rspec-rails"
  gem "factory_bot_rails"
  gem "faker"
  gem "brakeman", require: false
  gem "bundler-audit", require: false
end

group :development do
  gem "web-console"
  gem "foreman", require: false
  gem "awesome_print"
  gem "bullet"
  gem "letter_opener_web"
  gem "rails_db"
  gem "annotaterb"
  gem "rails-erd"
  gem "ruby-graphviz", require: false
end

group :test do
  gem "shoulda-matchers"
end
