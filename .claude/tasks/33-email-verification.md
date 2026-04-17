# Task 34 — Email Verification 🔴

## Agent
`backend-engineer` + `frontend-engineer`

## Why
Without verification, users sign up with fake emails, you can't reach them, and spammers create fake accounts.

## Prompt
Read `CLAUDE.md`. Execute Step 34.

### Schema
Add to `User` model:
- `emailVerifiedAt` (DateTime, nullable)
- `emailVerificationTokenHash` (string, nullable)
- `emailVerificationExpiresAt` (DateTime, nullable)

Run migration `email-verification`.

### Backend Logic

1. **On registration** (update existing register endpoint):
   - Create user with `emailVerifiedAt = null`.
   - Generate verification token, store hash + expiry (24 hours).
   - Send verification email with link: `${FRONTEND_URL}/verify-email?token=${rawToken}`
   - Still return JWT so user can login, but JWT payload includes `emailVerified: false`.

2. **`POST /api/v1/auth/verify-email`** (public)
   - Body: `{ token }`
   - Lookup user by token hash, check expiry.
   - Set `emailVerifiedAt = now`, clear token fields.
   - Return new JWT with `emailVerified: true`.

3. **`POST /api/v1/auth/resend-verification`** (auth required, rate-limited 3 req/hour)
   - Generate new token, send new email.
   - Old token invalidated.

### Block Sensitive Actions Until Verified
Create `@RequireEmailVerified()` decorator. Apply to:
- `POST /api/v1/square/oauth/authorize` (can't connect Square)
- `POST /api/v1/disputes/:id/submit-evidence`
- `POST /api/v1/payments/sync/:restaurantId`

If unverified, return 403 `{ error: 'EMAIL_NOT_VERIFIED' }`.

Reservations + read-only endpoints stay unblocked so user can explore.

### Email Template
Create `EmailVerificationEmail.tsx`:
- Welcome message
- Big "Verify Email" button
- "Link expires in 24 hours"
- Brand footer

### Frontend

1. **`/verify-email?token=...`** page
   - Auto-submits token on load.
   - Shows spinner → success → redirects to dashboard.
   - On failure: "Link expired or invalid" + resend button.

2. **Verification banner** (`components/verify-email-banner.tsx`)
   - Yellow banner at top of every page when `user.emailVerified === false`.
   - Text: "Please verify your email to unlock all features."
   - "Resend email" button.
   - Dismissable for current session only (reappears next visit).

3. **Block UI states**: when user tries to click "Connect Square" while unverified, show modal "Verify your email first" instead of starting OAuth flow.

### Tests
- [ ] New registration sends verification email
- [ ] Valid token verifies email
- [ ] Expired token rejected
- [ ] Sensitive endpoints return 403 EMAIL_NOT_VERIFIED for unverified users
- [ ] Read endpoints work for unverified users
- [ ] Resend rate limit enforced

## Done When
- New users get verification email.
- They can browse but cannot connect Square or submit evidence until verified.
- Banner reminds them to verify on every page.
