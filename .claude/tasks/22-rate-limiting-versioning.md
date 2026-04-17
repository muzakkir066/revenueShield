# Task 22 — Rate Limiting & API Versioning 🔵

## Agent
`backend-engineer`

## Prompt
Read `CLAUDE.md`. Execute Step 22.

### API Versioning
1. Enable Nest URI versioning in `main.ts`:
   ```ts
   app.enableVersioning({ type: VersioningType.URI, defaultVersion: '1' });
   ```
2. Set global prefix `api`. All routes now live under `/api/v1/...`.
3. Update all controllers to use `@Controller({ path: 'payments', version: '1' })`.
4. Update frontend `NEXT_PUBLIC_API_URL` base path accordingly.

### Rate Limiting
1. Install `@nestjs/throttler`.
2. Configure global throttler:
   - Default: 100 req/min per IP
   - Auth endpoints (`/auth/login`, `/auth/register`): 5 req/min per IP
   - Webhooks: NO throttling (Square needs reliable delivery)
3. Use `@SkipThrottle()` on webhook routes.
4. Use `@Throttle({ default: { limit: 5, ttl: 60000 } })` on auth routes.

### CORS
- Configure CORS to allow only:
  - `http://localhost:3000` (dev)
  - `FRONTEND_URL` env var (prod)
- Allow credentials, allow Authorization header.

### Security Headers
- Install `helmet`, apply globally.

## Done When
- All endpoints respond under `/api/v1/`.
- Brute-forcing login is blocked after 5 attempts.
- Webhooks not throttled.
