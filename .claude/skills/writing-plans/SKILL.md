# Skill — Writing Implementation Plans

## When to use
After brainstorming is done and the design is approved. Before writing any code.

## Plan format

Every plan is a markdown file in `.claude/plans/<task-slug>.md`:

```markdown
# Plan: <task name>

## Goal
(1-2 sentences — what the user will experience when done)

## Context
(links to task file, design doc, related PRs)

## Steps

### Step 1 — <2-5 min action>
**Files**: `backend/src/foo/foo.service.ts`
**Change**: Add method `bar()` that does X.
**Test first**: `foo.service.spec.ts` — `it('bar returns Y when Z')`
**Verify**: `npm test -- foo.service.spec` → green

### Step 2 — ...
...

## Done When
- [ ] All tests pass
- [ ] Endpoint responds with 200
- [ ] Schema migration applied cleanly
- [ ] No lint errors
```

## Rules

- **Each step is 2-5 minutes of work.** If bigger, split it.
- **Every step has a test first.** TDD applies.
- **Every step has a verification.** "Run X, expect Y."
- **File paths are exact.** No "somewhere in the backend."
- **Steps are independent.** Completing step 3 doesn't require step 4 to be done.

## Why bite-sized steps?

1. You (or Claude) can be interrupted and come back without losing context
2. Each step = one commit = easy to revert
3. Junior engineers (or freshly-spawned subagents) can execute one step without needing full project context
4. Bugs are isolated to a single 3-minute change

## Example plan

```markdown
# Plan: Add dispute reason analytics endpoint

## Goal
Owners can see which dispute reasons cost them the most money.

## Steps

### Step 1 — Add repository method
**Files**: `backend/src/analytics/analytics.repository.ts`
**Change**: Add `groupByDisputeReason(restaurantId, from, to)` returning `{reason, count, totalAmount}[]`.
**Test first**: `analytics.repository.spec.ts` with seeded disputes
**Verify**: `npm test -- analytics.repository`

### Step 2 — Add service method
**Files**: `backend/src/analytics/analytics.service.ts`
**Change**: Add `getTopDisputeReasons(filter)` calling repository and formatting.
**Test first**: service spec
**Verify**: `npm test -- analytics.service`

### Step 3 — Add endpoint
**Files**: `backend/src/analytics/analytics.controller.ts`
**Change**: Add `GET /analytics/dispute-reasons` with @CurrentUser decorator.
**Test first**: e2e test with auth
**Verify**: `npm run test:e2e -- analytics`

### Step 4 — Document in Swagger
**Files**: controller annotations
**Change**: Add @ApiOperation, @ApiResponse, response DTO.
**Verify**: Visit `/docs`, see new endpoint.

## Done When
- [ ] 3 levels of tests pass (unit repo, unit service, e2e)
- [ ] Endpoint visible in Swagger
- [ ] Response matches spec
```
