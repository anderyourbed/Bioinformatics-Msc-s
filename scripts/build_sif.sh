#!/usr/bin/env bash
set -euo pipefail
out="${1:-sif}"
prefix="${IMAGE_PREFIX:-biocareer/metagenomics}"
tag="${IMAGE_TAG:-dev}"
mkdir -p "$out"
for env in ont_prueba1 ont_prueba2 juez_checkm2 gtdbtk_env anotacion_env; do
  apptainer build "$out/$env.sif" "docker://$prefix-$env:$tag"
done
