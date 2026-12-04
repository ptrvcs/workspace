FROM ubuntu:24.04

ARG BAZELISK_VERSION=v1.25.0

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
      build-essential clang git curl ca-certificates openssh-client \
      python3 python3-venv python3-pip nodejs npm zip unzip \
    && rm -rf /var/lib/apt/lists/* \
    && curl -fsSL -o /usr/local/bin/bazel \
      "https://github.com/bazelbuild/bazelisk/releases/download/${BAZELISK_VERSION}/bazelisk-linux-amd64" \
    && chmod +x /usr/local/bin/bazel

# Runs as root: under rootless Docker, container root maps to the unprivileged host user.
WORKDIR /workspace
