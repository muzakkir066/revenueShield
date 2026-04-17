# Task 15 — Final Testing

## Agent
`qa-engineer`

## Prompt
Read `CLAUDE.md`. Perform full QA review. Produce QA_REPORT.md at project root.

Backend checks:
- Unit tests for SquareService, RiskDetectionService, EvidenceService, ReservationsService
- E2E tests for webhooks, evidence submission, reservations, risk endpoints
- Webhook signature constant-time compare + signature key never logged + idempotency
- DB indexes verified + EXPLAIN on slow queries
- No `any`, proper HttpException usage
- Secrets/config clean, .env gitignored
- Reservations module has zero imports from payments/disputes/evidence/square

Frontend checks:
- Responsive 375/768/1280, sidebar collapses on mobile
- Loading skeletons + error states + empty states everywhere
- Accessibility: keyboard nav, labels, WCAG AA contrast
- No `any` in components, zod matches backend DTOs
- Shared Axios instance with toast on 5xx

Performance:
- Dashboard stats < 300ms with 1000 payments
- Lighthouse ≥ 85 on dashboard
- No N+1 queries

Deliverables:
- QA_REPORT.md with pass/fail per check
- Seed script: 1 restaurant, 10 customers, 50 payments (mixed risk), 5 disputes, 20 reservations
- README with setup, env vars, tests, seed, local webhook testing

## Done When
- QA_REPORT exists, all tests green, seed runs cleanly, README complete
