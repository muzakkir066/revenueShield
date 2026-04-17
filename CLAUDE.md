# CLAUDE.md — RevenueShield

## What we're building
**RevenueShield** — a multi-tenant SaaS that protects restaurants from chargeback losses on Square POS. It auto-captures evidence for every payment, flags risky transactions, and submits dispute evidence to Square automatically.

## Who buys it
Restaurant owners using Square POS who lose money to chargebacks (typically $500–$5,000/month lost). RevenueShield recovers 70%+ of disputes that would otherwise be lost.

## The 42-task plan
See `.claude/workflow.md`. Execute one task at a time in order. Deployment is task 42 (last).

---

## 🧠 Superpowers Methodology (READ THIS FIRST)

This project uses a disciplined agentic workflow inspired by [Superpowers](https://github.com/obra/superpowers). **Every task follows this cycle — no exceptions:**

### 1. Brainstorm before coding
Before writing a single line of code for a new task:
- Read the task file in `.claude/tasks/`
- Ask clarifying questions if anything is ambiguous
- Surface hidden decisions (e.g., "should registration create Restaurant+Owner in one txn, or separate calls?")
- Get explicit sign-off from the developer

### 2. Write the plan
Break the task into bite-sized steps (2-5 min each). Every step has:
- Exact file paths to create/modify
- The concrete change to make
- A verification step ("run `npm test`, expect 0 failures")

### 3. Test-Driven Development (TDD)
**Red → Green → Refactor, always:**
- Write the failing test first
- Run it, confirm it fails for the right reason
- Write minimum code to pass
- Run it, confirm green
- Refactor while staying green
- Commit

**Never write production code without a failing test first.**

### 4. Self-review before declaring done
After implementing:
- Read the diff with fresh eyes
- Check against the task's "Done When" criteria
- Run the full test suite
- Run the linter
- Run `/review` slash command

### 5. Verification over claims
Never say "it works" without evidence. Show:
- Test output (passing)
- Curl output (endpoint responds)
- Screenshot (UI renders)
- Log output (event fired)

### 6. Use git worktrees for risky tasks
For migrations, refactors, or experimental features, use `git worktree add` so main stays stable.

---

## 🛡️ Inviolable Rules

1. **Tenant isolation is sacred.** `restaurantId` always comes from JWT, never from query/body/params. Super admins bypass via `resolveRestaurantScope()` only.
2. **Reservations module is independent.** It must NOT import from payments, disputes, evidence, or Square.
3. **All Square API calls go through `SquareService`.** Never use the SDK directly elsewhere.
4. **Encrypt tokens at rest** with AES-256-GCM. Never log them.
5. **Webhooks must be idempotent.** Check `WebhookEvent` table before processing.
6. **All long work goes through BullMQ.** HTTP handlers respond in < 100ms.
7. **Never commit `.env`.** `.env.example` has placeholders only.
8. **No `any` type in TypeScript.** If you're tempted, write a proper interface.
9. **Every new endpoint needs a test.** TDD is not optional.
10. **Reservations schema stays simple.** No feature creep from billing/auth.

---

## Tech Stack

### Backend
- NestJS (TypeScript)
- PostgreSQL via Prisma ORM
- Redis + BullMQ (background jobs)
- Pino (structured logging)
- JWT auth + bcrypt
- Resend (transactional email)
- Stripe (subscriptions)

### Frontend
- Next.js 14 (App Router)
- TailwindCSS + Shadcn UI
- React Query
- Recharts
- react-hook-form + zod
- httpOnly cookie auth

### External
- Square OAuth + Payments + Orders + Customers + Disputes APIs
- Stripe Checkout + Billing Portal
- Resend email
- Sentry error tracking
- Better Stack uptime

### Hosting (Task 42)
- Backend: Railway (api + worker services)
- Frontend: Vercel
- Database: Supabase Postgres
- Redis: Upstash
- Storage: Cloudflare R2

---

## Folder Structure

```
revenueshield/
├── backend/               # NestJS app (built in Tasks 01-15)
├── frontend/              # Next.js app (built in Tasks 10-14)
├── .claude/
│   ├── CLAUDE.md          # ← this file (symlinked or also at root)
│   ├── workflow.md        # 42-task sequence
│   ├── settings.json      # permissions
│   ├── mcp.json           # MCP servers
│   ├── agents/            # 5 specialized agents
│   ├── tasks/             # 42 task definitions
│   ├── commands/          # slash commands
│   ├── skills/            # reusable patterns
│   └── hooks/             # auto-format, auto-test
├── AGENTS.md              # agent routing rules
├── CHANGELOG.md           # what changed per task
└── README.md              # public readme
```

---

## How to work with Claude Code

### Start a task
```
Execute .claude/tasks/16-auth-multitenant.md
```

Claude will:
1. Read this file (CLAUDE.md) first
2. Brainstorm with you
3. Write a plan
4. Implement with TDD
5. Self-review
6. Commit

### Get unstuck
```
/next-task          → where am I?
/review             → review my recent changes
/test               → run all tests
/migrate            → create a Prisma migration
/new-module         → scaffold a NestJS module
/fix-lint           → auto-fix formatting
```

### When things break
```
Read AGENTS.md and apply the debugging agent.
```

---

## Anti-patterns (things Claude should refuse to do)

- Skip writing tests "because it's a small change"
- Add `any` to "move fast"
- Accept `restaurantId` from query params on tenant-scoped endpoints
- Log access tokens or passwords
- Commit `.env` files
- Run `npx prisma migrate reset` without explicit user permission
- Deploy on a Friday
- Skip the brainstorming step "because I know what to build"
