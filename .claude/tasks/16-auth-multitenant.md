# Task 16 — Auth & Multi-Tenant System 🔴

## Agent
`backend-engineer` + `database-engineer`

## Why
Without this, you cannot sell to multiple restaurants. Every query must be scoped to the logged-in user's restaurant.

## Prompt
Read `CLAUDE.md`. Execute Step 16.

### Schema Changes (Prisma)
1. Add `User` model:
   - id (cuid), email (unique), passwordHash, name
   - role (enum: OWNER, STAFF)
   - restaurantId (fk → Restaurant)
   - createdAt, updatedAt
2. Confirm every existing table already has `restaurantId`. If any are missing, add them.
3. Run migration: `npx prisma migrate dev --name auth-multitenant`.

### Auth Module
1. Install: `@nestjs/jwt`, `@nestjs/passport`, `passport`, `passport-jwt`, `bcrypt`.
2. `AuthService`:
   - `register(email, password, restaurantName)` → creates Restaurant + Owner User in a transaction.
   - `login(email, password)` → returns `{ accessToken, user }`.
   - `validateUser(payload)` → for JWT strategy.
3. `JwtStrategy` extracts user + restaurantId from token.
4. `JwtAuthGuard` global, with `@Public()` decorator for opt-out (login, register, webhooks).
5. `RolesGuard` + `@Roles(Role.OWNER)` decorator.
6. Endpoints:
   - `POST /api/v1/auth/register`
   - `POST /api/v1/auth/login`
   - `GET /api/v1/auth/me`

### Multi-Tenant Isolation (CRITICAL)
1. Create `@CurrentUser()` decorator that returns `{ userId, restaurantId, role }` from JWT.
2. Create `TenantInterceptor` that injects `restaurantId` into every Prisma query automatically — OR refactor all services to accept `restaurantId` and filter by it.
3. **Audit every existing controller** from Tasks 01–15: every list/get/update/delete must filter by `restaurantId` from the JWT, NEVER from query params.
4. Write a test that proves: User A from Restaurant 1 cannot read/modify any data from Restaurant 2.

## Done When
- Login returns JWT.
- Every protected endpoint requires Bearer token.
- Cross-tenant data access is impossible (test proves it).
- Migration applied cleanly.
