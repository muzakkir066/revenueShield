# Task 33 — Password Reset / Forgot Password 🔴

## Agent
`backend-engineer` + `frontend-engineer`

## Why
Right now if a user forgets their password they're locked out forever. Every real product needs password recovery.

## Prompt
Read `CLAUDE.md`. Execute Step 33.

### Schema
Add `PasswordResetToken` model:
- id, userId (fk), tokenHash (string, unique), expiresAt (DateTime), usedAt (DateTime, nullable), createdAt
- Index on tokenHash

Run migration `password-reset`.

### Backend Endpoints

1. **`POST /api/v1/auth/forgot-password`** (public, rate-limited 3 req/min per IP)
   - Body: `{ email }`
   - Lookup user by email.
   - **Always return 200 OK** even if email doesn't exist (prevents email enumeration).
   - If user exists:
     - Generate 32-byte random token: `crypto.randomBytes(32).toString('hex')`
     - Store SHA-256 hash of token in `PasswordResetToken`, expires in 1 hour.
     - Enqueue `notifications.send-email` job with `password-reset` template, including reset URL: `${FRONTEND_URL}/reset-password?token=${rawToken}`
   - Invalidate any existing unused tokens for that user (only one active token at a time).

2. **`POST /api/v1/auth/reset-password`** (public, rate-limited 5 req/min)
   - Body: `{ token, newPassword }`
   - Validate password rules (≥12 chars, upper, lower, digit, symbol).
   - Hash incoming token with SHA-256, lookup in DB.
   - Reject if: not found, expired, or already used.
   - Update user's `passwordHash`, mark token `usedAt = now`.
   - Invalidate all that user's existing JWT sessions (add a `tokenVersion` field to User and increment it; JWT validation checks version).
   - Send confirmation email "your password was changed".
   - Return 200 with new JWT.

### Email Template
Create `PasswordResetEmail.tsx` (React Email):
- Greeting with user name
- Big "Reset Password" button
- Link expires in 1 hour
- "If you didn't request this, ignore this email" footer
- Security tip

### Frontend Pages

1. **`/forgot-password`**
   - Email input, submit button
   - On success: "Check your email for reset instructions" (always show this, even if email didn't exist)
   - Link back to login

2. **`/reset-password?token=...`**
   - Reads token from URL query
   - New password + confirm password fields
   - Live password strength validation
   - On submit: calls reset endpoint, shows success, redirects to dashboard
   - On error (invalid/expired token): show "Link expired" + button to request new one

3. Add **"Forgot password?"** link on the login page below the password field.

### Tests
- [ ] Request reset for existing email → 200 + email sent
- [ ] Request reset for non-existent email → 200 (no enumeration)
- [ ] Use valid token → password changed, old JWTs invalidated
- [ ] Use expired token → rejected
- [ ] Use already-used token → rejected
- [ ] Rate limit: 4th request in 1 min → 429

## Done When
- User can recover account end-to-end via email link.
- All security checks in place (no enumeration, single-use tokens, rate limiting).
