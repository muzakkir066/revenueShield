# Task 03 — Square Integration

## Agent
`backend-engineer`

## Prompt
Read `CLAUDE.md`. Create SquareModule in backend/src/square/.

Requirements:
1. Install and configure `square` SDK
2. SquareService reads SQUARE_ACCESS_TOKEN, SQUARE_ENVIRONMENT from config
3. Typed methods: getCustomers(cursor?), getCustomerById, getPayments, getPaymentById, getOrderById, getDisputes, getDisputeById, submitDisputeEvidence
4. Wrap all SDK calls in try/catch with SquareApiException
5. Handle BigInt serialization (Square returns BigInt)
6. Export SquareModule as global
7. Test endpoint GET /square/ping returns Square locations

## Done When
- Any module can inject SquareService
- /square/ping works
