# Task 14 — Reservations UI

## Agent
`frontend-engineer`

## Prompt
Read `CLAUDE.md`. Build /reservations. Must not import from payments/disputes/evidence/risk.

Requirements:
1. Tabs: Calendar View | List View
2. Calendar: Shadcn Calendar, show reservations per day on click
3. List: table with filters + date range, columns Customer/Party/Time/Table/Status/Actions
4. "Create Reservation" button → Dialog with validated form (react-hook-form + zod)
5. Row actions: Edit, Update status, Cancel
6. Status badges color-coded
7. React Query invalidation on mutations, toasts

## Done When
- Both views work, full CRUD, zero imports from other modules
