# Pinned, offline-capable image for the GymFlow task.
# Flutter 3.27.3 / Dart 3.6.1, plus git and python3 for the verifier.
FROM ghcr.io/cirruslabs/flutter:3.27.3

ENV DEBIAN_FRONTEND=noninteractive \
    PUB_CACHE=/root/.pub-cache \
    FLUTTER_SUPPRESS_ANALYTICS=true

# git for `git apply` in solve.sh, python3 for tooling.
RUN apt-get update \
    && apt-get install -y --no-install-recommends git python3 ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy the initial workspace and resolve dependencies at build time so the
# verifier and the solver need no network.
COPY app/ /app/
RUN flutter pub get \
    && flutter precache --no-android --no-ios --no-web --no-macos --no-fuchsia || true \
    && flutter test --reporter compact || true

# Pre-create the verifier directories; tests/ and solution/ are mounted/copied
# by the harness at run time.
RUN mkdir -p /tests/cases /logs/verifier /solution
