#!/usr/bin/env bash
# Build script for Render. Exit on any error.
set -o errexit

bundle install
bundle exec rails assets:precompile
bundle exec rails assets:clean
bundle exec rails db:migrate

# Seed sample data only on the first deploy (when the database is empty).
if [ "$(bundle exec rails runner 'print User.count' 2>/dev/null)" = "0" ]; then
  bundle exec rails db:seed
fi
