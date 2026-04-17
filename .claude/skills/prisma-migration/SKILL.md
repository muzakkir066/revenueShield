# Skill — Safe Prisma Migrations

## When to use
Any change to `backend/prisma/schema.prisma` that will be deployed.

## Steps
1. Edit schema.prisma
2. Run `npx prisma migrate dev --name <verb-noun>`
3. Inspect generated SQL in `backend/prisma/migrations/*/migration.sql`
4. Run `npx prisma generate`
5. Commit schema.prisma AND migrations folder

## Safe patterns
- ADD column with default or NULL → safe
- ADD index → safe (may lock briefly on large tables)
- ADD table → safe

## Dangerous (require plan)
- DROP TABLE / DROP COLUMN → data loss, confirm backup
- ALTER COLUMN type → cast must succeed for all rows
- ADD NOT NULL without default on existing table → fails if rows exist
- RENAME → use 2-step (add new → backfill → drop old next release)

## Production
Use `npx prisma migrate deploy` (never `migrate dev` in prod).
