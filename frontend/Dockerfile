# Frontend UI Tier - Ruby on Rails 8.1 (NO Database / Talks to Backend API)
ARG RUBY_VERSION=3.3.5

# Stage 1: Compile Bootstrap + custom SCSS using Node
FROM node:20-alpine AS css-build
WORKDIR /css
COPY package.json ./
RUN npm install --no-audit --no-fund
COPY app/assets/stylesheets ./app/assets/stylesheets
RUN mkdir -p ./app/assets/builds && npm run build:css

# Stage 2: Base Ruby image (no sqlite3, no libpq, no database drivers)
FROM docker.io/library/ruby:$RUBY_VERSION-slim AS base

WORKDIR /rails

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y curl libjemalloc2 && \
    ln -s /usr/lib/$(uname -m)-linux-gnu/libjemalloc.so.2 /usr/local/lib/libjemalloc.so && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

ENV RAILS_ENV="production" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_WITHOUT="development" \
    LD_PRELOAD="/usr/local/lib/libjemalloc.so" \
    BACKEND_API_URL="http://backend:3001" \
    PORT="3000"

FROM base AS build

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y build-essential git libyaml-dev pkg-config && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

COPY Gemfile ./
RUN bundle install && \
    rm -rf ~/.bundle/ "${BUNDLE_PATH}"/ruby/*/cache "${BUNDLE_PATH}"/ruby/*/bundler/gems/*/.git

COPY . .
COPY --from=css-build /css/app/assets/builds/application.css ./app/assets/builds/application.css

RUN chmod +x bin/*

RUN bundle exec bootsnap precompile -j 1 --gemfile app/ lib/ && \
    SECRET_KEY_BASE_DUMMY=1 ./bin/rails assets:precompile

FROM base

RUN groupadd --system --gid 1000 rails && \
    useradd rails --uid 1000 --gid 1000 --create-home --shell /bin/bash && \
    mkdir -p /rails/log /rails/tmp/pids && \
    chown -R rails:rails /rails

COPY --chown=rails:rails --from=build "${BUNDLE_PATH}" "${BUNDLE_PATH}"
COPY --chown=rails:rails --from=build /rails /rails

RUN chmod +x /rails/bin/rails /rails/bin/rake

USER 1000:1000

EXPOSE 3000

HEALTHCHECK --interval=15s --timeout=5s --start-period=20s --retries=5 \
  CMD curl -fsS http://localhost:3000/up || exit 1

CMD ["./bin/rails", "server", "-b", "0.0.0.0", "-p", "3000"]
