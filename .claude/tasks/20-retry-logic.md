# Task 20 — Retry Logic & Resilience 🔴

## Agent
`backend-engineer`

## Why
Square API can rate-limit or temporarily fail. Webhooks can be delivered when DB is slow. Without retries you lose data.

## Prompt
Read `CLAUDE.md`. Execute Step 20.

### HTTP Retry Wrapper
1. Create `RetryService.execute(fn, options)` with:
   - Max attempts (default 5)
   - Exponential backoff (base 500ms, factor 2, max 30s)
   - Jitter (±25%)
   - Retry only on: network errors, 429, 500, 502, 503, 504
   - Do NOT retry on: 400, 401, 403, 404, 422
2. Wrap every `SquareService` method with this.

### BullMQ Retry Config
- Default job options:
  - `attempts: 5`
  - `backoff: { type: 'exponential', delay: 1000 }`
  - `removeOnComplete: 1000`
  - `removeOnFail: 5000`

### Dead Letter Handling
- When a job fails permanently, insert a row into a new `FailedJob` table:
  - id, queueName, jobName, payload (json), errorMessage, stackTrace, failedAt
- Add endpoint `GET /api/v1/admin/failed-jobs` (OWNER only) and `POST /api/v1/admin/failed-jobs/:id/retry`.

### Webhook Idempotency
- Add `WebhookEvent` table: id, squareEventId (unique), eventType, payload, processedAt.
- Before processing any webhook, check if `squareEventId` already exists → if yes, skip and return 200.

### Evidence Submission Retry
- The `submit-evidence-to-square` job uses the standard retry logic.
- After 5 failed attempts, mark dispute as `SUBMISSION_FAILED` and trigger a notification (Task 25).

## Done When
- Killing the network mid-sync auto-recovers.
- Sending the same webhook twice does NOT double-insert.
- Failed jobs visible in admin endpoint.
