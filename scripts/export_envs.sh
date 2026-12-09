#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out="${1:-locks}"
mkdir -p "$out"
for spec in "$root"/environments/*.yml; do
  name="$(basename "$spec" .yml)"
  conda list --name "$name" --explicit > "$out/$name.explicit.txt"
done
