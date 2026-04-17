# RevenueShield

Protect your restaurant's revenue from chargebacks. Automatically.

## What it does

RevenueShield connects to your Square POS and:

1. **Auto-captures evidence** for every payment (receipt, customer info, order items, timestamps)
2. **Detects risky transactions** before chargebacks happen (high amounts, new customers, velocity patterns)
3. **Submits evidence automatically** when a dispute arrives — no manual work
4. **Tracks your recovery** — see exactly how much money RevenueShield saved you

## Tech Stack

- **Backend:** NestJS + PostgreSQL + Prisma + Redis + BullMQ
- **Frontend:** Next.js 14 + TailwindCSS + Shadcn UI
- **Integrations:** Square OAuth, Stripe Billing, Resend Email, Sentry

## Getting Started

### Prerequisites
- Node.js 20+
- PostgreSQL 16+
- Redis 7+
- Square Developer account
- Stripe account (for billing)

### Setup

```bash
# Clone
git clone <your-repo-url> revenueshield
cd revenueshield

# Backend
cd backend
cp .env.example .env    # fill in your values
npm install
npx prisma generate
npx prisma migrate dev
npm run start:dev

# Frontend (new terminal)
cd frontend
cp .env.local.example .env.local
npm install
npm run dev
```

Backend: http://localhost:4000
Frontend: http://localhost:3000
API Docs: http://localhost:4000/docs

### Environment Variables

See `backend/.env.example` for the full list. Key ones:

```
DATABASE_URL=postgresql://...
REDIS_URL=redis://...
SQUARE_APP_ID=...
SQUARE_APP_SECRET=...
STRIPE_SECRET_KEY=...
JWT_SECRET=...
ENCRYPTION_KEY=...
```

## Development

This project uses an agentic workflow with Claude Code. See `.claude/workflow.md` for the 42-task roadmap.

```bash
# In Claude Code
/next-task         # see where you are
/brainstorm        # design before coding
/plan              # write implementation plan
/tdd               # start TDD cycle
/test              # run all tests
/review            # review recent changes
/debug             # systematic debugging
```

## License

Proprietary. All rights reserved.
