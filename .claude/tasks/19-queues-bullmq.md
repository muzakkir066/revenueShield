# Task 19 — Background Jobs with BullMQ 🔴

## Agent
`backend-engineer`

## Why
Sync, retries, and notifications must happen asynchronously so HTTP requests stay fast and failures can be retried.

## Prompt
Read `CLAUDE.md`. Execute Step 19.

### Setup
1. Install: `@nestjs/bullmq`, `bullmq`, `ioredis`.
2. Configure `BullModule.forRoot()` in `AppModule` using `REDIS_URL`.
3. Use Upstash Redis for production (free tier OK).

### Queues
Create the following queues in `src/queues/`:

1. **`square-sync`**
   - Jobs: `sync-customers`, `sync-payments`, `sync-orders`, `sync-locations`
   - Each job takes `{ restaurantId }`.
   - Concurrency: 2 per worker.

2. **`evidence`**
   - Jobs: `capture-evidence` (replaces the event listener from Task 05), `submit-evidence-to-square`
   - Retries: 5 attempts with exponential backoff.

3. **`webhooks`**
   - Job: `process-square-webhook` — webhook controller pushes payload here, returns 200 immediately.

4. **`notifications`**
   - Job: `send-email` (used in Task 25).

5. **`scheduled`** (use BullMQ repeatable jobs)
   - `daily-token-refresh` — runs daily at 03:00 UTC, calls token refresh service from Task 17.
   - `nightly-payment-sync` — runs nightly per restaurant.

### Refactor Existing Code
- Webhook controller (Task 06): instead of processing inline, push to `webhooks` queue.
- Payment sync endpoint (Task 04): enqueue `sync-payments` job, return `{ jobId }` immediately.
- Evidence capture (Task 05): replace event listener with `evidence.capture-evidence` job.

### Monitoring
- Add `bull-board` UI mounted at `/admin/queues` (protected by JWT + OWNER role).
- Add `GET /api/v1/jobs/:id` to check status of any job.

## Done When
- All sync operations run via queue.
- Webhook endpoint returns < 50ms.
- `/admin/queues` shows job stats.
- Jobs retry on failure.
