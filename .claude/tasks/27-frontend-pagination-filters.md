# Task 27 — Pagination, Search & Filters 🟢

## Agent
`backend-engineer` + `frontend-engineer`

## Prompt
Read `CLAUDE.md`. Execute Step 27.

### Backend: Standardized Pagination
1. Create `PaginationDto`:
   - `page` (default 1)
   - `pageSize` (default 25, max 100)
   - `sortBy` (string)
   - `sortOrder` ('asc' | 'desc', default 'desc')
   - `search` (optional string)
2. Create generic response shape:
   ```ts
   {
     data: T[],
     meta: { page, pageSize, total, totalPages, hasNext, hasPrev }
   }
   ```
3. Apply to all list endpoints:
   - `GET /api/v1/payments` — search by customer name, filter by status, riskScore range, date range, locationId
   - `GET /api/v1/disputes` — filter by status (multi-select), date range, reason
   - `GET /api/v1/risk-transactions` — filter by minScore, date range
   - `GET /api/v1/reservations` — filter by status, date range, locationId, search by customer name
   - `GET /api/v1/customers` — search by name/email/phone

### Frontend: Reusable Components
1. Create `components/data-table.tsx` — generic Shadcn table with:
   - Column definitions
   - Built-in pagination controls (Previous / Page X of Y / Next + page size selector)
   - Sortable column headers
   - Empty state slot
   - Loading skeleton rows
2. Create `components/filter-bar.tsx`:
   - Search input (debounced 300ms)
   - Date range picker
   - Status multi-select
   - Location dropdown
   - "Clear filters" button
3. URL state sync — filters and page persist in URL query params using `nuqs` library so refresh keeps state.

### Apply To Pages
Refactor these pages to use the new components:
- `/payments`
- `/disputes`
- `/risk-transactions`
- `/reservations`
- `/customers` (new page if not built yet)

### React Query
- Query key includes all filters: `['payments', { page, search, status, dateRange }]`
- `keepPreviousData: true` for smooth pagination.
- Prefetch next page on hover of "Next" button.

## Done When
- Every list view paginates, filters, searches, and sorts.
- URL reflects current filters.
- Page reload keeps state.
