# Task 18 — Multi-Location Support 🟡

## Agent
`backend-engineer` + `database-engineer`

## Why
Restaurants often have multiple branches, each with its own Square location ID. Reservations, payments, and analytics must be filterable per location.

## Prompt
Read `CLAUDE.md`. Execute Step 18.

### Schema Changes
Add `Location` model:
- id, restaurantId (fk)
- squareLocationId (unique)
- name
- address
- timezone
- isActive (default true)
- createdAt, updatedAt

Add `locationId` (nullable fk) to:
- Payment
- Order
- Reservation

Run migration `multi-location`.

### Sync Locations
- Add `LocationSyncService.syncLocations(restaurantId)`:
  - Calls Square Locations API.
  - Upserts each location.
- Trigger automatically on OAuth callback (Task 17) — first sync happens immediately after connect.
- Endpoint `POST /api/v1/locations/sync`.

### Backfill
- Update `PaymentSyncService` to set `locationId` on each synced payment.
- Update reservations DTO to accept optional `locationId`.

### Endpoints
- `GET /api/v1/locations` → list for current restaurant.
- `PATCH /api/v1/locations/:id` → toggle active, edit name.

### Filters
- Add optional `?locationId=` to:
  - `GET /payments`
  - `GET /disputes`
  - `GET /risk-transactions`
  - `GET /reservations`
  - `GET /stats/dashboard`

## Done When
- Locations auto-sync on Square connect.
- All list endpoints filterable by location.
