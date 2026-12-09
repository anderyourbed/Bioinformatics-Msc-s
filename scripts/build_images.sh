#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
prefix="${IMAGE_PREFIX:-biocareer/metagenomics}"
tag="${IMAGE_TAG:-dev}"
for env in ont_prueba1 ont_prueba2 juez_checkm2 gtdbtk_env anotacion_env; do
  docker build --build-arg "ENV_NAME=$env" -f "$root/containers/Dockerfile" -t "$prefix-$env:$tag" "$root"
done
