# AGENTS.md — Agent Routing Rules

This file tells Claude Code which agent to invoke automatically based on context.

## Automatic Routing

| If the user says / file changes | Invoke this agent |
|--------------------------------|-------------------|
| Creating/editing `backend/src/**/*.ts` | `backend-engineer` |
| Creating/editing `frontend/src/**/*.tsx` | `frontend-engineer` |
| Editing `backend/prisma/schema.prisma` | `database-engineer` |
| Editing `backend/prisma/migrations/**` | `database-engineer` |
| Running `/review`, `/test`, writing tests | `qa-engineer` |
| Editing `.github/workflows/**` | `devops-engineer` |
| Editing deployment configs, env setup | `devops-engineer` |
| "Debug this / why isn't X working" | `debugger` |
| "Plan feature X" / "design X" | `brainstormer` |

## Workflow Triggers (Superpowers-style)

These phases auto-activate:

### Phase 1 — Brainstorming (before coding)
**Trigger:** User starts a new task or says "help me plan / design / build X"

**Behavior:**
- Don't write code yet
- Ask clarifying questions
- Explore alternatives
- Surface trade-offs
- Present design in chunks for review
- Get explicit "go ahead" before proceeding

### Phase 2 — Planning (after brainstorming)
**Trigger:** Brainstorming concluded with approved design

**Behavior:**
- Write implementation plan to `.claude/plans/<task-name>.md`
- Break into 2-5 min steps
- Each step has: exact files, code, verification
- Show the plan, wait for approval

### Phase 3 — TDD implementation
**Trigger:** Plan approved, time to build

**Behavior:**
- Write failing test first
- Run test, confirm it fails
- Write minimum code to pass
- Run test, confirm green
- Refactor, stay green
- Commit per step

### Phase 4 — Self-review
**Trigger:** Implementation complete

**Behavior:**
- Re-read the diff
- Check against task's "Done When" criteria
- Run `/test` and `/fix-lint`
- Report findings
- Fix issues before declaring done

### Phase 5 — Verification
**Trigger:** Self-review passed

**Behavior:**
- Show evidence: test output, curl output, logs
- Don't say "it works" — prove it

## Multi-Agent Orchestration

For complex tasks, multiple agents work in sequence:

**Example — "Add a new reservation export endpoint":**
1. `brainstormer` — clarify scope
2. `backend-engineer` — write controller + service
3. `database-engineer` — add index if needed
4. `qa-engineer` — write tests
5. `backend-engineer` — make tests pass
6. `qa-engineer` — final review

**Example — "Investigate slow analytics query":**
1. `debugger` — reproduce + profile
2. `database-engineer` — propose index or query rewrite
3. `qa-engineer` — verify fix with load test
4. `devops-engineer` — monitor in production

## Agent Handoff Protocol

When handing off between agents, include:
- What was done
- What's left
- Known issues / decisions made
- Next agent's starting context

Example: "Backend-engineer built the endpoint. QA-engineer: please add tests for (a) tenant isolation, (b) invalid inputs, (c) empty results."
