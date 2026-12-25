set dotenv-load
set default-list

shell := 'bin/dev bin/docker-entrypoint'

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

# Update the tables of every company and project
[group('dev')]
m:
    bin/rails db:prepare metable:migrate

# Drop, recreate and migrate the development database
[group('dev')]
reset:
    bin/rails db:drop db:create db:schema:load

# Create a demo company: en is a coffee roastery, ru is a housing company
[group('dev')]
demo lang='en':
    bin/rails 'metable:demo[{{ lang }}]'

# Compare Metable and Materialized modes on N generated records
[group('dev')]
bench n='5000':
    bin/rails 'metable:bench[{{ n }}]'

# Unit, integration and system tests
[group('test')]
t *args:
    bin/rails test {{ args }}
    bin/rails test:system

# Format every language in place
[group('lint')]
fmt:
    bin/rubocop --autocorrect --fail-level fatal
    rubyfmt -i .
    bunx biome check --write .
    shfmt -w {{ shell }}

# Check every language; a warning fails the run
[group('lint')]
[parallel]
lint: lint-ruby lint-smells lint-slim lint-web lint-config lint-text lint-boot

[private]
lint-ruby:
    rubyfmt -c .
    bin/rubocop --fail-level info --display-only-fail-level-offenses

[private]
lint-smells:
    bundle exec reek --no-progress app lib

[private]
lint-slim:
    bundle exec slim-lint app/views

[private]
lint-web:
    bunx biome ci --error-on-warnings .

[private]
lint-config:
    just --fmt --check
    yamllint --strict .
    shellcheck --enable all {{ shell }}
    shfmt -d {{ shell }}
    hadolint --failure-threshold style Dockerfile
    PGPASSWORD=lint docker compose config --quiet

[private]
lint-text:
    typos
    bunx markdownlint-cli2 README.md
    bundle exec i18n-tasks missing
    bundle exec i18n-tasks unused
    bundle exec i18n-tasks check-consistent-interpolations

[private]
lint-boot:
    RAILS_ENV=test bin/rails zeitwerk:check

# Find vulnerabilities and leaked secrets in code, dependencies and git history
[group('lint')]
[parallel]
sec: sec-code sec-gems sec-js sec-secrets

[private]
sec-code:
    bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error

[private]
sec-gems:
    bin/bundler-audit check --update

[private]
sec-js:
    bin/importmap audit
    bun audit

[private]
sec-secrets:
    gitleaks git --no-banner --redact
    gitleaks git --no-banner --redact --pre-commit

# Lint, audit and test
[group('lint')]
check: lint sec t

# Build the Tailwind bundle once
[group('assets')]
css:
    bin/rails tailwindcss:build

# Build and start in Docker on this machine
[group('deploy')]
up:
    docker compose up --build --detach --wait

# Install or update Metable on a bare server over SSH: just release 203.0.113.10 metable.example.com
[group('deploy')]
release server domain='':
    METABLE_SERVER='{{ server }}' METABLE_DOMAIN='{{ domain }}' bin/kamal setup

# Write a JSON backup of catalog and data to storage/backups, with a copy of every file
[group('data')]
backup:
    bin/rails metable:backup
