# Task 08 — Risk Detection

## Agent
`backend-engineer`

## Prompt
Read `CLAUDE.md`. Build risk scoring.

Rules:
- amount > $200 → +30
- customer created < 24h ago → +25
- 3+ payments from same customer in 10 min → +25
- location mismatch → +20

Requirements:
1. RiskDetectionService.scorePayment(paymentId) sums scores, stores in payment.riskScore
2. Listen to payment.created, auto-score
3. GET /risk-transactions?restaurantId=&minScore=50 paginated
4. GET /risk-transactions/:id with score breakdown (which rules fired)

## Done When
- Every payment gets a score
- High-risk endpoint works
