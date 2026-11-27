#!/usr/bin/env bash
# Run fcli with plain `podman run` (no compose needed).
# Usage: ./scripts/fcli-podman.sh ssc session list
set -euo pipefail
cd "$(dirname "$0")/.."

[ -f .env ] && { set -a; . ./.env; set +a; }
IMAGE="${FCLI_IMAGE:-docker.io/fortifydocker/fcli:latest}"
SRC="${SRC_DIR:-./target}"
mkdir -p out

# -it only when attached to a terminal
TTY=(); [ -t 0 ] && TTY=(-it)

exec podman run --rm "${TTY[@]}" \
  --env-file .env \
  -w /work \
  -v "$(realpath "$SRC")":/work:ro,Z \
  -v "$(realpath out)":/out:Z \
  -v fcli_session:/root/.fortify \
  "$IMAGE" "$@"
