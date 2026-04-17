# Task 01 — Backend Setup

## Agent
`backend-engineer`

## Prompt
Read `CLAUDE.md`. Create NestJS backend in `backend/` folder.

Steps:
1. `nest new backend` with npm
2. Install: `@nestjs/config`, `@nestjs/axios`, `prisma`, `@prisma/client`, `class-validator`, `class-transformer`, `square`, `ioredis`
3. Generate modules: auth, restaurants, customers, payments, orders, disputes, evidence, webhooks, risk-detection, reservations
4. Setup ConfigModule globally
5. Create `.env.example` with DATABASE_URL, SQUARE_ACCESS_TOKEN, SQUARE_ENVIRONMENT, SQUARE_WEBHOOK_SIGNATURE_KEY, REDIS_URL, PORT

## Done When
- App starts on port 4000
- All 10 modules in app.module.ts
