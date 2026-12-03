# frozen_string_literal: true

source "https://rubygems.org"

gemspec

group :development do
  gem "irb", require: false
  gem "rake", "~> 13.0"
  gem "rubocop", "~> 1.80", require: false
  gem "rubocop-minitest", require: false
  gem "rubocop-rake", require: false
end

group :development, :test do
  gem "minitest", "~> 6.0"
  gem "simplecov", "~> 1.0", require: false
  gem "vcr", "~> 6.3"
  gem "webmock", ">= 3.25"
end
