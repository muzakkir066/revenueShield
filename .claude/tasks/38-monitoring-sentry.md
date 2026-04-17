# Task 39 — Monitoring & Error Tracking 🔴

## Agent
`devops-engineer` + `backend-engineer`

## Why
Logging is passive — you only see problems if you go looking. Monitoring is active — it tells you when something is broken, often before customers notice.

## Prompt
Read `CLAUDE.md`. Execute Step 39.

### Sentry Setup (Error Tracking)

1. Create Sentry account at sentry.io (free tier: 5k errors/month).
2. Create two projects: `restaurant-api` (Node.js) and `restaurant-web` (Next.js).
3. Copy DSN for each.

### Backend Integration
1. Install: `npm install @sentry/node @sentry/profiling-node`
2. In `main.ts`, BEFORE app creation:
   ```ts
   import * as Sentry from '@sentry/node';
   import { ProfilingIntegration } from '@sentry/profiling-node';

   Sentry.init({
     dsn: process.env.SENTRY_DSN,
     environment: process.env.NODE_ENV,
     integrations: [new ProfilingIntegration()],
     tracesSampleRate: process.env.NODE_ENV === 'production' ? 0.1 : 1.0,
     profilesSampleRate: 0.1,
     beforeSend(event) {
       // Scrub PII
       if (event.request?.cookies) delete event.request.cookies;
       if (event.request?.headers?.authorization) event.request.headers.authorization = '[REDACTED]';
       return event;
     },
   });
   ```
3. Create `SentryExceptionFilter` that captures exceptions:
   ```ts
   @Catch()
   export class SentryExceptionFilter extends BaseExceptionFilter {
     catch(exception: unknown, host: ArgumentsHost) {
       const status = exception instanceof HttpException ? exception.getStatus() : 500;
       if (status >= 500) {
         Sentry.captureException(exception);
       }
       super.catch(exception, host);
     }
   }
   ```
4. Tag every error with: userId, restaurantId, requestId (from Task 21 logging context).
5. Capture BullMQ job failures — wrap job processors so failures report to Sentry.

### Frontend Integration
1. Install: `npm install @sentry/nextjs`
2. Run: `npx @sentry/wizard@latest -i nextjs`
3. Configure source maps upload in build step.
4. Wrap error boundaries.
5. Set user context after login: `Sentry.setUser({ id, email, restaurantId })`. Clear on logout.

### Uptime Monitoring (Better Stack)

1. Sign up at betterstack.com (free tier: 10 monitors).
2. Create monitors:
   - `https://api.yourdomain.com/api/v1/health` — every 1 minute
   - `https://app.yourdomain.com` — every 1 minute
   - `https://api.yourdomain.com/api/v1/webhooks/square` — POST with empty body, expect 401 (proves endpoint reachable)
3. Alert channels: email + SMS for downtime > 2 minutes.
4. Public status page at `status.yourdomain.com`.

### Health Check Endpoint
Create `GET /api/v1/health` (public, no auth):
```ts
@Get('health')
async health() {
  const checks = await Promise.allSettled([
    this.prisma.$queryRaw`SELECT 1`,                  // DB
    this.redis.ping(),                                  // Redis
    this.queueService.getActiveCount('square-sync'),    // Queue
  ]);
  const dbOk = checks[0].status === 'fulfilled';
  const redisOk = checks[1].status === 'fulfilled';
  const queueOk = checks[2].status === 'fulfilled';
  const ok = dbOk && redisOk && queueOk;
  return {
    status: ok ? 'ok' : 'degraded',
    timestamp: new Date().toISOString(),
    checks: { db: dbOk, redis: redisOk, queue: queueOk },
  };
}
```

### Custom Alerts
Set up Sentry alerts for:
- New issue type → notify within 5 min
- Spike in errors (>10 of same type in 5 min) → page on-call
- Error rate > 1% over 10 min → email
- Specific events: `dispute.submission_failed`, `square.token_expired`, `webhook.signature_invalid`

### PostHog (Product Analytics) — optional but recommended
1. Sign up at posthog.com (generous free tier).
2. Install in frontend: `npm install posthog-js`
3. Track events: signup, login, square_connected, dispute_submitted, plan_upgraded, churned.
4. Build funnel: Signup → Email Verified → Square Connected → First Sync → First Dispute Handled.

### Tests
- [ ] Throw test error in dev → appears in Sentry within 10 sec
- [ ] Health endpoint returns ok in normal state
- [ ] Stop Redis → health endpoint shows redis: false
- [ ] Better Stack monitors green
- [ ] PII scrubbed from Sentry events

## Done When
- Sentry catches every backend + frontend error
- You get an email if production goes down
- Status page publicly accessible
- All errors tagged with user/restaurant context
- PII scrubbed
