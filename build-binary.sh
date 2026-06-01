#!/usr/bin/env bash
# Builds the telegram-bot-api binary once and writes it to ./bin/telegram-bot-api.
# Commit the produced binary so the runtime Dockerfile can just COPY it instead
# of rebuilding from source (~30 min) on every image build.
#
# The binary is built for linux/amd64 + Alpine (musl) because that is what the
# runtime image and Railway run on. On Apple Silicon this uses QEMU emulation.
set -euo pipefail

PLATFORM="${PLATFORM:-linux/amd64}"
ALPINE_VERSION="${ALPINE_VERSION:-3.21}"
NPROC="${NPROC:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2)}"

echo "Building telegram-bot-api for ${PLATFORM} (alpine ${ALPINE_VERSION}, -j${NPROC})..."
echo "This is a one-time ~30 min build."

docker buildx build \
  --platform "${PLATFORM}" \
  --target export \
  --build-arg ALPINE_VERSION="${ALPINE_VERSION}" \
  --build-arg nproc="${NPROC}" \
  --output type=local,dest=bin \
  -f Dockerfile.build \
  .

chmod +x bin/telegram-bot-api
echo "Done. Binary written to bin/telegram-bot-api"
ls -lh bin/telegram-bot-api
