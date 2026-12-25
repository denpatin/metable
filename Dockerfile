# syntax=docker/dockerfile:1

ARG RUBY_VERSION=4.0.10
FROM docker.io/library/ruby:${RUBY_VERSION}-slim AS base

WORKDIR /rails

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y fonts-dejavu-core libjemalloc2 libvips42t64 && \
    ln -s "/usr/lib/$(uname -m)-linux-gnu/libjemalloc.so.2" /usr/local/lib/libjemalloc.so && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

ENV RAILS_ENV=production \
    BUNDLE_DEPLOYMENT=1 \
    BUNDLE_PATH=/usr/local/bundle \
    BUNDLE_WITHOUT=development:test

FROM base AS build

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y build-essential git libyaml-dev pkg-config && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

COPY .ruby-version Gemfile Gemfile.lock ./
RUN bundle install && \
    rm -rf ~/.bundle "${BUNDLE_PATH}"/ruby/*/cache && \
    bundle exec bootsnap precompile -j 1 --gemfile

COPY . .
RUN mkdir -p log storage tmp/pids && \
    bundle exec bootsnap precompile -j 1 app/ lib/ && \
    RAILS_GROUPS=assets SECRET_KEY_BASE_DUMMY=1 bin/rails assets:precompile && \
    BUNDLE_WITHOUT=development:test:assets bundle clean --force && \
    rm -rf tmp/cache/assets

FROM base

ENV BUNDLE_WITHOUT=development:test:assets \
    LD_PRELOAD=/usr/local/lib/libjemalloc.so \
    HTTP_READ_TIMEOUT=600 \
    HTTP_WRITE_TIMEOUT=600

RUN groupadd --system --gid 1000 rails && \
    useradd rails --uid 1000 --gid 1000 --create-home --shell /bin/bash

COPY --from=build --link "${BUNDLE_PATH}" "${BUNDLE_PATH}"
COPY --from=build --link --chown=1000:1000 /rails /rails

USER 1000:1000
VOLUME /rails/storage
EXPOSE 80 443
ENTRYPOINT ["bin/docker-entrypoint"]
CMD ["bin/thrust", "bin/rails", "server"]
