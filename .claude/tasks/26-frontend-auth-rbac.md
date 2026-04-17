# Task 26 — Frontend Auth & Role-Based UI 🟢

## Agent
`frontend-engineer`

## Prompt
Read `CLAUDE.md`. Execute Step 26.

### Auth Pages
1. Build `app/login/page.tsx`:
   - Email + password form (`react-hook-form` + `zod`)
   - Calls `POST /api/v1/auth/login`
   - Stores JWT in **httpOnly cookie via a Next.js Route Handler** (`app/api/auth/login/route.ts` proxies to backend and sets cookie). Do NOT use localStorage.
   - Redirects to `/dashboard` on success.
2. Build `app/register/page.tsx`:
   - Fields: restaurantName, ownerName, email, password
   - Same cookie flow.
3. Logout: Route Handler that clears the cookie.

### Auth Context
- Create `src/lib/auth.ts` with server-side helpers:
  - `getCurrentUser()` — reads cookie, calls `/api/v1/auth/me`, returns user or null.
  - `requireUser()` — server component helper that redirects to `/login` if not authed.
- Use in every protected page's server component:
  ```ts
  const user = await requireUser();
  ```

### Middleware
- Create `middleware.ts` at project root:
  - Protect all routes EXCEPT `/login`, `/register`, `/api/auth/*`.
  - If no valid cookie, redirect to `/login`.

### API Client Update
- Update `lib/api.ts`:
  - All requests go through Next.js Route Handlers (proxy pattern) so the JWT cookie is forwarded server-side.
  - OR: configure axios with `withCredentials: true` and pass cookie through.
- On 401 response: clear cookie, redirect to login.

### Role-Based UI
- `OWNER` sees: Dashboard, Payments, Disputes, Risk Transactions, Reservations, Settings, Analytics, Admin (queues, failed jobs).
- `STAFF` sees: Reservations only.
- Hide nav items based on `user.role`.
- Server-side: in each page, also check role and 403 if not allowed (defense in depth — never trust UI alone).

### Connect Square Page
- Build `app/settings/integrations/page.tsx`:
  - Shows Square connection status (calls `GET /api/v1/square/oauth/status`).
  - "Connect Square" button → opens `/api/v1/square/oauth/authorize` in new tab.
  - "Disconnect" button if connected.
  - After OAuth callback redirects back, show success toast.

## Done When
- User can register, login, logout.
- Cookie is httpOnly (verify in DevTools).
- Staff cannot see owner pages even by typing the URL.
- Square connect flow works end-to-end.
