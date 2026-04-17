# Task 25 — Notifications System 🟡

## Agent
`backend-engineer`

## Prompt
Read `CLAUDE.md`. Execute Step 25.

### Setup Email Provider (Resend)
1. Create a Resend account, verify a sending domain.
2. Install: `resend`, `@react-email/components`, `@react-email/render`.
3. Add `RESEND_API_KEY` and `EMAIL_FROM` env vars.

### Notification Service
Create `NotificationsService` with methods:
- `sendDisputeCreated(disputeId)`
- `sendEvidenceSubmitted(disputeId)`
- `sendDisputeWon(disputeId)`
- `sendDisputeLost(disputeId)`
- `sendSubmissionFailed(disputeId)`
- `sendHighRiskAlert(paymentId)` — only if payment score ≥ 70

All methods enqueue a `notifications.send-email` job (Task 19) — they do not send synchronously.

### Email Templates (React Email)
Create in `src/notifications/templates/`:
- `DisputeCreatedEmail.tsx`
- `EvidenceSubmittedEmail.tsx`
- `DisputeWonEmail.tsx` (celebratory, includes recovered amount)
- `DisputeLostEmail.tsx`
- `SubmissionFailedEmail.tsx` (urgent, action required)
- `HighRiskAlertEmail.tsx`

Each email should include restaurant name, dispute details, and a link to the dashboard.

### Notification Preferences
Add `NotificationPreference` model:
- id, userId (fk, unique)
- emailDisputeCreated (bool, default true)
- emailDisputeWon (bool, default true)
- emailDisputeLost (bool, default true)
- emailSubmissionFailed (bool, default true)
- emailHighRiskAlert (bool, default false)

Endpoint `GET/PATCH /api/v1/notifications/preferences`.

### Wire Up Triggers
Hook `NotificationsService` calls into:
- Webhook handler `dispute.created` → `sendDisputeCreated`
- Status change to WON → `sendDisputeWon`
- Status change to LOST → `sendDisputeLost`
- Status change to SUBMISSION_FAILED → `sendSubmissionFailed`
- Evidence submission service success → `sendEvidenceSubmitted`
- Risk scoring service when score ≥ 70 → `sendHighRiskAlert`

Always check `NotificationPreference` before sending.

### Optional: WhatsApp/SMS
Out of scope for now. Document the extension point: `NotificationsService` is channel-agnostic — adding Twilio later just means a new method that reads phone preferences.

## Done When
- All 6 email types send correctly in dev (use Resend test mode).
- Preferences are respected.
- No emails sent synchronously — all via queue.
