# Task 04 — Payment Sync

## Agent
`backend-engineer`

## Prompt
Read `CLAUDE.md`. In payments module, implement sync.

Requirements:
1. PaymentSyncService with syncCustomers(restaurantId), syncPayments(restaurantId), syncOrders(restaurantId)
2. Cursor-based pagination, upsert by Square ID
3. Endpoints POST /payments/sync/:restaurantId and POST /customers/sync/:restaurantId
4. Log progress
5. Emit `payment.created` event via @nestjs/event-emitter on every new payment

## Done When
- Sync pulls sandbox data and stores it
- payment.created event fires
