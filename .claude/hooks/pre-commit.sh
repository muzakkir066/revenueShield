#!/bin/bash
# Runs before Claude Code commits.
# Blocks commits with obvious issues.

set -e

# Check for .env being committed
if git diff --cached --name-only | grep -E '^\.env$|^\.env\.' | grep -v '\.env\.example$'; then
  echo "❌ BLOCKED: You're trying to commit a .env file. That's a secret leak."
  exit 1
fi

# Check for common secret patterns in staged diff
if git diff --cached | grep -E 'sk_live_|sk_test_|SQUARE_ACCESS_TOKEN=[A-Z]|JWT_SECRET=[a-zA-Z0-9]'; then
  echo "❌ BLOCKED: Possible secret in diff. Review carefully."
  exit 1
fi

# Check for console.log in backend code
if git diff --cached --name-only | grep -E '^backend/.*\.(ts|tsx)$' | xargs -I {} git diff --cached {} 2>/dev/null | grep -E '^\+.*console\.log'; then
  echo "⚠️  WARNING: console.log found in backend diff. Use Pino logger instead."
  echo "    Continue anyway? (y/N)"
  read -r answer
  [[ "$answer" =~ ^[Yy]$ ]] || exit 1
fi

# Check for TODO/FIXME without issue number
if git diff --cached | grep -E '^\+.*\b(TODO|FIXME)\b' | grep -v '#[0-9]'; then
  echo "⚠️  WARNING: TODO/FIXME without issue number. Consider: '// TODO(#123): ...'"
fi

exit 0
