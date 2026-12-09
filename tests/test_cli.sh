#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
printf '@read\nACGT\n+\nIIII\n' > 'reads test.fastq'
mkdir kraken bakta
export KRAKEN2_DB="$tmp/kraken" BAKTA_DB="$tmp/bakta"
expect_failure() {
  local expected="$1"; shift
  local output status=0
  output="$("$@" 2>&1)" || status=$?
  if [[ "$status" -eq 0 || "$output" != *"$expected"* ]]; then
    printf 'FAIL: expected %s, got %s (status %s)\n' "$expected" "$output" "$status" >&2
    exit 1
  fi
  printf 'PASS: %s\n' "$expected"
}
for script in pipeline benchmark; do
  file="$root/scripts/$script.sh"
  bash -n "$file"
  expect_failure 'Invalid argument count' bash "$file"
  args=('reads test.fastq')
  missing=('missing.fastq')
  if [[ "$script" == pipeline ]]; then args+=(results); missing+=(results); fi
  expect_failure 'Unreadable or empty input' bash "$file" "${missing[@]}" 2
  expect_failure 'Threads must be positive' bash "$file" "${args[@]}" 0
  expect_failure 'Threads must be positive' bash "$file" "${args[@]}" abc
  expect_failure 'Set KRAKEN2_DB' env -u KRAKEN2_DB bash "$file" "${args[@]}" 2
  expect_failure 'Database directory missing' env KRAKEN2_DB="$tmp/missing" bash "$file" "${args[@]}" 2
  out=BENCHMARKS
  if [[ "$script" == pipeline ]]; then out=results; fi
  mkdir "$out"
  printf 'keep' > "$out/sentinel"
  expect_failure 'Output path already exists' bash "$file" "${args[@]}" 2
  [[ "$(cat "$out/sentinel")" == keep ]]
  rm -r "$out"
done
echo 'All syntax and input-validation checks passed.'
