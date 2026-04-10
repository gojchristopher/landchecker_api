# Landchecker API (Rails)

JSON API for property search, watchlists, saved searches, and Action Cable updates for watched listings.

**Base URL (local):** `http://localhost:3000/api/v1`

All API endpoints expect and return **JSON**. Send `Content-Type: application/json` for bodies where noted.

---

## Quick start (Docker Compose)

Runs **Postgres**, **Redis**, and the **Rails** app (development) with `DATABASE_URL` and `REDIS_URL` pre-wired.

```bash
docker compose up --build web
```

### Local (without Docker)

```bash
bundle install
export DATABASE_URL="postgresql://USER:PASS@localhost:5432/landchecker_api_development"
# Optional caching:
export REDIS_URL="redis://localhost:6379/0"
bin/rails db:prepare db:seed
bin/rails server
```

### Environment variables

| Variable | Purpose |
|----------|---------|
| `DATABASE_URL` | PostgreSQL connection string (preferred) |
| `REDIS_URL` | If set, `Rails.cache` uses **Redis** (`redis_cache_store`). In production, if unset, cache falls back to **Solid Cache** (Postgres). |
| `POSTGRES_*` | Optional pieces for `config/database.yml` when not using `DATABASE_URL` |

### Demo account (from seeds)

- **Email**: `demo@landchecker.test`
- **Password**: `password123`

---

## Web integration: response bodies

Use these shapes for client typing, form errors, and real-time updates. Success responses wrap payloads in **`data`** (object or array). Paginated list endpoints add **`meta`** (Kaminari).

### TypeScript types (reference)

```typescript
/** Wrapped user — session, registration, GET /me */
export type UserPayload = {
  data: {
    user: {
      id: number;
      email: string;
    };
  };
};

/** Property as returned by the API (list, show, watchlist) */
export type PropertyJson = {
  id: number;
  title: string;
  address: string;
  price_cents: number;
  bedrooms: number;
  property_type: "house" | "apartment" | "townhouse" | "condo" | "land";
  status: "active" | "pending" | "sold";
  latitude: number | null;
  longitude: number | null;
  is_watched: boolean;
};

export type PaginationMeta = {
  current_page: number;
  next_page: number | null;
  prev_page: number | null;
  total_pages: number;
  total_count: number;
};

export type PropertiesIndexResponse = {
  data: PropertyJson[];
  meta: PaginationMeta;
};

export type PropertyShowResponse = {
  data: PropertyJson;
};

export type SavedSearchJson = {
  id: number;
  name: string;
  filters: Record<string, string>;
  created_at: string;
  updated_at: string;
};

export type SavedSearchesIndexResponse = {
  data: SavedSearchJson[];
};

export type SavedSearchShowResponse = {
  data: SavedSearchJson;
};

export type WatchlistCreateResponse = {
  data: {
    id: number;
    property_id: number;
  };
};

export type ApiErrorBody = {
  error: {
    code: string;
    message: string;
    details?: Record<string, string[]>;
  };
};
```

### `User` (`data.user`)

From `POST /api/v1/session`, `POST /api/v1/registrations`, `GET /api/v1/me`:

```json
{
  "data": {
    "user": {
      "id": 1,
      "email": "user@example.com"
    }
  }
}
```

### `Property` (single resource)

`GET /api/v1/properties/:id`:

```json
{
  "data": {
    "id": 1,
    "title": "2BR near the park",
    "address": "1 Example St, Sydney",
    "price_cents": 75000000,
    "bedrooms": 2,
    "property_type": "apartment",
    "status": "active",
    "latitude": -33.8688,
    "longitude": 151.2093,
    "is_watched": false
  }
}
```

| Field | Type | Notes |
|-------|------|-------|
| `id` | integer | Primary key |
| `price_cents` | integer | Amount in the smallest currency unit |
| `property_type` | string | `house`, `apartment`, `townhouse`, `condo`, `land` |
| `status` | string | `active`, `pending`, `sold` |
| `latitude`, `longitude` | number or null | Absent coordinates are JSON `null` |
| `is_watched` | boolean | For the **current** session user |

### `Property` list + pagination

`GET /api/v1/properties`, `GET /api/v1/watchlist`:

```json
{
  "data": [
    {
      "id": 1,
      "title": "…",
      "address": "…",
      "price_cents": 75000000,
      "bedrooms": 2,
      "property_type": "apartment",
      "status": "active",
      "latitude": null,
      "longitude": null,
      "is_watched": true
    }
  ],
  "meta": {
    "current_page": 1,
    "next_page": 2,
    "prev_page": null,
    "total_pages": 5,
    "total_count": 87
  }
}
```

`next_page` and `prev_page` are **`null`** when there is no adjacent page.

### `SavedSearch`

