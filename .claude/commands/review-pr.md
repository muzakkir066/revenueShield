Review the current PR / branch vs main:
1. `git diff main...HEAD --stat`
2. Read all changed files
3. Check: tenant isolation, error handling, tests, docs, migrations
4. Output review in this format:
   - ✅ What's good
   - ⚠️ Concerns
   - 🔴 Must fix before merge
