# Task 42 — Customer Support System 🟡

## Agent
`backend-engineer` + `frontend-engineer`

## Why
When customers have problems, they need a way to reach you. No support = bad reviews, churn, refunds.

## Prompt
Read `CLAUDE.md`. Execute Step 42.

### Pick An Approach

**Option A — Third-party widget (fastest, recommended)**
Use Crisp, Intercom, or Plain.com. Free tiers exist.
- Pros: Live chat, mobile apps for you, conversation history, integrations
- Cons: Monthly cost at scale, vendor dependency

**Option B — Built-in ticket system (more control)**
Build a simple ticket system inside the app.
- Pros: No vendor cost, owned data
- Cons: More work, no live chat unless you build it

**Recommended: Do Option A now (1 day) + Option B for premium plans later (1 week).**

### Option A — Crisp Integration (Default)

1. Sign up at crisp.chat (free tier).
2. Get your `CRISP_WEBSITE_ID`.
3. Frontend: install `crisp-sdk-web`
4. Add to root layout:
   ```ts
   import { Crisp } from 'crisp-sdk-web';

   useEffect(() => {
     Crisp.configure(process.env.NEXT_PUBLIC_CRISP_WEBSITE_ID!);
     if (user) {
       Crisp.user.setEmail(user.email);
       Crisp.user.setNickname(user.name);
       Crisp.session.setData({
         restaurantId: user.restaurantId,
         plan: subscription?.plan,
         userId: user.id,
       });
     }
   }, [user]);
   ```
5. Crisp widget appears bottom-right on all pages.
6. Configure operating hours and auto-responses in Crisp dashboard.
7. Connect Crisp mobile app on your phone for notifications.

### Option B — In-App Ticket System (for later)

#### Schema
**Ticket**
- id, restaurantId (fk), userId (fk)
- subject, status (OPEN, PENDING, RESOLVED, CLOSED), priority (LOW, NORMAL, HIGH, URGENT)
- assignedToUserId (fk, nullable, super admin user)
- createdAt, updatedAt, resolvedAt

**TicketMessage**
- id, ticketId (fk), authorUserId (fk)
- body (markdown)
- attachments (json — file URLs)
- isInternal (bool — internal notes vs customer-visible)
- createdAt

#### Endpoints
- `POST /api/v1/support/tickets` — create
- `GET /api/v1/support/tickets` — list user's tickets (or all for super admin)
- `GET /api/v1/support/tickets/:id` — detail with messages
- `POST /api/v1/support/tickets/:id/messages` — reply
- `PATCH /api/v1/support/tickets/:id` — update status (super admin)

#### Frontend
- `/support` — list tickets
- `/support/new` — create ticket form
- `/support/[id]` — conversation view

#### Super Admin View
- Add `/admin/support` to admin panel
- Inbox view of all tickets across restaurants
- Filter by status, priority, restaurant
- Reply, assign, change status
- Internal notes (not visible to customer)

### Help Center / Knowledge Base

Create `/help` route group with markdown articles:

- `/help` — landing with categories
- `/help/getting-started` — onboarding articles
- `/help/disputes` — how disputes work
- `/help/square-integration` — connect Square, troubleshooting
- `/help/billing` — subscription, invoices
- `/help/api` — for developers (link to Swagger from Task 31)
- `/help/[slug]` — individual article

Store articles as `.md` files in `frontend/src/content/help/`. Use `react-markdown` to render.

Add search bar at top of help center using simple client-side fuzzy search.

### Status Page
Use Better Stack's status page (from Task 39) at `status.yourdomain.com`:
- Components: API, Frontend, Database, Square Integration, Email
- Incident history
- Subscribe to updates

Link from main app footer.

### In-App Help Widgets
- "?" icon next to confusing fields → tooltip with explanation
- Empty state CTAs link to relevant help articles
- "Need help?" link in user menu → opens Crisp or `/support`

### Email Routing
Set up `support@yourdomain.com`:
- Forwards to your inbox
- Or routes into Crisp/ticketing system

### Tests
- [ ] Crisp widget loads on logged-in pages
- [ ] User context (email, plan) sent to Crisp
- [ ] Help center articles render
- [ ] Help search returns relevant results
- [ ] Status page accessible

## Done When
- Customers can reach you via chat widget on every page
- Help center has at least 10 starter articles
- Status page is live
- You receive notifications when customers message you
