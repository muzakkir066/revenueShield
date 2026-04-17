# Task 21 — Logging System 🔴

## Agent
`backend-engineer`

## Why
Without structured logs, you cannot debug production issues, audit webhooks, or prove what happened during a dispute.

## Prompt
Read `CLAUDE.md`. Execute Step 21.

### Setup Pino
1. Install: `nestjs-pino`, `pino`, `pino-http`, `pino-pretty` (dev only).
2. Replace default Nest logger with Pino in `main.ts`.
3. Pretty print in dev, JSON in production.

### Request Logging
- Auto-log every HTTP request with: method, path, status, duration, userId, restaurantId, requestId.
- Generate `requestId` (UUID) per request, attach to all logs in that context (use AsyncLocalStorage).
- Redact sensitive fields: `password`, `accessToken`, `refreshToken`, `authorization`, `signature`.

### Webhook Audit Log
- Every webhook received logged at INFO level with: eventType, squareEventId, restaurantId, signatureValid, processed.
- The `WebhookEvent` table from Task 20 is the persistent audit trail; logs are the live stream.

### Service-Level Logging
- Add structured logs (with context object, never string concatenation):
  - Square API calls: `{ method, endpoint, durationMs, status }`
  - Risk scoring: `{ paymentId, score, rulesFired }`
  - Evidence submission: `{ disputeId, evidenceCount, submitted, failed }`
  - Auth events: login success/fail, registration, OAuth connect/disconnect

### Error Logging
- Global `AllExceptionsFilter` logs every unhandled exception with full stack trace + request context.

### Production Aggregation (mention only — actual setup in Task 29)
- Pino JSON output is compatible with: Better Stack, Datadog, Axiom, Logtail. Pick one in Task 29.

## Done When
- Every request has a requestId in logs.
- No secret ever appears in logs (test by logging an env var that should be redacted).
- Webhook audit table populated.
