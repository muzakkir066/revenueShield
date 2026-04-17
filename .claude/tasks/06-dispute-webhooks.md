# Task 06 — Dispute Webhooks

## Agent
`backend-engineer`

## Prompt
Read `CLAUDE.md`. Build Square webhook listener.

Requirements:
1. POST /webhooks/square
2. Verify signature with SQUARE_WEBHOOK_SIGNATURE_KEY and x-square-hmacsha256-signature header, reject invalid with 401
3. Handle: dispute.created (insert + link evidence), dispute.updated (update), dispute.evidence_required (mark status + emit event)
4. Idempotent
5. Respond 200 quickly

## Done When
- Invalid signature returns 401
- Simulated dispute.created creates row with evidence linked
