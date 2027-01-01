# Link Box: portable offline package

The archive contains source, cached gems for the current lockfile, Ruby 3.4.13 for glibc Linux x86_64 and aarch64, and a separate resolved dependency profile with Sidekiq 8.1.8 and redis 5.4.1 for future development. Sidekiq is not configured in the application. No unknown future gems are included.

## Target requirements

Linux with compatible glibc and CPU architecture; bash, tar, gzip, sha256sum, basic system libraries, sufficient writable disk space, and a C compiler/make plus the relevant native development headers for source gems. PostgreSQL is required for the app; Redis is required to run Sidekiq. Availability, versions and permissions must be verified on the actual desktop. The runtime and native gems are not universally portable across every Linux distribution. External GraphQL is unavailable without network access; use the project's offline fixtures. No Docker or Git is required to install the archive.

## Install

From the extracted archive root:

```sh
bash install.sh
source ./activate.sh
cd app
ruby --version
bundle _2.6.9_ check
RAILS_ENV=test bundle exec rails db:prepare
RAILS_ENV=test bundle exec rspec
```

Set DB_HOST, DB_PORT, DB_USERNAME, DB_PASSWORD and DB_NAME_TEST to the actual PostgreSQL configuration first. For development seed instructions see app/README.md. The installer verifies checksums and uses `bundle install --local` for both bundles, so it does not download gems. The installation directory must remain in place; rerun installation if moved.

## Planned Sidekiq dependencies

`planned/Gemfile` and `planned/Gemfile.lock` are a separate dependency profile, with a separate cache. They do not modify the current application. To inspect it after activation:

```sh
BUNDLE_GEMFILE="$PWD/../planned/Gemfile" BUNDLE_PATH="$PWD/../.runtime/bundle-planned" bundle exec ruby -e 'require "sidekiq"; require "redis"; puts Sidekiq::VERSION; puts Redis::VERSION'
```

Integrating Sidekiq, configuring Redis, implementing jobs and testing their behavior are future development work. To use this planned profile in the application later, review its lockfile, copy its Gemfile and lockfile and its vendor/cache into the application, and then install locally.

The runtime archives originate from https://github.com/jdx/ruby/releases/tag/3.4.13-1 and are checked against pinned SHA-256 values during packaging. The ZIP includes a checksum manifest for runtime archives, Bundler and cached gems. Package creation needs network access; installation uses the cached gems locally.
