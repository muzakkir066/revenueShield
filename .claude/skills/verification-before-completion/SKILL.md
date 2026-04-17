# Skill — Verification Before Completion

## Core rule
**Never say "done" without evidence.**

"It should work" is not evidence. "The code compiles" is not evidence. "I think it's right" is not evidence.

## What counts as evidence

| Type of change | Evidence required |
|----------------|-------------------|
| New service method | Passing unit test |
| New endpoint | Curl output showing 200 + correct body |
| New UI component | Screenshot / description of what renders |
| New migration | `npx prisma migrate status` clean |
| Bug fix | Test that previously failed now passes |
| Performance improvement | Before/after timing measurements |
| Refactor | All existing tests still pass |

## The done checklist

Before declaring any task complete, run through this:

- [ ] All new code has tests
- [ ] `npm test` — green
- [ ] `npm run test:e2e` — green (if applicable)
- [ ] `npm run lint` — no errors
- [ ] `npm run build` — no errors
- [ ] The task's "Done When" section — every item checked
- [ ] Git diff reviewed with fresh eyes
- [ ] No `console.log`, `TODO`, or `FIXME` left behind
- [ ] No commented-out code
- [ ] No hardcoded values that should be env vars
- [ ] Secrets not committed (`git log -p` the last commit)
- [ ] Changelog updated

## Evidence format

Present completion like this:

```
✅ Task 16 complete.

Evidence:
- Tests: 47 passing (19 new), 0 failing
- Lint: clean
- Manual: curl POST /auth/register → 201 with user + restaurant created
- Manual: curl POST /auth/login → 200 with JWT
- Manual: curl GET /payments with User A's token, ?restaurantId=B → 403

Commits:
- a1b2c3d feat(task16): add User model and Role enum
- e4f5g6h feat(task16): implement JWT auth strategy
- i7j8k9l feat(task16): add tenant isolation to payments
- m1n2o3p test(task16): prove cross-tenant access returns 403
```

## Red flags (don't declare done)

- "I didn't test it but it looks right"
- "The tests are mostly passing"
- "I'll fix the lint errors in the next commit"
- "It works except for this edge case"
- "The CI is failing but I think it's flaky"

All of these mean: **not done.** Go back and finish.
