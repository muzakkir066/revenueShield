# RevenueShield — Development Workflow

42 tasks. Build order optimized. Deployment is last.

## How every task is executed (Superpowers methodology)

```
/brainstorm  → design the solution, ask questions, get approval
/plan        → write bite-sized TDD steps
/tdd         → RED → GREEN → REFACTOR, one step at a time
/review      → self-review the diff against "Done When" criteria
verify       → show evidence (test output, curl, screenshots)
commit       → feat(taskNN): description
```

**Never skip brainstorming. Never write code without tests first.**

---

## Phase 1 — MVP

| # | Task | Description |
|---|------|-------------|
| 1 | tasks/01-backend-setup.md | NestJS + 10 modules |
| 2 | tasks/02-database-schema.md | Prisma schema + migrations |
| 3 | tasks/03-square-integration.md | SquareService wrapper |
| 4 | tasks/04-payment-sync.md | Sync payments + events |
| 5 | tasks/05-evidence-storage.md | Auto-capture per payment |
| 6 | tasks/06-dispute-webhooks.md | Square webhook listener |
| 7 | tasks/07-evidence-submission.md | Submit evidence to Square |
| 8 | tasks/08-risk-detection.md | Risk scoring engine |
| 9 | tasks/09-reservations.md | Independent reservations |
| 10 | tasks/10-frontend-setup.md | Next.js 14 + Shadcn |
| 11 | tasks/11-dashboard-ui.md | Dashboard page |
| 12 | tasks/12-disputes-ui.md | Disputes page |
| 13 | tasks/13-risk-ui.md | Risk transactions page |
| 14 | tasks/14-reservations-ui.md | Reservations page |
| 15 | tasks/15-final-testing.md | Phase 1 QA |

---

## Phase 2 — Production Hardening

| # | Task | Cat | Description |
|---|------|-----|-------------|
| 16 | tasks/16-auth-multitenant.md | 🔴 | JWT auth + multi-tenant |
| 17 | tasks/17-square-oauth.md | 🔴 | Square OAuth per-restaurant |
| 18 | tasks/18-multi-location.md | 🟡 | Multi-location support |
| 19 | tasks/19-queues-bullmq.md | 🔴 | BullMQ background jobs |
| 20 | tasks/20-retry-logic.md | 🔴 | Retries + idempotency |
| 21 | tasks/21-logging.md | 🔴 | Pino structured logging |
| 22 | tasks/22-rate-limiting-versioning.md | 🔵 | Throttler + /api/v1/ |
| 23 | tasks/23-dispute-status-tracking.md | 🟡 | WON/LOST + history |
| 24 | tasks/24-revenue-analytics.md | 🟡 | Recovery analytics |
| 25 | tasks/25-notifications.md | 🟡 | Email alerts (Resend) |
| 26 | tasks/26-frontend-auth-rbac.md | 🟢 | Login + role-based UI |
| 27 | tasks/27-frontend-pagination-filters.md | 🟢 | Pagination + filters |
| 28 | tasks/28-frontend-analytics-ui.md | 🟢 | Analytics charts |
| 29 | tasks/29-final-hardening-qa.md | 🔵 | Hardening + load test |
| 30 | tasks/30-swagger-docs.md | 🔵 | Swagger / OpenAPI |
| 31 | tasks/31-super-admin-panel.md | 🔴 | Super admin panel |

---

## Phase 3 — Sellable SaaS

| # | Task | Cat | Description |
|---|------|-----|-------------|
| 32 | tasks/32-password-reset.md | 🔴 | Forgot password flow |
| 33 | tasks/33-email-verification.md | 🔴 | Verify email on signup |
| 34 | tasks/34-onboarding-wizard.md | 🔴 | Guided wizard |
| 35 | tasks/35-stripe-billing.md | 🔴 | Stripe subscriptions |
| 36 | tasks/36-legal-pages.md | 🟡 | ToS, Privacy, Cookies |
| 37 | tasks/37-gdpr-compliance.md | 🔴 | Export + deletion |
| 38 | tasks/38-monitoring-sentry.md | 🔴 | Sentry + uptime |
| 39 | tasks/39-cicd-pipeline.md | 🟡 | GitHub Actions |
| 40 | tasks/40-team-invitations.md | 🟡 | Invite team members |
| 41 | tasks/41-customer-support.md | 🟡 | Support + help center |
| **42** | **tasks/42-deployment.md** | **🚀** | **GO LIVE** |

---

## Legend
🔴 Critical · 🟡 Business · 🟢 UX · 🔵 DevOps · 🚀 Launch

## Rules
1. Read `CLAUDE.md` before every task
2. Follow Superpowers cycle: brainstorm → plan → TDD → review → verify
3. Don't skip tasks — order matters
4. Commit after each: `feat(taskNN): description`
5. Update `CHANGELOG.md` after every task

## Superpowers Plugin (optional boost)
Install the Superpowers plugin for automatic skill invocation:
```
/plugin marketplace add obra/superpowers-marketplace
/plugin install superpowers@superpowers-marketplace
```

## Schedule
- **Weeks 1–2:** Tasks 01–15 (MVP)
- **Weeks 3–4:** Tasks 16–22 (foundation hardening)
- **Weeks 5–6:** Tasks 23–31 (business + admin)
- **Weeks 7–8:** Tasks 32–41 (sellable SaaS)
- **Week 9:** Task 42 🚀 (deploy + first customer)
