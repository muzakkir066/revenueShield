Invoke the `debugger` agent with the systematic-debugging skill.

Process:
1. REPRODUCE — ask me for exact reproduction steps if not provided
2. ISOLATE — narrow to smallest failing case
3. ROOT CAUSE — ask "why" 3-5 times, find the actual cause, not just the symptom
4. FIX — write a test that reproduces the bug, fix the root cause, confirm test passes

Report in format:
BUG: <one-line>
REPRODUCE: <steps>
ROOT CAUSE: <actual reason>
FIX: <what changed>
TEST: <new test added>

Do NOT guess. Do NOT "try things." Do NOT clear caches randomly.
