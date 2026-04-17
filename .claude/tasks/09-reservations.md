# Task 09 — Reservations System

## Agent
`backend-engineer`

## Prompt
Read `CLAUDE.md`. Build reservations module. FULLY INDEPENDENT — no imports from payments/disputes/evidence/square.

Requirements:
1. POST /reservations, GET /reservations (with filters), GET /reservations/:id, PATCH /reservations/:id, DELETE /reservations/:id (soft set CANCELLED)
2. DTOs with class-validator
3. reservationTime must be future, partySize 1-50
4. Prevent double-booking same tableNumber within ±1.5h
5. GET /reservations/calendar?from=&to= grouped by date

## Done When
- All endpoints work
- Zero imports from other payment/dispute modules
