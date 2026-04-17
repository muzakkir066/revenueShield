# Skill — Systematic Debugging

## When to use
Something is broken. Before you touch any code.

## The 4 phases

### 1. REPRODUCE
Get the exact steps to make it fail on demand. If you can't reproduce it, you're guessing — stop.

- Capture: error message, stack trace, inputs, environment
- Screenshot if UI
- Curl command if API
- Confirm it fails every time, not just once

### 2. ISOLATE
Narrow to the smallest failing case.

- If it used to work: `git bisect` to find the breaking commit
- Reduce inputs: can you make it fail with simpler data?
- Remove variables: does it fail without auth? Without other services?

### 3. ROOT CAUSE
Ask "why" 3-5 times. The first cause you find is rarely the root.

Example:
- "The endpoint returns 500." → why?
- "Because the service threw." → why?
- "Because `user.restaurantId` is null." → why?
- "Because the JWT didn't have it." → why?
- "Because the OAuth callback didn't store it." → **root cause**

### 4. FIX + VERIFY
- Write a test that reproduces the bug (it should fail on current main)
- Fix the root cause
- Confirm the test now passes
- Run ALL tests — confirm nothing else broke
- Commit with message: `fix: <root cause> (not: fix endpoint 500)`

## Anti-patterns

❌ "Let me try adding a null check here"
❌ "Let me rewrite this function"
❌ Clearing caches / restarting without understanding why
❌ Adding try/catch to hide the error
❌ "It works now" without knowing why

## Report format

```
BUG: <one-line>
REPRODUCE: <steps>
ROOT CAUSE: <actual reason, not symptom>
FIX: <commit SHA + what changed>
TEST: <new test that would have caught this>
```

## Common bug patterns in RevenueShield

| Symptom | Likely root cause |
|---------|-------------------|
| Duplicate dispute rows | Missing idempotency in webhook handler |
| "User not found" with valid token | JWT has old restaurantId after user moved |
| Analytics shows wrong totals | Missing `deletedAt = null` filter |
| Webhook signature fails | Using wrong signing key (sandbox vs prod) |
| Payment sync returns empty | Square token expired, needs refresh |
| Frontend redirects to login loop | Cookie domain mismatch between api/app |
| Slow analytics queries | Missing composite index |
| "Cannot read property of undefined" | Prisma include not set on query |
