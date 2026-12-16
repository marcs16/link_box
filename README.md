# Bookmarks Manager API

A Rails API for organizing technical bookmarks using folders and tags. The project is intentionally designed to work with synthetic or public non-personal data and does not require user accounts, OAuth tokens, payment data, or third-party personal information.

## Current capabilities

- Versioned REST API (`/api/v1`)
- Bookmark CRUD
- Folder and tag management
- Search across title, description, and URL
- Filters by folder, tag, favorite, and archived status
- Paginated collection responses
- Database constraints and indexes
- Consistent JSON error responses
- API rate limiting
- RSpec request/model coverage
- GitHub Actions CI with PostgreSQL, RSpec, RuboCop, and Brakeman
- MIT License

## Stack

- Ruby 3.4.13
- Rails 8.1.4.1 in API-only mode
- PostgreSQL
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

## Endpoints

```text
GET    /up
GET    /api/v1/bookmarks
POST   /api/v1/bookmarks
GET    /api/v1/bookmarks/:id
PATCH  /api/v1/bookmarks/:id
DELETE /api/v1/bookmarks/:id

GET    /api/v1/folders
POST   /api/v1/folders
PATCH  /api/v1/folders/:id
DELETE /api/v1/folders/:id

GET    /api/v1/tags
POST   /api/v1/tags
PATCH  /api/v1/tags/:id
DELETE /api/v1/tags/:id
```

### Bookmark filters

```text
?q=rails
?folder_id=1
?tag=ruby
?favorite=true
?archived=false
?page=2
?per_page=20
```

## Privacy and data scope

This repository is designed to operate without personal or regulated data. Examples, factories, tests, and future integrations should use synthetic data or public fictional/reference datasets only.

## Planned work

The following features are intentionally left as meaningful follow-up work:

- GraphQL integration with the public Rick and Morty API through a dedicated Faraday client
- REST-to-GraphQL adapter endpoint for fictional characters and episodes
- Import selected public fictional resources as bookmarks
- Redis caching for external GraphQL responses
- Sidekiq jobs for JSON/CSV export and bulk imports
- idempotent bulk bookmark operations
- conditional requests / ETag support
- OpenAPI documentation
- service-level observability and structured logs
- expanded request/service/job test coverage

The public Rick and Morty GraphQL endpoint requires no authentication and contains fictional character, location, and episode data.

## License

MIT. See [LICENSE](LICENSE).
