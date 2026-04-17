#!/bin/bash
# Runs after Claude Code edits a file.
# Auto-formats TypeScript/JavaScript files.

FILE="$1"

if [[ -z "$FILE" ]]; then
  exit 0
fi

case "$FILE" in
  *.ts|*.tsx|*.js|*.jsx)
    if [[ "$FILE" == backend/* ]]; then
      cd backend && npx prettier --write "${FILE#backend/}" 2>/dev/null
    elif [[ "$FILE" == frontend/* ]]; then
      cd frontend && npx prettier --write "${FILE#frontend/}" 2>/dev/null
    fi
    ;;
  *.json)
    npx prettier --write "$FILE" 2>/dev/null
    ;;
  *.md)
    # Don't reformat markdown — too many surprises
    ;;
esac

exit 0
