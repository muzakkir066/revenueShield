# Task 32 — Super Admin Panel 🔴

## Agent
`backend-engineer` + `frontend-engineer` + `database-engineer`

## Why
You (the SaaS operator) need a panel showing how many restaurants are your customers, total revenue recovered across all of them, who's connected Square, system health, and an audit log. This is SEPARATE from restaurant owner/staff — super admins see across ALL tenants.

## Prompt
Read `CLAUDE.md`. Execute Step 32.

### Schema Changes
1. Update `Role` enum:
   ```prisma
   enum Role {
     SUPER_ADMIN
     OWNER
     STAFF
   }
   ```
2. Make `User.restaurantId` **nullable**.
3. Add `mustChangePassword Boolean @default(false)` to `User` model.
4. Run migration: `npx prisma migrate dev --name super-admin-role`.

### Seed the Super Admin
Update `backend/prisma/seed.ts`:
```ts
import { PrismaClient, Role } from '@prisma/client';
import * as bcrypt from 'bcrypt';

const prisma = new PrismaClient();

async function seedSuperAdmin() {
  const email = 'muzakkir066@gmail.com';
  const defaultPassword = process.env.SUPER_ADMIN_DEFAULT_PASSWORD || 'ChangeMe#2026!';

  const existing = await prisma.user.findUnique({ where: { email } });
  if (existing) {
    // Never overwrite an existing super admin's password
    await prisma.user.update({
      where: { email },
      data: { role: Role.SUPER_ADMIN, restaurantId: null },
    });
    console.log(`✅ Super admin exists: ${email} (password untouched)`);
    return;
  }

  const passwordHash = await bcrypt.hash(defaultPassword, 12);
  await prisma.user.create({
    data: {
      email,
      name: 'Muzakkir',
      passwordHash,
      role: Role.SUPER_ADMIN,
      restaurantId: null,
      mustChangePassword: true,
    },
  });
  console.log(`✅ Super admin created: ${email}`);
  console.log(`   Default password: ${defaultPassword}`);
  console.log(`   ⚠ MUST change on first login.`);
}

async function main() {
  await seedSuperAdmin();
  // ... other seed data
}

main().finally(() => prisma.$disconnect());
```

Register in `package.json`:
```json
"prisma": { "seed": "ts-node prisma/seed.ts" }
```

Run: `npx prisma db seed`.

### Force Password Change on First Login
1. After login, if `mustChangePassword === true`, the JWT is restricted — only the change-password endpoint is allowed. All others return 403 `{ error: 'PASSWORD_CHANGE_REQUIRED' }`.
2. Endpoint `POST /api/v1/auth/change-password`:
   - Body: `{ currentPassword, newPassword }`
   - Verify current password.
   - New password: ≥ 12 chars + uppercase + lowercase + digit + symbol.
   - Hash, save, set `mustChangePassword = false`.
   - Return fresh full-access JWT.
3. Frontend: mandatory modal on first login — no close button.
4. Same endpoint usable by any user later from a settings page.

### Guard + Tenant Bypass
- Create `@SuperAdminOnly()` decorator.
- Helper:
  ```ts
  resolveRestaurantScope(user, queryRestaurantId?) {
    if (user.role === Role.SUPER_ADMIN) return queryRestaurantId ?? null; // null = all
    return user.restaurantId;
  }
  ```
- Write a test proving non-super-admin cannot pass `?restaurantId=` to bypass tenant filter.

### Admin API Endpoints (all under `/api/v1/admin/*`, `@SuperAdminOnly()`)

1. `GET /admin/overview` — platform stats:
   ```json
   {
     "totalRestaurants": 42,
     "activeRestaurants": 31,
     "newRestaurantsThisMonth": 7,
     "squareConnectedCount": 28,
     "totalUsers": 68,
     "totalPaymentsProcessed": 14520,
     "totalRecoveredAmount": 9842000,
     "totalDisputesHandled": 312,
     "platformWinRate": 0.74
   }
   ```

2. `GET /admin/restaurants?search=&page=&hasSquare=` — paginated list with owner email, squareConnected, payment/dispute counts, recovered amount, lastActivityAt.

3. `GET /admin/restaurants/:id` — full drill-down.

4. `GET /admin/system/health` — queue depths, failed jobs, DB/Redis status, last sync per restaurant.

5. Failed jobs (move from Task 20):
   - `GET /admin/failed-jobs`
   - `POST /admin/failed-jobs/:id/retry`
   - `POST /admin/failed-jobs/retry-all`

6. `GET /admin/audit-log` — filterable audit trail.

### Audit Log Table
`AdminAuditLog`: id, actorUserId, action, targetType, targetId, metadata (json), ipAddress, userAgent, createdAt.

Auto-log: SUPER_ADMIN_LOGIN, PASSWORD_CHANGED, FAILED_JOB_RETRY, MANUAL_STATUS_CHANGE, FAILED_LOGIN_ATTEMPT. Append-only.

### Frontend — Admin Route Group
`frontend/src/app/(admin)/admin/`.

1. **Login redirect by role:**
   - `SUPER_ADMIN` → `/admin/overview`
   - `OWNER` → `/dashboard`
   - `STAFF` → `/reservations`

2. **Forced password change modal** — if `mustChangePassword === true`, block everything. No cancel, no close. Live validation for password rules.

3. **Admin layout:** red banner "⚠ Super Admin Mode — viewing platform-wide data". Separate sidebar with only: Overview, Restaurants, System Health, Failed Jobs, Audit Log, Settings (change password, logout).

4. **Pages:** `/admin/overview`, `/admin/restaurants`, `/admin/restaurants/[id]`, `/admin/system`, `/admin/audit-log`, `/admin/settings`.

5. **Access protection:** middleware — if user NOT `SUPER_ADMIN`, `/admin/*` returns 404 (don't reveal route exists).

6. Super admins see ZERO owner nav. Cleanly separated.

### Rate Limiting
- `/api/v1/admin/*`: 30 req/min
- Login for super admin emails: 3 req/min (extra brute-force protection)

### Security Rules
- Super admin creation ONLY via `prisma db seed`. No HTTP endpoint can promote.
- Seed does NOT overwrite existing super admin's password.
- Production: set `SUPER_ADMIN_DEFAULT_PASSWORD` env var. Never commit real passwords.

### Test Checklist
- [ ] `prisma db seed` creates super admin if missing
- [ ] Running seed twice does not reset password
- [ ] Login with default password works
- [ ] First login forces password change
- [ ] After change, admin pages accessible
- [ ] Owner hitting `/api/v1/admin/*` → 403
- [ ] Owner hitting `/admin/overview` → 404
- [ ] Owner cannot bypass tenant filter with `?restaurantId=`
- [ ] Audit log rows created for admin actions
- [ ] No endpoint can promote a user to SUPER_ADMIN

## Done When
- `npx prisma db seed` creates `muzakkir066@gmail.com` as super admin.
- First login forces password change, then lands on `/admin/overview`.
- Overview shows total restaurants, recovered revenue, per-restaurant breakdown.
- No regular user can reach admin area.
- Every admin action audit-logged.
