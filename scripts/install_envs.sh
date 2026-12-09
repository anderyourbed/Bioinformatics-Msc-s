#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
command -v conda >/dev/null || { echo "Install Conda first" >&2; exit 2; }
export CONDA_CHANNEL_PRIORITY=strict
for spec in "$root"/environments/*.yml; do
  conda env create --file "$spec"
done
