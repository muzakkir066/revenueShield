# Task 24 — Revenue Recovery Analytics 🟡

## Agent
`backend-engineer`

## Why
This is the metric restaurant owners actually buy the product for. Show them the money you saved them.

## Prompt
Read `CLAUDE.md`. Execute Step 24.

### Analytics Service
Create `AnalyticsService` with methods (all scoped by `restaurantId`, accept optional `from`/`to`/`locationId`):

1. `getRevenueRecovery(filter)`:
   ```
   {
     totalDisputed: number,        // sum of all dispute amounts in range
     totalRecovered: number,       // sum of recoveredAmount where status = WON
     totalLost: number,            // sum of lostAmount
     pending: number,              // sum of amount where status in PROCESSING/UNDER_REVIEW/SUBMITTED
     winRate: number,              // WON / (WON + LOST), as percentage
     disputesCount: { won, lost, pending, total }
   }
   ```

2. `getDisputeTrends(filter)`:
   - Returns array of `{ date, disputed, recovered, lost }` grouped by day for charting.

3. `getTopDisputeReasons(filter)`:
   - Returns `[{ reason, count, totalAmount }]` ordered by count desc.

4. `getRiskTrends(filter)`:
   - Daily count of high-risk transactions over time.

5. `getProtectedRevenue(filter)`:
   - Sum of payment amounts that have at least one captured evidence row.

### Endpoints
- `GET /api/v1/analytics/recovery?from=&to=&locationId=`
- `GET /api/v1/analytics/trends?from=&to=&locationId=`
- `GET /api/v1/analytics/dispute-reasons?from=&to=`
- `GET /api/v1/analytics/risk-trends?from=&to=`
- `GET /api/v1/analytics/protected-revenue?from=&to=`

### Performance
- These queries will be hit frequently. Use raw SQL with `$queryRaw` for aggregations where Prisma is slow.
- Add composite indexes:
  - `Dispute(restaurantId, status, createdAt)`
  - `Payment(restaurantId, createdAt, riskScore)`
- Cache results for 5 minutes in Redis (key: `analytics:{restaurantId}:{endpoint}:{filterHash}`).

## Done When
- All 5 endpoints return correct numbers against seed data.
- Cached responses < 50ms.
