# syntax=docker/dockerfile:1

# ===========================================================================
# Rails development image
#
#  * ruby:3.4-slim + the system libraries needed to build native gems
#    (libmysqlclient-dev is required by the mysql2 gem).
#  * Gems are installed in their own layer so plain app-code changes do not
#    trigger a full gem reinstall.
#  * EXECSHELL=bash makes Puma the foreground process that receives signals,
#    so `docker compose stop` shuts the server down gracefully.
# ===========================================================================
FROM ruby:3.4-slim

RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends \
        bash \
        build-essential \
        curl \
        git \
        default-libmysqlclient-dev \
        libmariadb-dev-compat \
        libssl-dev \
        pkg-config \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /rails

# Gems live in /usr/local/bundle (standard for the official ruby images).
ENV BUNDLE_APP_CONFIG=/usr/local/bundle \
    BUNDLE_PATH=/usr/local/bundle \
    EXECSHELL=bash \
    RAILS_ENV=development

# Install application gems in a cacheable layer (no-op until a Gemfile exists).
COPY Gemfile* ./
RUN if [ -f Gemfile ]; then bundle install; fi

# Copy the rest of the application (app/, config/, ... - see .dockerignore).
COPY . .

# Stale-PID cleanup + database prep + web server (see bin/docker-entrypoint).
ENTRYPOINT ["bin/docker-entrypoint"]