`GET /api/v1/saved_searches` returns an array under `data`. `GET`/`POST`/`PATCH` single resource:

```json
{
  "data": {
    "id": 10,
    "name": "Sydney apartments",
    "filters": {
      "min_price": "500000",
      "bedrooms": "2",
      "q": "waterfront"
    },
    "created_at": "2026-04-01T12:00:00Z",
    "updated_at": "2026-04-10T08:30:00Z"
  }
}
```

### Watchlist add (`POST /api/v1/watchlist`)

**201:**

```json
{
  "data": {
    "id": 42,
    "property_id": 7
  }
}
```

### Empty responses

- `DELETE /api/v1/session` — **204** with **no body**
- `DELETE /api/v1/saved_searches/:id` — **204** with **no body**
- `DELETE /api/v1/watchlist/:property_id` — **204** with **no body**

### Error JSON (non-2xx)

Same envelope for JSON errors (`details` only on validation-style errors):

**401** — wrong password:

```json
{
  "error": {
    "code": "invalid_credentials",
    "message": "Invalid email or password"
  }
}
```

**401** — missing session on protected route:

```json
{
  "error": {
    "code": "unauthenticated",
    "message": "Authentication required"
  }
}
```

**403** — Pundit denied:

```json
{
  "error": {
    "code": "forbidden",
    "message": "Access denied"
  }
}
```

**404** — unknown id (production uses a generic message):

```json
{
  "error": {
    "code": "not_found",
    "message": "Resource not found"
  }
}
```

**400** — missing required param:

```json
{
  "error": {
    "code": "bad_request",
    "message": "param is missing or the value is empty: property_id"
  }
}
```

**422** — validation (`details` values are **arrays of strings** for field messages):

```json
{
  "error": {
    "code": "validation_error",
    "message": "Validation failed",
    "details": {
      "email": ["has already been taken"],
      "password": ["is too short (minimum is 8 characters)"]
    }
  }
}
```

### Action Cable message (`WatchedPropertiesChannel`)

Stream name: `watched_properties_user_<user_id>`. Payload when a watched property’s `price_cents` or `status` changes:

```json
{
  "type": "property_updated",
  "property": {
    "id": 7,
    "title": "2BR near the park",
    "address": "1 Example St",
    "price_cents": 76000000,
    "bedrooms": 2,
    "property_type": "apartment",
    "status": "active",
    "latitude": -33.8688,
    "longitude": 151.2093,
    "updated_at": "2026-04-10T09:00:00.000Z"
  },
  "changes": {
    "price_cents": [75000000, 76000000],
    "status": null
  }
}
```

`changes.price_cents` / `changes.status` are Rails **before/after** pairs `[previous, current]` when that field changed; the other key is `null` if it did not change in this update.

---

## Authentication

The API uses a **Rails session cookie** (`session[:user_id]`). After sign-in or registration, the client must send the session cookie on subsequent requests (browser: automatic; `fetch`: `credentials: 'include'`).

Cross-origin SPAs need **CORS** configured (for example `rack-cors`) and cookie settings appropriate for your domain; alternatively you can introduce JWT if you outgrow cookie-based sessions.

| Method | Path | Auth |
|--------|------|------|
| `POST` | `/api/v1/session` | No |
| `DELETE` | `/api/v1/session` | No |
| `POST` | `/api/v1/registrations` | No |
| `GET` | `/api/v1/me` | Yes |

### `POST /api/v1/session`

**Body (JSON or form fields):** `email`, `password`

**200** — success:

```json
{
  "data": {
    "user": { "id": 1, "email": "user@example.com" }
  }
}
```

**401** — invalid credentials: `error.code` = `invalid_credentials`

### `DELETE /api/v1/session`

**204** — session cleared.

### `POST /api/v1/registrations`

**Body:** `email`, `password`, `password_confirmation` (strong params; can be top-level JSON keys).

**201** — user created and signed in; same `data.user` shape as session create.

