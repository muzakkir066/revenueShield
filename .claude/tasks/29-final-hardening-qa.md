# Task 30 — Final Production Hardening & QA 🔵

## Agent
`qa-engineer` + `devops-engineer`

## Prompt
Read `CLAUDE.md`. Execute Step 30. Produce `PRODUCTION_QA_REPORT.md` at the project root.

### Security Audit
1. **Authentication**
   - JWT secret is ≥ 64 random bytes.
   - Tokens expire in ≤ 7 days; refresh flow works.
   - Passwords hashed with bcrypt (cost ≥ 12).
   - No password ever logged or returned in API responses.
2. **Multi-tenancy isolation**
   - Write an automated test that creates two restaurants and verifies User A gets 403/404 on every endpoint when targeting Restaurant B's resources.
3. **Token encryption**
   - Square access/refresh tokens encrypted at rest (verify by querying DB directly — should be unreadable).
4. **Webhook security**
   - Signature verification uses constant-time comparison (`crypto.timingSafeEqual`).
   - Replaying a webhook does NOT duplicate data (idempotency table from Task 20).
5. **OWASP basics**
   - Helmet enabled.
   - CORS restricted.
   - Rate limiting active.
   - SQL injection impossible (Prisma parameterizes).
   - XSS: React escapes by default; verify no `dangerouslySetInnerHTML` with user input.
6. **Secrets**
   - No `.env` in git history (run `git log --all -- .env`).
   - All secrets in Railway/Vercel env vars only.

### Load Testing
1. Use `k6` or `autocannon`.
2. Targets:
   - `GET /api/v1/payments` (paginated): 100 req/s for 60s, p95 < 400ms
   - `GET /api/v1/analytics/recovery`: 50 req/s, p95 < 300ms (cached)
   - `POST /api/v1/webhooks/square`: 200 req/s, p95 < 100ms (queue offload)
3. Document results in QA report.

### Database Health
1. Run `EXPLAIN ANALYZE` on the 5 slowest queries; ensure all use indexes.
2. Verify Prisma connection pool sized appropriately for Railway/Supabase.
3. Confirm `pgbouncer` mode works with Prisma.

### Backup & Recovery Drill
1. Take a Supabase backup.
2. Restore to a fresh database.
3. Point the staging app at the restored DB and verify it boots cleanly.
4. Document the runbook in `RUNBOOK.md`.

### Frontend Production Audit
1. Lighthouse on dashboard: Performance ≥ 85, Accessibility ≥ 95, Best Practices ≥ 95.
2. No console errors in production build.
3. All images optimized (`next/image`).
4. Bundle size: dashboard route < 250KB JS gzipped.
5. Test on real mobile (iOS Safari + Android Chrome).

### End-to-End Smoke Test (manual)
Run the full happy path on production:
1. Register new restaurant.
2. Login.
3. Connect Square OAuth.
4. Trigger payment sync.
5. See payments appear with evidence captured.
6. Simulate a dispute via Square sandbox.
7. Receive webhook → see dispute in UI.
8. Click submit evidence → verify it reaches Square.
9. Mark dispute as WON in sandbox → see it update in dashboard analytics.
10. Receive "Dispute Won" email.

### Deliverables
1. `PRODUCTION_QA_REPORT.md` — pass/fail per check + load test results + screenshots.
2. `RUNBOOK.md` — how to: deploy, rollback, restore DB, rotate secrets, debug a failed webhook, retry a failed job, contact support.
3. `SECURITY.md` — threat model, secrets handling, incident response, responsible disclosure email.
4. All automated tests green in CI.
5. Status page (optional): use Better Stack or Statuspage.

## Done When
- Every check passes or has a documented mitigation.
- You can confidently invite paying customers.
- A new engineer can onboard using the runbook in under 1 hour.
