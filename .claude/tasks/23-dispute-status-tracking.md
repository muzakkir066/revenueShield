# Task 23 — Dispute Status Tracking 🟡

## Agent
`backend-engineer` + `database-engineer`

## Prompt
Read `CLAUDE.md`. Execute Step 23.

### Schema Update
Update `Dispute` model:
- Replace plain `status` String with enum `DisputeStatus`:
  - `INQUIRY_EVIDENCE_REQUIRED`
  - `INQUIRY_PROCESSING`
  - `INQUIRY_CLOSED`
  - `EVIDENCE_REQUIRED`
  - `PROCESSING`
  - `UNDER_REVIEW`
  - `SUBMITTED`
  - `WON`
  - `LOST`
  - `ACCEPTED`
  - `SUBMISSION_FAILED`
- Add fields:
  - `recoveredAmount` (Int, default 0) — amount kept if WON
  - `lostAmount` (Int, default 0) — amount lost if LOST
  - `resolvedAt` (DateTime, nullable)
  - `evidenceSubmittedAt` (DateTime, nullable)

Run migration `dispute-status-tracking`.

### Webhook Handler Updates
Update the `dispute.updated` handler to map Square's dispute states to the enum:
- Square `INQUIRY_EVIDENCE_REQUIRED` → `INQUIRY_EVIDENCE_REQUIRED`
- Square `EVIDENCE_REQUIRED` → `EVIDENCE_REQUIRED`
- Square `PROCESSING` → `PROCESSING`
- Square `WON` → `WON` + set `recoveredAmount = dispute.amount` + `resolvedAt = now`
- Square `LOST` → `LOST` + set `lostAmount = dispute.amount` + `resolvedAt = now`
- Square `ACCEPTED` → `ACCEPTED` + `lostAmount = dispute.amount`

### Manual Status Override (for testing/admin)
- `PATCH /api/v1/disputes/:id/status` (OWNER only) — manually set status, log who/when in an audit table.

### Audit Table
Create `DisputeStatusHistory`:
- id, disputeId (fk), fromStatus, toStatus, changedBy (userId or 'webhook'), changedAt
- Auto-insert row on every status change.

## Done When
- Status enum enforced.
- Won/lost disputes update recovered/lost amounts.
- Status history tracked for every dispute.
