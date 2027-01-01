#!/usr/bin/env bash
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ ! -f "$root/.runtime/ruby-home" ]; then echo 'Run bash install.sh first' >&2; return 1 2>/dev/null || exit 1; fi
ruby_home="$(cat "$root/.runtime/ruby-home")"
export PATH="$root/.runtime/gems/bin:$ruby_home/bin:$PATH"
export GEM_HOME="$root/.runtime/gems"
export GEM_PATH="$GEM_HOME:$(ruby -rrubygems -e 'puts Gem.default_path.join(":")')"
export BUNDLE_IGNORE_CONFIG=1
export BUNDLE_PATH="$root/.runtime/bundle-main"
echo 'Ruby and current project bundle activated.'
