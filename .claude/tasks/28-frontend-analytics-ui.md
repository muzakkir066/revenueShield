# Task 28 — Analytics Dashboard UI 🟢

## Agent
`frontend-engineer`

## Prompt
Read `CLAUDE.md`. Execute Step 28.

### Install Charts
- `recharts`

### Build Analytics Page
Create `app/analytics/page.tsx` (OWNER only).

### Layout
1. **Top filter bar**: date range (presets: Last 7 days, 30 days, 90 days, This year, Custom), location dropdown.

2. **Hero KPI cards** (4 cards):
   - **Total Recovered** — big number, green, with % change vs previous period
   - **Win Rate** — percentage with progress ring
   - **Active Disputes** — count + total amount at stake
   - **Protected Revenue** — sum, with subtitle "across X payments"

3. **Recovery trend chart** (line/area chart):
   - X axis: dates
   - Y axis: dollars
   - Three lines: Disputed (gray), Recovered (green), Lost (red)
   - Calls `GET /api/v1/analytics/trends`

4. **Win rate over time** (line chart):
   - Monthly win rate percentage.

5. **Top dispute reasons** (horizontal bar chart):
   - Calls `GET /api/v1/analytics/dispute-reasons`
   - Shows count and total amount per reason.

6. **High-risk transactions trend** (bar chart):
   - Daily count of payments with score ≥ 50.

### Update Existing Dashboard (`/dashboard`)
Add a new section above the existing stats:
- "You've recovered **$X,XXX** for your restaurant this month 🎉"
- Big celebratory banner if there are recent WON disputes.

### Polish
- All charts use the brand color palette.
- Loading skeletons match chart shapes (not generic gray boxes).
- Empty states with friendly copy: "No disputes yet — that's a good thing! When one comes in, you'll see your protection in action here."
- Export to CSV button on the analytics page (calls a new backend endpoint `GET /api/v1/analytics/export?from=&to=`).

## Done When
- Owners can see exactly how much money the SaaS has saved them.
- All charts render against real data.
- CSV export works.
