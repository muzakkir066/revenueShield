# Task 36 — Stripe Billing & Subscriptions 🔴

## Agent
`backend-engineer` + `frontend-engineer`

## Why
You cannot charge customers without this. Stripe is the SaaS standard.

## Prompt
Read `CLAUDE.md`. Execute Step 36.

### Stripe Account Setup (manual)
1. Create Stripe account at stripe.com
2. In Stripe Dashboard → Products, create:
   - **Free Trial** — 14 days, no card required
   - **Starter** — $49/mo, up to 100 disputes/year, 1 location
   - **Pro** — $149/mo, unlimited disputes, 5 locations, priority support
   - **Enterprise** — Contact sales (no public price)
3. Copy each price ID (`price_xxx`).
4. Get API keys: `STRIPE_SECRET_KEY`, `STRIPE_PUBLISHABLE_KEY`, `STRIPE_WEBHOOK_SECRET`.

### Schema
Add models:

**Subscription**
- id, restaurantId (fk, unique)
- stripeCustomerId, stripeSubscriptionId
- planId (enum: TRIAL, STARTER, PRO, ENTERPRISE)
- status (enum: TRIALING, ACTIVE, PAST_DUE, CANCELED, UNPAID)
- currentPeriodStart, currentPeriodEnd
- trialEndsAt
- cancelAtPeriodEnd (Boolean)
- createdAt, updatedAt

**Invoice**
- id, subscriptionId (fk)
- stripeInvoiceId
- amount, currency, status
- paidAt, hostedInvoiceUrl, pdfUrl
- createdAt

**UsageRecord** (for metered features)
- id, restaurantId, metric (e.g., "disputes_handled"), quantity, recordedAt

Run migration `stripe-billing`.

### Backend

1. **Install:** `npm install stripe`

2. **`StripeService`** — wraps Stripe SDK with typed methods:
   - `createCustomer(restaurant)`
   - `createCheckoutSession(restaurantId, priceId)`
   - `createPortalSession(restaurantId)` — for customers to manage subscription
   - `cancelSubscription(restaurantId)`

3. **Endpoints (`/api/v1/billing/*`):**
   - `POST /billing/checkout` → returns Stripe Checkout URL for selected plan
   - `POST /billing/portal` → returns Customer Portal URL
   - `GET /billing/subscription` → current subscription details
   - `GET /billing/invoices` → list of invoices
   - `POST /billing/cancel` → cancel at period end
   - `POST /billing/resume` → undo cancellation

4. **Webhook handler** `POST /api/v1/webhooks/stripe`
   - Verify Stripe signature with `STRIPE_WEBHOOK_SECRET`
   - Handle events:
     - `checkout.session.completed` → create Subscription row
     - `customer.subscription.updated` → sync status
     - `customer.subscription.deleted` → mark canceled
     - `invoice.payment_succeeded` → create Invoice row
     - `invoice.payment_failed` → set status PAST_DUE, send email
   - Idempotent (use existing webhook event table from Task 20)

5. **`SubscriptionGuard`** — checks the restaurant has an active subscription:
   - Apply to feature endpoints: payment sync, evidence submission, analytics
   - During trial: works
   - PAST_DUE: 7-day grace period, then blocked
   - CANCELED: blocked immediately
   - Returns 402 Payment Required with message

6. **Trial setup** — on registration, auto-create a TRIAL subscription record (no Stripe customer yet, just a local marker with `trialEndsAt = +14 days`).

7. **Trial expiry job** (BullMQ scheduled, daily):
   - Find trials ending in 3 days → send "trial ending" email
   - Find trials ending in 1 day → send "trial ends tomorrow" email
   - Find expired trials with no payment method → set status CANCELED

### Frontend

1. **`/billing` page** (in settings):
   - Current plan card with status badge
   - Trial countdown if applicable
   - "Upgrade" button → opens Stripe Checkout
   - "Manage subscription" button → opens Stripe Portal
   - Invoice history table with download links

2. **`/pricing` page** (public):
   - 3 plan cards (Starter, Pro, Enterprise)
   - Feature comparison table
   - "Start free trial" CTA → registration

3. **Plan badge** in sidebar showing current plan + trial days remaining.

4. **Upgrade modal** — when user hits a feature blocked by their plan: "Upgrade to Pro to unlock unlimited disputes" with upgrade button.

5. **Past-due banner** — red banner across top when status is PAST_DUE: "Payment failed. Please update your card to avoid losing access in X days."

### Email Templates
- `TrialEndingEmail.tsx` (3 days, 1 day)
- `PaymentFailedEmail.tsx`
- `SubscriptionCanceledEmail.tsx`
- `WelcomeToPaidPlanEmail.tsx`

### Tests
- [ ] Create checkout session → returns valid URL
- [ ] Webhook with invalid signature → 401
- [ ] `checkout.session.completed` → subscription created
- [ ] PAST_DUE blocks feature endpoints after grace period
- [ ] Trial expiry job correctly identifies expiring trials

## Done When
- New users get 14-day trial automatically
- Users can subscribe via Stripe Checkout
- Users can manage cards/cancel via Stripe Portal
- Failed payments trigger email + grace period
- Plan limits enforced server-side
