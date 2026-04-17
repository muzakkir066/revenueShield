# Task 37 — Legal Pages 🟡

## Agent
`frontend-engineer`

## Why
Required by Stripe, by law (GDPR/CCPA), and by your customers' procurement teams. No legal pages = no enterprise sales.

## Prompt
Read `CLAUDE.md`. Execute Step 37.

### Generate Templates
Use one of these services to generate baseline documents:
- **Termly** (free tier) — termly.io
- **iubenda** — iubenda.com
- **GetTerms** — getterms.io

Generate:
1. Privacy Policy
2. Terms of Service
3. Cookie Policy
4. Data Processing Agreement (DPA) — for B2B/enterprise
5. Acceptable Use Policy

**Important:** these are templates only. **Have a real lawyer review them** before going live, especially if selling in EU or California. Cost: ~$300–800 for a SaaS lawyer review.

### Frontend Pages

Create in `frontend/src/app/(legal)/`:
- `/privacy/page.tsx`
- `/terms/page.tsx`
- `/cookies/page.tsx`
- `/dpa/page.tsx`
- `/acceptable-use/page.tsx`

Each page:
- Long-form markdown content (use `react-markdown` to render from `.md` files)
- Last updated date prominently shown
- Table of contents on the side (sticky)
- Print-friendly CSS
- Public — no auth required

Store actual content in `frontend/src/content/legal/*.md` so non-developers can edit later.

### Footer
Add a global footer with links:
- Privacy Policy
- Terms of Service
- Cookie Policy
- Contact
- Status (link to status page)

### Cookie Consent Banner
Install: `npm install vanilla-cookieconsent` or build a simple one.

Banner appears on first visit:
- "We use cookies to improve your experience"
- "Accept all" / "Reject non-essential" / "Customize"
- Categories: Strictly Necessary (always on), Analytics, Marketing
- Stores choice in cookie + localStorage
- Don't load analytics/marketing scripts unless accepted

### Registration Update
On signup form, add required checkbox:
> ☐ I agree to the [Terms of Service](/terms) and [Privacy Policy](/privacy)

Submit button disabled until checked. Store `acceptedTermsAt` timestamp on User.

### GDPR Endpoints (preview — full implementation in Task 38)
- Add link in user settings: "Download my data" and "Delete my account"
- These point to Task 38 implementation

### Tests
- [ ] All 5 legal pages load publicly
- [ ] Cookie banner shown on first visit, hidden after choice
- [ ] Registration blocked without ToS acceptance
- [ ] `acceptedTermsAt` saved on user

## Done When
- All legal pages live and linked from footer
- Cookie banner functional
- Registration enforces ToS acceptance
- A lawyer has reviewed the documents (mark as TODO if not yet — but do it before launch)
