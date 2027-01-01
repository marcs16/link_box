# Resource contracts and import policies

This document separates existing behavior from design proposals. It is not a claim
of full conformance to any external standard.

## Existing behavior

- A bookmark has title, URL, optional description, zero or one folder, and multiple
  free-form tags. The API's existing OpenAPI document is version 3.0.1.
- Character import creates a bookmark with a provider URL and optional folder.
  It adds `kind:character` and `source:rick-and-morty` tags atomically.
  Tag names are Link Box conventions, not Schema.org or Dublin Core terms.
- Imports currently create a new bookmark on each request. There is no import
  deduplication, source identity registry, import report, or synchronization.
- Local offline fixtures simulate the existing operations; they are not actual
  provider responses, a GraphQL server, or HTTP-level tests.

## References for future contracts

- [DCMI Metadata Terms](https://www.dublincore.org/specifications/dublin-core/dcmi-terms/):
  title, description, identifier, source and subject are useful conceptual
  mappings. Subject keywords and folder placement are separate concerns.
- [DCMI Type Vocabulary](https://www.dublincore.org/specifications/dublin-core/dcmi-type-vocabulary/):
  a general vocabulary with types such as Text, Image, Dataset and Collection.
  Character is not a DCMI resource type; do not invent one in its namespace.
- [Schema.org character](https://schema.org/character) describes a fictional
  person related to a CreativeWork; it is a property, not a universal type for
  all fictional species. Mapping needs context and does not make local tags
  Schema.org data.
- [OpenAPI 3.0.1](https://spec.openapis.org/oas/v3.0.1.html) describes the
  present REST contract. [RFC 9457](https://www.rfc-editor.org/rfc/rfc9457)
  is a candidate for future error responses; the existing error envelope is
  different and any migration needs compatibility/versioning.
- [GraphQL response](https://graphql.org/learn/response/) can contain both
  data and errors. The existing client rejects responses with errors rather
  than accepting partial data; that is an explicit current limitation.
- [Idempotency-Key draft](https://datatracker.ietf.org/doc/draft-ietf-httpapi-idempotency-key-header/)
  is an Internet-Draft, not a final RFC. Link Box bulk update uses 409 for key
  reuse with different payload; this differs from the draft's 422 recommendation.

## Proposed ingestion model and rules

1. Normalize provider records to a documented internal shape: source identifier,
   external identifier when available, URL, title, description, optional type,
   subjects/tags and source metadata. Preserve original values and mapping
   version. This shape is planned, not persisted today.
2. Treat `(provider, external_id)` as one possible source identity only when
   the provider promises a stable ID. A URL match is a duplicate candidate,
   not necessarily proof that two resources are identical.
3. Compare exact URLs first. Apply only documented, tested normalizations.
   [RFC 3986](https://www.rfc-editor.org/rfc/rfc3986) describes URI comparison,
   but does not guarantee that differently spelled URLs identify the same
   resource. Never blindly collapse schemes, hosts, queries or fragments.
4. Default import policy proposal: record a duplicate candidate and skip its
   creation without modifying an existing bookmark; expose reason, source item
   and matched bookmark in an import report. An explicit user decision can
   allow a separate copy or a merge under a documented conflict policy.
   [Raindrop](https://help.raindrop.io/duplicates) offers duplicate detection
   and [Shiori](https://github.com/go-shiori/shiori) supports bookmark import;
   they do not define a single mandatory duplicate policy.
5. Synchronization proposal: preserve local edits by default; track per-source
   identity and last seen state; report changed, absent, ambiguous or conflicting
   items for review. Define deletion and field ownership before implementing
   any automatic update. Never conflate sync with an idempotent HTTP retry.
6. Persist import run/item outcomes, including created, duplicate, invalid and
   failed, together with source identifiers. Design atomicity, concurrency,
   replay window, failures and recovery before claiming exactly-once effects.
