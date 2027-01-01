#!/usr/bin/env bash
set -euo pipefail
root="$(git rev-parse --show-toplevel)"
out="${1:-$root/link-box-dual-arch.zip}"
case "$out" in /*) ;; *) out="$PWD/$out" ;; esac
[ ! -e "$out" ] || { echo 'Output already exists' >&2; exit 1; }
git -C "$root" diff --quiet && git -C "$root" diff --cached --quiet || { echo 'Commit tracked changes first' >&2; exit 1; }
stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/app" "$stage/planned" "$stage/runtimes" "$stage/tools"
git -C "$root" archive HEAD | tar -xf - -C "$stage/app"
cp "$stage/app/Gemfile" "$stage/planned/Gemfile"
cp "$stage/app/Gemfile.lock" "$stage/planned/Gemfile.lock"
printf "\ngem 'sidekiq', '= 8.1.8'\ngem 'redis', '= 5.4.1'\n" >> "$stage/planned/Gemfile"
(
 cd "$stage/app"
 BUNDLE_IGNORE_CONFIG=1 bundle _2.6.9_ cache --all --all-platforms
 git -C "$root" show HEAD:Gemfile.lock > "$stage/original.lock"
 cmp Gemfile.lock "$stage/original.lock" || { echo 'Bundler changed the project lockfile' >&2; exit 1; }
)
rm "$stage/original.lock"
(
 cd "$stage/planned"
 BUNDLE_IGNORE_CONFIG=1 bundle _2.6.9_ lock
 BUNDLE_IGNORE_CONFIG=1 bundle _2.6.9_ cache --all --all-platforms
)
base='https://github.com/jdx/ruby/releases/download/3.4.13-1'
for arch in arm64_linux x86_64_linux; do
 curl --fail --location --retry 3 "$base/ruby-3.4.13.$arch.tar.gz" -o "$stage/runtimes/ruby-3.4.13.$arch.tar.gz"
done
(
 cd "$stage"
 printf '%s  %s\n' '2ab80102f52c138a3816bb73d8492cb931cc3b4287a9552e3581913dcc872886' 'runtimes/ruby-3.4.13.arm64_linux.tar.gz' 'bbe91d035fa17a37cbd481e2fe8c5b9842133bdbdcbe38bde534e7368bf72cb3' 'runtimes/ruby-3.4.13.x86_64_linux.tar.gz' | sha256sum -c -
 cd tools
 gem fetch bundler --version 2.6.9
 cd ..
 cp app/offline/install.sh ./install.sh
 cp app/offline/activate.sh ./activate.sh
 cp app/offline/README.md ./OFFLINE_SETUP.md
 find runtimes tools app/vendor/cache planned/vendor/cache -type f -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS
 zip -qr "$out" .
)
size="$(stat -c %s "$out")"
if [ "$size" -gt 500000000 ]; then echo "Archive exceeds 500 MB: $size bytes" >&2; rm -f "$out"; exit 1; fi
(cd "$(dirname "$out")" && sha256sum "$(basename "$out")" > "$(basename "$out").sha256")
echo "Created $out ($size bytes)"
