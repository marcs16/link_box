# Link Box

Link Box is a Rails API for saving, organizing, tagging, searching, and moving useful links through a structured collection.

## Try the API

After completing [setup](#setup), create an example bookmark:

```bash
curl -i -X POST http://localhost:3000/api/v1/bookmarks \
  -H 'Content-Type: application/json' \
  -d '{"bookmark":{"title":"Rails Guides","url":"https://guides.rubyonrails.org"}}'
```

A successful request returns **201 Created**. The response contains a `data` object; for example, these fields appear alongside the ID, timestamps and other bookmark properties:

```json
{"data":{"title":"Rails Guides","url":"https://guides.rubyonrails.org","favorite":false,"archived":false}}
```

Search the collection:

```bash
curl 'http://localhost:3000/api/v1/bookmarks?q=Rails'
```

The response contains matching bookmarks in `data` and pagination information in `meta`. These examples use a local server and sample data.

### Design decision

Exports run through Active Job and expose a persisted status so clients can request an export and check its progress separately. The current async adapter is suited to local use; the [roadmap](#roadmap) tracks moving processing to Sidekiq and Redis. GraphQL is used to consume an external API, not to expose Link Box as a GraphQL server.

## Features

- Versioned REST API under `/api/v1`
- Bookmark, folder, and tag management
- Search across titles, descriptions, and URLs
- Filters by folder, tag, favorite, and archived status
- Paginated collection responses
- Transactional bulk bookmark updates
- Idempotency keys for retry-safe bulk operations
- Asynchronous JSON and CSV exports with status tracking
- Conditional GET support for bookmark details
- GraphQL integration with the public Rick and Morty API
- Cached external GraphQL searches
- Import fictional public resources as bookmarks
- Consistent API error responses
- Request rate limiting
- PostgreSQL constraints and indexes
- RSpec coverage
- RuboCop and Brakeman checks in CI
- MIT License

## Stack

- Ruby 3.4.13
- Rails 8.1.4.1 in API-only mode
- PostgreSQL
- Active Job
- RSpec
- FactoryBot
- Shoulda Matchers
- Pagy
- Rack::Attack
- RuboCop Rails
- Brakeman

## Setup

```bash
cp .env.example .env
bundle install
bin/rails db:prepare
bin/rails server
```

## Local demonstration data and offline discovery

Load 38 synthetic sample bookmarks across three folders and unfiled records, with multiple tags and combinations of favorite and archived states:

```bash
bin/rails db:seed
```

The seed is repeatable and leaves an existing bookmark with a matching URL unchanged.
It is disabled in production. Sample URLs are placeholders, not live resources.

To use local sample characters for the existing discovery and import workflows:

```bash
LINK_BOX_OFFLINE_GRAPHQL=1 bin/rails server
curl 'http://localhost:3000/api/v1/external/characters?name=Vale&page=1'
curl -X POST http://localhost:3000/api/v1/external/characters/1001/import
```

This mode is available only in development and test. It simulates the two queries used
by the application from `db/fixtures/characters.json`; it is not a GraphQL server
and does not validate arbitrary GraphQL queries or exercise HTTP. Imported bookmark URLs
retain the real integration's URL format and may not resolve for sample IDs.
For HTTP behavior, see the GraphQL client specs. Running Rails offline also requires
a compatible Ruby runtime and all gems to be prepared separately.

## API

### Bookmarks

```text
GET    /api/v1/bookmarks
POST   /api/v1/bookmarks
GET    /api/v1/bookmarks/:id
PATCH  /api/v1/bookmarks/:id
DELETE /api/v1/bookmarks/:id
PATCH  /api/v1/bookmarks/bulk_update
```

Collection filters:

```text
?q=rails
?folder_id=1
?tag=ruby
?favorite=true
?archived=false
?page=2
?per_page=20
```

Bulk updates require an `Idempotency-Key` header so the same request can be retried safely.

Example:

```json
{
  "bulk_update": {
    "ids": [1, 2, 3],
    "attributes": {
      "favorite": true
    }
  }
}
```

### Folders

```text
GET    /api/v1/folders
POST   /api/v1/folders
PATCH  /api/v1/folders/:id
DELETE /api/v1/folders/:id
```

### Tags

```text
GET    /api/v1/tags
POST   /api/v1/tags
PATCH  /api/v1/tags/:id
DELETE /api/v1/tags/:id
```

### Exports

```text
POST /api/v1/exports
GET  /api/v1/exports/:id
```

Exports are processed through Active Job and move through:

```text
pending -> processing -> completed
                         \
                          failed
```

Supported formats:

```text
json
csv
```

Existing bookmark filters can be supplied to an export request.

### External discovery

Link Box can search a public fictional dataset through the Rick and Morty GraphQL API.

```text
GET  /api/v1/external/characters?name=Rick&page=1
POST /api/v1/external/characters/:id/import
```

Imported characters receive the default tags `kind:character` and
`source:rick-and-morty`; a folder may be supplied separately. These tag names
are Link Box conventions inspired by existing metadata practices, not
standard vocabulary terms. Imports currently create a new bookmark each time;
deduplication and synchronization are future work. See
[resource contracts and import policies](docs/resource-contracts.md).

The integration is isolated behind:

```text
External::GraphqlClient
RickAndMorty::Client
RickAndMorty::CharacterImporter
```

External requests have explicit connection/read timeouts, normalize upstream errors, and cache repeated searches.

## Interactive API documentation

Start the application and open [Swagger UI](http://localhost:3000/api-docs).
The OpenAPI document is generated from request specs:

```bash
RAILS_ENV=test bundle exec rake rswag:specs:swaggerize
```

The Swagger UI sends requests to the local Rails server. External character endpoints also require access to the public Rick and Morty API.

## Structure

The application keeps HTTP, querying, integration, and workflow concerns separated.

```text
app/
  controllers/
    api/v1/
  errors/
  jobs/
  models/
  queries/
    bookmarks_query.rb
  serializers/
  services/
    bookmarks/
    external/
    rick_and_morty/
```

## Testing

Run the full suite:

```bash
bundle exec rspec
```

The suite covers model behavior, REST requests, bulk idempotency, exports, GraphQL integration, caching, and fictional resource imports.

## Quality checks

```bash
bundle exec rubocop
bundle exec brakeman --no-pager
```

GitHub Actions runs database preparation, RSpec, RuboCop, and Brakeman for pushes and pull requests.

## Data scope

Link Box does not require user accounts, OAuth credentials, payments, or third-party personal data. The external integration uses a public fictional dataset and does not require an API key.

## Roadmap

The current API covers the core bookmark workflows, bulk updates, exports, caching, and external GraphQL discovery. The next iterations focus on operational depth and larger data workflows:

- move background processing from the async adapter to Sidekiq backed by Redis
- use Redis for shared application and external API caching
- add JSON and CSV batch imports with validation reports
- make imports retry-safe and idempotent
- add retry/backoff behavior for transient GraphQL failures
- add a circuit breaker around the external API
- add structured request and job logging with correlation IDs
- expose operational metrics for imports, exports, cache hits, and external requests
- add scheduled cleanup for completed exports
- support bulk tagging and moving bookmarks between folders
- add advanced sorting and multi-tag filtering
- add audit history for bookmark changes

## License

MIT. See [LICENSE](LICENSE).
