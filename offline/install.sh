#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$root"
sha256sum -c SHA256SUMS
case "$(uname -m)" in
 x86_64) arch=x86_64_linux ;;
 aarch64|arm64) arch=arm64_linux ;;
 *) echo 'Unsupported architecture; requires x86_64 or aarch64 Linux' >&2; exit 1 ;;
esac
[ "$(uname -s)" = Linux ] || { echo 'Linux required' >&2; exit 1; }
mkdir -p "$root/.runtime/$arch" "$root/.runtime/gems"
tar -xzf "$root/runtimes/ruby-3.4.13.$arch.tar.gz" -C "$root/.runtime/$arch"
ruby_bin="$(find "$root/.runtime/$arch" -path '*/bin/ruby' -print -quit)"
[ -n "$ruby_bin" ] && [ -x "$ruby_bin" ] || { echo 'Ruby binary not found' >&2; exit 1; }
ruby_home="$(dirname "$(dirname "$ruby_bin")")"
printf '%s\n' "$ruby_home" > "$root/.runtime/ruby-home"
export PATH="$ruby_home/bin:$PATH"
export GEM_HOME="$root/.runtime/gems"
export GEM_PATH="$GEM_HOME:$(ruby -rrubygems -e 'puts Gem.default_path.join(":")')"
ruby "$ruby_home/bin/gem" install --local "$root/tools/bundler-2.6.9.gem" --no-document --install-dir "$GEM_HOME"
export PATH="$GEM_HOME/bin:$PATH"
(cd "$root/app" && BUNDLE_IGNORE_CONFIG=1 BUNDLE_PATH="$root/.runtime/bundle-main" BUNDLE_FROZEN=true bundle _2.6.9_ install --local)
(cd "$root/planned" && BUNDLE_IGNORE_CONFIG=1 BUNDLE_PATH="$root/.runtime/bundle-planned" BUNDLE_FROZEN=true bundle _2.6.9_ install --local)
echo 'Installation complete. Run: source ./activate.sh; cd app'
