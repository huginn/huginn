ARG HUGINN_IMAGE=ghcr.io/huginn/huginn-single-process:master
FROM node:24.24.0-bookworm-slim@sha256:57701ab7c5e907b8a28c043c4ae5dad66156fc2016bc05602f07d688cf2c0202 AS node-toolchain
FROM ${HUGINN_IMAGE}

USER 0

COPY --from=node-toolchain /usr/local/bin/node /usr/local/bin/
COPY --from=node-toolchain /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
COPY --chmod=755 docker/scripts/build-packages /scripts/
RUN /scripts/build-packages

# Require the eMudhra CA distrust update even when using an older HUGINN_IMAGE.
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      gnupg \
      unzip \
    && \
    dpkg --compare-versions "$(dpkg-query -W -f='${Version}' ca-certificates)" ge 20260816ubuntu0.24.04.1 && \
    curl -fsSL https://dl.google.com/linux/linux_signing_key.pub | gpg --dearmor -o /usr/share/keyrings/google-linux.gpg && \
    echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/google-linux.gpg] https://dl.google.com/linux/chrome/deb/ stable main' > /etc/apt/sources.list.d/google-chrome.list && \
    apt-get update && \
    apt-get install -y --no-install-recommends google-chrome-stable && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    chrome_version="$(google-chrome-stable --product-version)"; \
    chrome_build="${chrome_version%.*}"; \
    json="$(mktemp)"; \
    chromedriver_zip="$(mktemp)"; \
    curl -fsSL -o "$json" https://googlechromelabs.github.io/chrome-for-testing/latest-patch-versions-per-build-with-downloads.json; \
    chromedriver_url="$(jq -r --arg build "$chrome_build" '.builds[$build].downloads.chromedriver[] | select(.platform == "linux64") | .url' "$json")"; \
    test -n "$chromedriver_url"; \
    curl -fsSL -o "$chromedriver_zip" "$chromedriver_url"; \
    unzip -q "$chromedriver_zip" -d /opt; \
    ln -sf /opt/chromedriver-linux64/chromedriver /usr/local/bin/chromedriver; \
    google-chrome-stable --version; \
    chromedriver --version; \
    rm -f "$json" "$chromedriver_zip"

ENV CHROME_BIN=/usr/bin/google-chrome-stable
ENV RAILS_ENV=test

COPY --chown=1001:0 --chmod=755 docker/test/scripts/test_env /scripts/
USER 1001
ENTRYPOINT ["/scripts/test_env"]
CMD ["bundle", "exec", "rake"]
