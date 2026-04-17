# Task 41 — Team Invitations & Member Management 🟡

## Agent
`backend-engineer` + `frontend-engineer`

## Why
OWNER currently can't invite STAFF. Restaurants need to add managers, hosts, and admin staff. Without this, only one person per restaurant can use the product.

## Prompt
Read `CLAUDE.md`. Execute Step 41.

### Schema
Add `Invitation` model:
- id, restaurantId (fk), email, role (enum: STAFF | OWNER)
- tokenHash (string, unique), expiresAt (DateTime)
- invitedByUserId (fk → User)
- acceptedAt (DateTime, nullable)
- canceledAt (DateTime, nullable)
- createdAt
- Index: (restaurantId, email)

Run migration `team-invitations`.

### Backend Endpoints (all OWNER only, scoped to restaurant)

1. **`POST /api/v1/team/invitations`**
   - Body: `{ email, role }`
   - Reject if email already a member of this restaurant.
   - Reject if active invite for this email already exists.
   - Generate token (32 random bytes), store hash, expires in 7 days.
   - Enqueue email job with invitation link.
   - Return invitation record.

2. **`GET /api/v1/team/invitations`** → list pending + accepted invitations for restaurant.

3. **`DELETE /api/v1/team/invitations/:id`** → cancel pending invite.

4. **`POST /api/v1/team/invitations/:id/resend`** → regenerate token + resend email.

5. **`GET /api/v1/team/members`** → list all users in this restaurant with role + last login.

6. **`PATCH /api/v1/team/members/:userId`**
   - Body: `{ role }`
   - Change a member's role (STAFF ↔ OWNER).
   - Must always have at least 1 OWNER per restaurant — block last OWNER demotion.

7. **`DELETE /api/v1/team/members/:userId`**
   - Remove a member (soft delete).
   - Cannot remove yourself.
   - Cannot remove the last OWNER.
   - Invalidate their JWT sessions.

### Public Invitation Acceptance

1. **`GET /api/v1/invitations/accept?token=...`** (public)
   - Lookup token hash, validate not expired/canceled/used.
   - Return invitation details: restaurantName, role, inviterName.

2. **`POST /api/v1/invitations/accept`** (public)
   - Body: `{ token, name, password }` (if new user) OR just `{ token }` (if existing user)
   - For new user: create User with the role from invitation, link to restaurantId.
   - For existing user: add User to that restaurantId... 

   **WAIT** — current schema has `User.restaurantId` as a single field. For multi-restaurant membership you'd need a join table. Decision:
   - **Option A (simple):** one user belongs to one restaurant. If the same email is already a user elsewhere, reject the invite with "This email is already used. Please use a different email."
   - **Option B (correct but more work):** create `RestaurantMember` join table with userId + restaurantId + role. Users can belong to multiple restaurants and switch between them.

   Pick Option A for now. Note Option B as a future enhancement.

3. Mark invitation `acceptedAt = now`, return JWT.

### Email Template
`InvitationEmail.tsx`:
- "[Inviter Name] invited you to join [Restaurant Name] on Restaurant Protection"
- Role: STAFF / OWNER
- Big "Accept Invitation" button
- "Expires in 7 days"

### Frontend

1. **`/settings/team` page** (OWNER only)
   - Tab 1: **Members** — table with name, email, role, last login, actions (change role, remove)
   - Tab 2: **Pending Invitations** — table with email, role, sent date, actions (resend, cancel)
   - Top right: **"Invite Member"** button → modal with email + role selector

2. **`/invitations/accept?token=...` page** (public)
   - Shows invitation details
   - If user not logged in: signup form (name + password) pre-filled with invited email
   - If user logged in with same email: "Accept" button
   - If user logged in with different email: "Logout to accept this invitation"
   - On success: redirect to dashboard for that restaurant

3. **Member management UI** — confirm dialogs for role changes and removals.

### Notifications
- Email to inviter when invitation accepted: "X joined your team"
- Email to removed member: "You've been removed from [Restaurant]"
- In-app toast notifications

### Tests
- [ ] OWNER can invite STAFF
- [ ] STAFF cannot invite anyone (403)
- [ ] Cannot invite duplicate email
- [ ] Accepting valid token creates user and links to restaurant
- [ ] Expired token rejected
- [ ] Cannot remove last OWNER
- [ ] Cannot remove yourself
- [ ] Removed user's JWT invalidated immediately

## Done When
- Owners can invite team members via email
- Invited users sign up via link and gain access
- Owners can change roles and remove members
- All actions audit-logged
