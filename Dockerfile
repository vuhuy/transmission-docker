ARG BASE_IMAGE=ubuntu:26.04
FROM ${BASE_IMAGE}

RUN apt-get update \
 && apt-get install -y --no-install-recommends transmission-daemon tzdata ca-certificates \
 && rm -rf /var/lib/apt/lists/*

ENV HOME=/config

ENTRYPOINT ["/usr/bin/transmission-daemon", "--foreground", "--config-dir", "/config", "--log-level=error"]
