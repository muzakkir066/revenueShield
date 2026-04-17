# Skill — Requesting Code Review

## When to use
After finishing a task, before declaring it done.

## Self-review first

Before asking for review, review your own diff:

1. `git diff` the changes
2. Read every line as if you didn't write it
3. Ask: "Would a senior engineer approve this?"

## Review checklist

Copy this into your review request:

```markdown
## Self-review — Task XX

### Scope
- [ ] Changes match the task's "Done When" criteria
- [ ] No scope creep (extra features not in the task)
- [ ] No refactors unrelated to the task

### Tests
- [ ] Every new behavior has a test
- [ ] Tests actually exercise the new code (not just run without errors)
- [ ] Edge cases covered
- [ ] Tenant isolation tested (if multi-tenant change)

### Code quality
- [ ] No `any` types
- [ ] No `console.log` left behind
- [ ] No commented-out code
- [ ] No TODO / FIXME
- [ ] Errors handled with typed HttpException
- [ ] Input validated with class-validator / zod

### Security
- [ ] `restaurantId` from JWT, not query params
- [ ] Secrets not logged
- [ ] Passwords hashed with bcrypt
- [ ] Webhooks verify signatures

### Performance
- [ ] No N+1 queries (check Prisma includes)
- [ ] New DB columns have indexes if used in WHERE clauses
- [ ] Long operations go through BullMQ

### Docs
- [ ] Swagger annotations added
- [ ] CHANGELOG.md updated
- [ ] README updated if setup changed
```

## How to respond to review feedback

Feedback comes in 3 severities:

**🔴 Critical** — blocks merge. Fix now.
- Security bugs
- Tenant isolation leaks
- Test failures
- Data corruption risks

**🟡 Important** — fix before merging, but not blocking discussion.
- Missing tests
- Performance concerns
- Code smells

**🟢 Nit** — optional, style preference.
- Variable naming
- Comment wording
- Alternative approaches

For each comment:
1. Understand what's being asked
2. Push back if you disagree (with reason)
3. If fixing: make the change + reply "fixed in <commit>"
4. If deferring: create a follow-up issue + reply "tracked in #123"

## Never

- ❌ Merge without resolving all 🔴 comments
- ❌ Dismiss feedback without explanation
- ❌ "I'll fix it later" without creating an issue
- ❌ Merge your own PR without another pair of eyes (or for solo, without a cooling-off period)
