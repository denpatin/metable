set dotenv-load
set default-list

db := env('DB', 'sqlite')

# Install gems and prepare the database
[group('dev')]
setup:
    bin/setup --skip-server

# Puma plus the Tailwind watcher
[group('dev')]
dev:
    bin/dev

# Rails console
[group('dev')]
c:
    bin/rails console

# Migrate the development and test databases
[group('dev')]
m:
    bin/rails db:migrate
    RAILS_ENV=test bin/rails db:migrate
    ruby -i -ne 'print unless /^\s*#/' db/schema.rb

# Drop, recreate and migrate the development database
[group('dev')]
reset:
    bin/rails db:drop db:create db:schema:load

# Load a demo into an empty workspace: en is a coffee roastery, ru is a housing company
[group('dev')]
demo lang='en':
    bin/rails 'metable:demo[{{ lang }}]'

# Compare Metable and Materialized modes on N generated records
[group('dev')]
bench n='5000':
    bin/rails 'metable:bench[{{ n }}]'

# Unit, integration and system tests on the current DB
[group('test')]
t *args:
    bin/rails test {{ args }}
    bin/rails test:system

# Tests on SQLite, then on PostgreSQL
[group('test')]
tt:
    DB=sqlite just t
    DB=postgres just t

# Format Ruby and JavaScript in place
[group('lint')]
fmt:
    rubyfmt -i .
    bin/rubocop -a
    npx prettier --write . --log-level warn

# Lint everything without writing
[group('lint')]
lint:
    rubyfmt -c .
    bin/rubocop
    bundle exec slim-lint app/views
    npx prettier --check . --log-level warn

# Static analysis and dependency audits
[group('lint')]
sec:
    bin/brakeman -q --no-pager
    bin/bundler-audit check --update
    bin/importmap audit

# Lint, audit and test on both databases
[group('lint')]
check: lint sec tt

# Build the Tailwind bundle once
[group('assets')]
css:
    bin/rails tailwindcss:build

# Write a JSON backup of catalog and data to storage/backups, with a copy of every file
[group('data')]
backup:
    bin/rails runner 'puts Backup.write!(files: true)'
