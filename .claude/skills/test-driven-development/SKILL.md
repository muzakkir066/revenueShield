# Skill — Test-Driven Development

## When to use
**Every time you write production code.** No exceptions.

## The RED-GREEN-REFACTOR cycle

### 🔴 RED — Write a failing test
1. Pick the smallest behavior to implement next
2. Write a test that specifies that behavior
3. Run the test
4. **Confirm it fails** for the right reason (not a typo)

### 🟢 GREEN — Make it pass
1. Write the **minimum** code to make the test pass
2. Hard-coding is fine at this stage
3. Run the test
4. Confirm it passes
5. Confirm all other tests still pass

### 🔵 REFACTOR — Clean up
1. Improve structure, names, duplication
2. Tests stay green the whole time
3. Commit after green

### 🔁 Repeat for next behavior

## Rules

- **No production code without a failing test first.**
- **Write the simplest test that could fail.** Don't over-engineer the test.
- **One behavior per test.** Name it: `it('rejects login when password is wrong')`.
- **Delete code written before tests.** Start over with TDD.
- **If a bug slips through, add a test that would have caught it.**

## Test Types

| Type | What it tests | When to use |
|------|---------------|-------------|
| Unit | Single function/class in isolation | Business logic, services |
| Integration | Multiple units together with mocks | Service + repository |
| E2E | Full HTTP request through real stack | Controller endpoints |

## Examples

### Unit test (NestJS service)
```ts
describe('RiskDetectionService', () => {
  it('returns +30 when payment amount > $200', () => {
    const service = new RiskDetectionService();
    const score = service.scoreAmount(25000); // $250
    expect(score).toBe(30);
  });
});
```

### E2E test (controller)
```ts
it('POST /reservations rejects past dates', async () => {
  const res = await request(app)
    .post('/api/v1/reservations')
    .set('Authorization', `Bearer ${token}`)
    .send({ reservationTime: '2020-01-01T00:00:00Z', partySize: 2, customerName: 'Test' });
  expect(res.status).toBe(400);
  expect(res.body.message).toContain('future');
});
```

## Anti-patterns

❌ Writing all the code, then writing tests after
❌ Testing implementation details (what functions are called)
❌ Tests that depend on each other (shared state)
❌ Snapshot-only tests without real assertions
❌ `expect(true).toBe(true)` placeholder tests
❌ Testing third-party code (Prisma works, don't test it)

## How to recover if you already wrote code without tests

1. Delete the code you wrote
2. Start with a failing test
3. Rebuild

This feels wasteful but the code you wrote without tests has unknown bugs — you can't know it works without tests. Starting over is faster than chasing ghosts.
