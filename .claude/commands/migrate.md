Create a new Prisma migration using the `database-engineer` agent.

Ask me what the migration should do, then:
1. Update `backend/prisma/schema.prisma`
2. Run `npx prisma migrate dev --name <descriptive-name>`
3. Verify migration applies cleanly
4. Run `npx prisma generate`
5. Check no destructive ops (DROP TABLE/COLUMN without backup plan)