**422** — validation errors (see [Error responses](#error-responses)).

### `GET /api/v1/me`

**200** — `{ "data": { "user": { "id", "email" } } }`

**401** — `error.code` = `unauthenticated`

---

## Properties

Public **index** and **show** are allowed for guests; responses differ slightly when signed in (watchlist flags, cache privacy).

### `GET /api/v1/properties`

**Query parameters**

| Parameter | Description |
|-----------|-------------|
| `min_price`, `max_price` | Price filters (see `PropertiesSearchQuery` for semantics) |
| `min_price_cents`, `max_price_cents` | Alternate cent-based bounds |
| `bedrooms` | Filter by bedrooms |
| `property_type` | Filter by type |
| `q` | Search title/address |
| `lat`, `lng`, `radius_km` | Haversine radius search (km) |
| `page` | Page number (default `1`) |
| `per_page` | Page size (default `20`, max `50`) |

**200** — paginated list:

```json
{
  "data": [
    {
      "id": 1,
      "title": "...",
      "address": "...",
      "price_cents": 100000,
      "bedrooms": 2,
      "property_type": "...",
      "status": "active",
      "latitude": -33.86,
      "longitude": 151.20,
      "is_watched": false
    }
  ],
  "meta": {
    "current_page": 1,
    "next_page": 2,
    "prev_page": null,
    "total_pages": 5,
    "total_count": 100
  }
}
```

**Caching:** `ETag` / `Last-Modified` and `Cache-Control` (anonymous index may be `public`; authenticated is `private`). Response bodies are also cached briefly server-side; see `Api::V1::PropertiesController::INDEX_CACHE_TTL`.

### `GET /api/v1/properties/:id`

**200** — `{ "data": { ...property fields..., "is_watched": true|false } }`

**404** — `error.code` = `not_found`

Conditional GET supported via `ETag` / `Last-Modified`.

---

## Saved searches (authenticated)

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/api/v1/saved_searches` | List current user’s saved searches |
| `GET` | `/api/v1/saved_searches/:id` | Show one |
| `POST` | `/api/v1/saved_searches` | Create |
| `PATCH` / `PUT` | `/api/v1/saved_searches/:id` | Update |
| `DELETE` | `/api/v1/saved_searches/:id` | Destroy |

**Create / update body example:**

```json
{
  "name": "Sydney apartments",
  "filters": {
    "min_price": "500000",
    "bedrooms": "2",
    "q": "waterfront"
  }
}
```

**Allowed `filters` keys:** `min_price`, `max_price`, `bedrooms`, `property_type`, `q`, `lat`, `lng`, `radius_km`, `page`, `per_page` (aligned with property index params). Unknown keys are stripped.

**200/201** — `{ "data": { "id", "name", "filters", "created_at", "updated_at" } }` (ISO8601 timestamps).

**401** if not signed in. **403** if policy denies. **422** on validation failure.

---

## Watchlist (authenticated)

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/api/v1/watchlist` | Paginated properties on the watchlist |
| `POST` | `/api/v1/watchlist` | Add property |
| `DELETE` | `/api/v1/watchlist/:property_id` | Remove property |

**`GET`** — same property object shape as in the properties index; includes `meta` pagination (`current_page`, `next_page`, `prev_page`, `total_pages`, `total_count`). Query: `page`, `per_page` (default `20`, max `50`).

**`POST`** — body: `{ "property_id": 123 }` (required). **201** — `{ "data": { "id", "property_id" } }`.

**`DELETE`** — **204** even if the item was already absent (idempotent).

---

## Health

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/up` | Rails health check (200 if app boots; useful for load balancers) |

---

## Error responses

Unless `head` responses (204), errors use a consistent envelope:

```json
{
  "error": {
    "code": "validation_error",
    "message": "Validation failed",
    "details": { "email": ["has already been taken"] }
  }
}
```

`details` is present for validation-style errors (may be omitted for simple errors).

| HTTP | Typical `code` |
|------|----------------|
| 400 | `bad_request` |
| 401 | `unauthenticated`, `invalid_credentials` |
| 403 | `forbidden` |
| 404 | `not_found` |
| 422 | `validation_error` |

In **production**, not-found messages are generic; in other environments the message may include the ActiveRecord message for debugging.

---

## Rate limiting (Rack::Attack)

- **All `/api/*`:** 300 requests per 5 minutes per IP.
- **`POST /api/v1/registrations`:** 10 requests per hour per IP.

---

## Real-time (Action Cable)

When a watched property’s `price_cents` or `status` changes, the server broadcasts on **`WatchedPropertiesChannel`** (stream scoped per user). Connect with `@rails/actioncable` or any compatible client to **`/cable`** using the same session cookie as the API.

Exact JSON shape of each push: [Action Cable message](#action-cable-message-watchedpropertieschannel) under **Web integration: response bodies**.

---

## Architecture (implementation notes)

- **Pundit** — `app/policies/*`; `authorize` / `policy_scope`; `403` via `Pundit::NotAuthorizedError`.
- **Errors** — `ApplicationController` `rescue_from` for `RecordNotFound`, `ParameterMissing`, `RecordInvalid`, Pundit.
- **Query object** — `PropertiesSearchQuery` for filter logic.
- **Serializers** — `app/serializers/api/v1/*` with `#serializable_hash`.
- **Service object** — `Properties::IndexPayloadBuilder` assembles cached list JSON.

**Stack:** Rails 8.x, PostgreSQL, Puma, optional Redis cache, Solid Cache / Queue / Cable in production, `rack-attack`, Pundit, Kaminari (via `page`/`per` on scopes).

---

## Tests

```bash
bin/rails db:test:prepare
bundle exec rspec
```
