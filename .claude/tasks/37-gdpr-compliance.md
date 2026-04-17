# Task 38 — GDPR Compliance: Data Export & Account Deletion 🔴

## Agent
`backend-engineer` + `frontend-engineer`

## Why
Legally required in EU (GDPR) and California (CCPA). Users must be able to export all their data and delete their account. Fines for non-compliance start at €20M.

## Prompt
Read `CLAUDE.md`. Execute Step 38.

### Schema
Add to `User`:
- `deletionRequestedAt` (DateTime, nullable)
- `deletionScheduledFor` (DateTime, nullable) — 30 days after request
- `dataExportRequestedAt` (DateTime, nullable)

Add `deletedAt` (DateTime, nullable) to ALL tables (soft delete pattern):
- Restaurant, User, Customer, Payment, Order, Dispute, Evidence, Reservation, Location, Subscription, Invoice

Update Prisma queries globally — exclude soft-deleted rows by default. Use Prisma middleware:
```ts
prisma.$use(async (params, next) => {
  if (params.action === 'findMany' || params.action === 'findFirst') {
    if (!params.args.where?.deletedAt) {
      params.args.where = { ...params.args.where, deletedAt: null };
    }
  }
  return next(params);
});
```

Run migration `gdpr-soft-deletes`.

### Data Export

1. **`POST /api/v1/account/export-data`** (auth required, rate-limited 1 req/day)
   - Marks `dataExportRequestedAt = now`
   - Enqueues BullMQ job `exports.generate-user-export`
   - Returns: "Your export is being prepared. You'll get an email when ready."

2. **Background job** `generate-user-export`:
   - Collects ALL data for the user's restaurant: profile, users, customers, payments, orders, disputes, evidence (metadata only — no file contents), reservations, subscription, invoices, audit logs.
   - Generates a ZIP file containing:
     - `data.json` — structured export
     - `README.md` — explains what each file contains
     - `data.csv` files per table for spreadsheet import
   - Uploads ZIP to S3/R2 with 7-day expiry (need file storage from Task 39 — or store in DB temporarily as bytes if Task 39 not done yet).
   - Sends email with download link.

3. **`GET /api/v1/account/export-data/:exportId/download`**
   - Validates user owns this export
   - Returns presigned download URL or streams the file
   - Token-protected, single-use

### Account Deletion

1. **`POST /api/v1/account/delete`** (auth required)
   - Body: `{ password, reason? }`
   - Verify password (extra confirmation).
   - Set `deletionRequestedAt = now`, `deletionScheduledFor = now + 30 days`.
   - Cancel Stripe subscription immediately.
   - Send email: "Your account is scheduled for deletion in 30 days. Login anytime in the next 30 days to cancel."
   - Logout all sessions.

2. **`POST /api/v1/account/delete/cancel`** (auth required)
   - If user logs in during the 30-day window, they can cancel.
   - Clear `deletionRequestedAt` and `deletionScheduledFor`.

3. **Scheduled job** `purge-deleted-accounts` (daily at 03:00 UTC):
   - Find users where `deletionScheduledFor < now`
   - Hard-delete in correct FK order:
     - Evidence → Disputes → Orders → Payments → Customers → Reservations → Locations → SquareConnections → Invoices → Subscription → Users → Restaurant
   - Anonymize anything that must be retained for legal reasons (invoices for tax records): replace name/email with "DELETED USER".
   - Log to audit table.

4. **Login intercept**: if user logs in during deletion window, show big modal: "Your account is scheduled for deletion on [date]. [Cancel deletion] or [Continue with deletion]"

### Frontend

1. **`/settings/privacy` page**:
   - Section: **Export Your Data**
     - "Download all data we have about you and your restaurant"
     - "Request Export" button
     - Status: "Last requested: ..." or "Export ready: [Download]"
   - Section: **Delete Your Account**
     - Red warning box explaining consequences
     - "Delete Account" button → confirmation modal
     - Modal: type your email + password to confirm
     - After click: shows scheduled deletion date

2. **Pending deletion banner** on every page if `deletionScheduledFor` is set:
   - Red banner: "Your account will be deleted on [date]. [Cancel deletion]"

### Tests
- [ ] User can request export → job runs → email arrives with download link
- [ ] Download link works once, then expires
- [ ] User can request deletion with password
- [ ] Deletion job runs after 30 days and removes data
- [ ] User can cancel deletion within window
- [ ] Soft deletes hide rows from normal queries
- [ ] Stripe subscription canceled on deletion request

## Done When
- Users can export full data archive
- Users can delete account with 30-day grace period
- All data hard-deleted after grace period
- GDPR compliance documented in Privacy Policy
