# Task 05 — Evidence Storage

## Agent
`backend-engineer`

## Prompt
Read `CLAUDE.md`. Build automatic evidence capture.

Requirements:
1. EvidenceService.captureForPayment(paymentId)
2. Listen to payment.created event
3. On event, insert 4 evidence rows: CUSTOMER_INFO, ORDER_ITEMS, RECEIPT (receipt URL), TIMESTAMP
4. Endpoint GET /payments/:id/evidence

## Done When
- Every synced payment auto-creates 4 evidence rows
