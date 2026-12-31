#!/usr/bin/env bash
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
output="${1:-$root/link-box-offline.zip}"
case "$output" in
  /*) ;;
  *) output="$PWD/$output" ;;
esac

if ! git -C "$root" diff --quiet || ! git -C "$root" diff --cached --quiet; then
  echo 'Commit or stash tracked changes before packaging.' >&2
  exit 1
fi

if [ -e "$output" ] || [ -e "$output.sha256" ]; then
  echo 'Output or checksum already exists; choose a new path.' >&2
  exit 1
fi

command -v zip >/dev/null
command -v sha256sum >/dev/null
bundle _2.6.9_ --version
stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
git -C "$root" archive HEAD | tar -x -C "$stage"
(
  cd "$stage"
  BUNDLE_IGNORE_CONFIG=1 bundle _2.6.9_ cache --all --all-platforms
  git -C "$root" show HEAD:Gemfile.lock > original.lock
  if ! cmp -s Gemfile.lock original.lock; then
    diff -u original.lock Gemfile.lock || true
    echo 'Bundler changed Gemfile.lock. Resolve and commit it before packaging.' >&2
    exit 1
  fi
  rm original.lock
  zip -qr "$output" .
)
(cd "$(dirname "$output")" && sha256sum "$(basename "$output")" > "$(basename "$output").sha256")
echo "Created $output and $output.sha256"
echo 'The archive contains gem caches, not Ruby or OS libraries; validate on target Linux.'
