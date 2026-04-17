# Task 29 — Deployment 🔵

## Agent
`devops-engineer`

## Prompt
Read `CLAUDE.md`. Execute Step 29.

### Architecture
- **Backend**: Railway (NestJS app + worker process for BullMQ)
- **Frontend**: Vercel
- **Database**: Supabase Postgres (or Railway Postgres)
- **Redis**: Upstash (free tier)
- **Email**: Resend (set up in Task 25)
- **Logs**: Better Stack or Axiom (optional)
- **Domain**: your custom domain via Cloudflare DNS

### Step A — Database
1. Create Supabase project.
2. Copy connection string (with `?pgbouncer=true&connection_limit=1` for serverless safety, plus a direct URL for migrations).
3. Set `DATABASE_URL` and `DIRECT_URL` in Prisma schema.
4. Run `npx prisma migrate deploy` against production.
5. Run seed script if needed.

### Step B — Redis
1. Create Upstash Redis database.
2. Copy `REDIS_URL`.

### Step C — Backend (Railway)
1. Create Railway project, link GitHub repo, root = `backend/`.
2. Two services from same repo:
   - **api** — start command: `npm run start:prod`
   - **worker** — start command: `node dist/worker.js` (create a separate entry point that boots only BullMQ workers, not HTTP)
3. Environment variables (set in Railway dashboard):
   ```
   NODE_ENV=production
   PORT=4000
   DATABASE_URL=
   DIRECT_URL=
   REDIS_URL=
   JWT_SECRET=                    # generate: openssl rand -base64 64
   ENCRYPTION_KEY=                # 32-byte hex
   SQUARE_APP_ID=
   SQUARE_APP_SECRET=
   SQUARE_ENVIRONMENT=production
   SQUARE_WEBHOOK_SIGNATURE_KEY=
   SQUARE_OAUTH_REDIRECT_URL=https://api.yourdomain.com/api/v1/square/oauth/callback
   RESEND_API_KEY=
   EMAIL_FROM=alerts@yourdomain.com
   FRONTEND_URL=https://app.yourdomain.com
   ```
4. Add custom domain `api.yourdomain.com`.
5. Build command: `npm run build && npx prisma generate && npx prisma migrate deploy`.

### Step D — Frontend (Vercel)
1. Import GitHub repo, root = `frontend/`.
2. Environment variables:
   ```
   NEXT_PUBLIC_API_URL=https://api.yourdomain.com/api/v1
   ```
3. Add custom domain `app.yourdomain.com`.

### Step E — Square Production Setup
1. In Square Developer Dashboard, switch app to Production credentials.
2. Update OAuth redirect URL to production.
3. Configure webhook subscription:
   - URL: `https://api.yourdomain.com/api/v1/webhooks/square`
   - Events: `dispute.created`, `dispute.updated`, `dispute.evidence_required`, `payment.created`, `payment.updated`
4. Copy production webhook signature key to Railway.

### Step F — Smoke Tests
After deploy, run these checks:
1. `curl https://api.yourdomain.com/api/v1/health` → 200
2. Register a test owner from the live frontend.
3. Connect Square (sandbox or real merchant).
4. Verify a payment syncs.
5. Verify a test webhook is received and processed.
6. Check `/admin/queues` shows healthy workers.

### Step G — Monitoring
- Set up Railway health checks on `/api/v1/health`.
- Set up Better Stack or Uptime Robot to ping `/health` every 1 minute.
- Pipe Pino logs to Better Stack (`pino-logflare` or HTTP transport).

### Step H — Backups
- Enable Supabase daily backups.
- Document restore procedure in `RUNBOOK.md`.

## Done When
- Live URL works for both api and frontend.
- A real OAuth connect → payment sync → webhook → evidence submission flow works end-to-end on production.
- Logs and uptime monitoring active.
