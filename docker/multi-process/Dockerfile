# Smokescreen is an egress proxy that refuses connections to private and
# link-local addresses.  It is started inside the container when
# ENABLE_SMOKESCREEN=true; see doc/manual/outbound-requests.md.
# renovate: datasource=git-refs depName=https://github.com/stripe/smokescreen branch=master
ARG SMOKESCREEN_COMMIT=68e7b8218e226bc47d09ce705fdb8fed82145ceb

FROM node:24.24.0-bookworm-slim@sha256:57701ab7c5e907b8a28c043c4ae5dad66156fc2016bc05602f07d688cf2c0202 AS node-toolchain
FROM ghcr.io/jqlang/jq:1.8.2@sha256:b9c68867e5766576263a222e91db3de422d802069c7af70440e667a95344e486 AS jq

FROM golang:1.27.5-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS smokescreen
ARG SMOKESCREEN_COMMIT
RUN CGO_ENABLED=0 go install "github.com/stripe/smokescreen@${SMOKESCREEN_COMMIT}"

FROM rubylang/ruby:4.0.10-noble@sha256:e9d0864c76d33a5020b8fe8c0ffbf04295a83ade9bf290f0ea75b9211404e5a5 AS runtime

COPY docker/scripts/prepare /scripts/
# Require the eMudhra CA distrust update (Ubuntu USN-8944-1).
RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates && \
    dpkg --compare-versions "$(dpkg-query -W -f='${Version}' ca-certificates)" ge 20260816ubuntu0.24.04.1 && \
    /scripts/prepare

COPY --from=smokescreen /go/bin/smokescreen /usr/local/bin/smokescreen
COPY --from=jq /jq /usr/local/bin/jq

WORKDIR /app

ENV HOME=/app

ARG UID=1001
RUN useradd -u "$UID" -g 0 -d /app -s /sbin/nologin -c "default user" default
RUN chown -R "$UID:0" /app

ENV LC_ALL=en_US.UTF-8
ENV RAILS_ENV=production

COPY Gemfile.lock /app/
RUN gem install --no-document bundler --version "$(awk '/^BUNDLED WITH$/{getline; print $1}' Gemfile.lock)"

FROM runtime AS build
COPY --from=node-toolchain /usr/local/bin/node /usr/local/bin/
COPY --from=node-toolchain /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
COPY --chmod=755 docker/scripts/build-packages /scripts/
RUN /scripts/build-packages

USER $UID

COPY --chown="$UID:0" ["Gemfile", "Gemfile.lock", "/app/"]
COPY --chown="$UID:0" lib/gemfile_helper.rb /app/lib/
RUN mkdir /app/vendor
COPY --chown="$UID:0" vendor/gems/ /app/vendor/gems/

ARG ADDITIONAL_GEMS=
ENV ADDITIONAL_GEMS=$ADDITIONAL_GEMS

# Get rid of annoying "fatal: Not a git repository (or any of the parent directories): .git" messages
RUN git init && \
    bundle config set --local path vendor/bundle && \
    bundle config set --local without 'test development'

RUN if [ -z "$ADDITIONAL_GEMS" ]; then export BUNDLE_FROZEN=true; fi; \
    for adapter in mysql2 postgresql; do \
      APP_SECRET_TOKEN=secret DATABASE_ADAPTER="$adapter" ON_HEROKU=true bundle install || exit; \
    done

COPY --chown="$UID:0" ./ /app/

RUN npm exec --yes --package=npm@11.19.1 -- npm ci --omit=dev

RUN APP_SECRET_TOKEN=secret DATABASE_ADAPTER=mysql2 ON_HEROKU=true bundle exec bootsnap precompile --gemfile app/ lib/ config/
RUN APP_SECRET_TOKEN=secret DATABASE_ADAPTER=mysql2 ON_HEROKU=true bundle exec rake assets:clean assets:precompile && \
    rm -rf node_modules /app/.npm

FROM runtime
ARG ADDITIONAL_GEMS=
ENV ADDITIONAL_GEMS=$ADDITIONAL_GEMS
COPY docker/multi-process/scripts/standalone-packages docker/multi-process/scripts/mysql-2025-release.asc /scripts/
RUN /scripts/standalone-packages

COPY --from=build --chown="$UID:0" /app/ /app/
USER $UID

EXPOSE 3000

COPY docker/multi-process/scripts/supervisord.conf /etc/supervisor/
COPY ["docker/multi-process/scripts/bootstrap.conf", \
      "docker/multi-process/scripts/foreman.conf", \
      "docker/multi-process/scripts/mysqld.conf", \
      "docker/multi-process/scripts/smokescreen.conf", "/etc/supervisor/conf.d/"]
COPY ["docker/multi-process/scripts/bootstrap.sh", \
      "docker/multi-process/scripts/foreman.sh", \
      "docker/multi-process/scripts/init", \
      "docker/multi-process/scripts/upgrade-mysql", \
      "docker/multi-process/scripts/healthcheck", \
      "docker/scripts/setup_env", "docker/scripts/smokescreen", "/scripts/"]
HEALTHCHECK --timeout=5s --start-period=1m CMD ["/scripts/healthcheck", "/tmp/.env"]

CMD ["/scripts/init"]

VOLUME /var/lib/mysql
