# Task 35 — Onboarding Wizard 🔴

## Agent
`frontend-engineer` + `backend-engineer`

## Why
80% of SaaS signups abandon during onboarding. After registration, users see an empty dashboard and get confused. A guided wizard dramatically improves activation rate.

## Prompt
Read `CLAUDE.md`. Execute Step 35.

### Schema
Add to `Restaurant` model:
- `onboardingStep` (Int, default 0) — current step number
- `onboardingCompletedAt` (DateTime, nullable)
- `onboardingSkipped` (Boolean, default false)

Run migration `onboarding-state`.

### Onboarding Steps
1. **Verify Email** — checks `user.emailVerifiedAt`
2. **Restaurant Profile** — name (already set), timezone, business type, phone
3. **Connect Square** — OAuth flow (Task 17)
4. **Sync First Data** — trigger payment sync, wait for first batch
5. **Test Webhook** — instructions to create a $0.01 sandbox dispute, watch for webhook
6. **Notification Preferences** — pick which alerts to receive
7. **Invite Team** — optional, can skip
8. **Done** — celebratory screen

### Backend Endpoints
1. `GET /api/v1/onboarding/status` → returns:
   ```json
   {
     "currentStep": 3,
     "totalSteps": 8,
     "completed": false,
     "steps": [
       { "id": 1, "name": "Verify Email", "completed": true },
       { "id": 2, "name": "Restaurant Profile", "completed": true },
       { "id": 3, "name": "Connect Square", "completed": false, "current": true },
       ...
     ]
   }
   ```
   Each step's `completed` is computed from real data (not just stored), so it self-heals.

2. `POST /api/v1/onboarding/advance` — manual marker (e.g., user clicked "skip team invite").
3. `POST /api/v1/onboarding/skip` — sets `onboardingSkipped = true`, redirect to dashboard.
4. `POST /api/v1/onboarding/complete` — sets `onboardingCompletedAt`.

### Frontend

1. **Middleware redirect**: if logged-in user has incomplete onboarding AND not skipped, redirect from `/dashboard` to `/onboarding`.

2. **`/onboarding` page**:
   - Full-screen layout (no sidebar)
   - Progress bar at top showing all 8 steps
   - Current step content centered
   - "Next" / "Back" / "Skip for now" buttons
   - "I'll do this later" link in corner (sets onboardingSkipped)

3. **Per-step components**:
   - `VerifyEmailStep` — shows "we sent a verification email", auto-advances when verified (poll every 5s)
   - `ProfileStep` — form for timezone/phone/type
   - `ConnectSquareStep` — big button, opens OAuth, polls connection status
   - `SyncDataStep` — shows live progress: "Syncing customers... 23/100"
   - `TestWebhookStep` — instructions + "Listening for webhook..." spinner, auto-advances when first webhook received
   - `NotificationsStep` — checkboxes for email preferences
   - `InviteTeamStep` — email input + "Send invite" or "Skip"
   - `DoneStep` — confetti animation, "Go to Dashboard" button

4. **Dashboard checklist widget** (for users who skipped):
   - Small card on dashboard showing remaining steps
   - "Resume setup" link returns to onboarding
   - Auto-hides once all steps done

### Activation Tracking
Add to admin panel (Task 32):
- Activation funnel: % of users at each onboarding step
- Drop-off rate per step
- Average time to complete

### Tests
- [ ] New user redirected to onboarding
- [ ] Steps reflect real data (skipping verify-email impossible if not verified)
- [ ] Skip button works, can resume later
- [ ] Completed onboarding never re-triggered

## Done When
- New signups walk through guided setup.
- Self-healing step status — if user goes back and disconnects Square, that step uncompletes.
- Activation funnel visible in admin panel.
