# Landchecker API (Rails)

JSON API for property search, watchlists, saved searches, and ActionCable updates for watched listings.

## Architecture (`.cursor/rules` alignment)

- **Pundit** — `app/policies/*`; `authorize` / `policy_scope` on API actions; `403` via `Pundit::NotAuthorizedError`.
- **Errors** — `ApplicationController` `rescue_from` for `RecordNotFound`, `ParameterMissing`, `RecordInvalid`, Pundit.
- **Query object** — `PropertiesSearchQuery` for filter logic.
- **Serializers** — `app/serializers/api/v1/*` with `#serializable_hash`.
- **Service object** — `Properties::IndexPayloadBuilder` assembles cached list JSON.

## Quick start (Docker Compose)

Runs **Postgres**, **Redis**, and the **Rails** app (development) with `DATABASE_URL` and `REDIS_URL` pre-wired.

```bash
docker compose up --build web
```

API: `http://localhost:3000/api/v1/...`

### Environment variables

| Variable | Purpose |
|----------|---------|
| `DATABASE_URL` | PostgreSQL connection string (preferred) |
| `REDIS_URL` | If set, `Rails.cache` uses **Redis** (`redis_cache_store`). In production, if unset, cache falls back to **Solid Cache** (Postgres). |
| `POSTGRES_*` | Optional pieces for `config/database.yml` when not using `DATABASE_URL` |

## Local (without Docker)

```bash
bundle install
# Start Postgres (and optionally Redis), then:
export DATABASE_URL="postgresql://USER:PASS@localhost:5432/landchecker_api_development"
# Optional caching:
export REDIS_URL="redis://localhost:6379/0"
bin/rails db:prepare db:seed
bin/rails server
```

### Demo account (from seeds)

- **Email**: `demo@landchecker.test`
- **Password**: `password123`

## API

### Auth (session cookie)

- `POST /api/v1/session` — body: `email`, `password`
- `DELETE /api/v1/session`
- `GET /api/v1/me`

From a React app on another origin you typically add **CORS** (e.g. `rack-cors`) and send cookies with `credentials: 'include'`, or switch to JWT.

### Properties

- `GET /api/v1/properties`
  - Filters: `min_price`, `max_price`, `bedrooms`, `property_type`, `q` (title/address), `lat`, `lng`, `radius_km` (Haversine, km)
  - Pagination: `page`, `per_page`
  - **HTTP caching**: `ETag` / `Last-Modified` + `Cache-Control` (anonymous index is `public`; signed-in index is `private`)
  - **Redis/memory cache**: response body cached briefly (see `PropertiesController::INDEX_CACHE_TTL`); keys include filter digest and `max(updated_at)` so data stays coherent.
- `GET /api/v1/properties/:id` — conditional GET with ETag (includes user + watch state when signed in)

### Saved searches (authenticated)

- `GET /api/v1/saved_searches`
- `GET /api/v1/saved_searches/:id`
- `POST /api/v1/saved_searches` — JSON: `{ "name": "…", "filters": { … } }`
- `PATCH/PUT /api/v1/saved_searches/:id`
- `DELETE /api/v1/saved_searches/:id`

Allowed `filters` keys: `min_price`, `max_price`, `bedrooms`, `property_type`, `q`, `lat`, `lng`, `radius_km`, `page`, `per_page` (same as property index params).

### Watchlist (authenticated)

- `GET /api/v1/watchlist`
- `POST /api/v1/watchlist` — `property_id`
- `DELETE /api/v1/watchlist/:property_id`

## Real-time (ActionCable)

When a watched property’s `price_cents` or `status` changes, the server broadcasts on `WatchedPropertiesChannel` (stream per user). Connect from React with `@rails/actioncable` or any compatible client to `/cable` with the session cookie.

## Tests

```bash
bin/rails db:test:prepare
bundle exec rspec
```
