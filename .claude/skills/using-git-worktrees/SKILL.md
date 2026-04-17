# Skill — Using Git Worktrees for Parallel Development

## When to use
- Risky refactor that might break main for a while
- Experimental feature you're not sure will land
- Working on task B while task A's PR awaits review
- Testing a potential fix without disturbing your current work

## Setup

```bash
# From your main repo
git worktree add ../revenueshield-task-16 feat/task-16-auth

# Now you have a second working copy at ../revenueshield-task-16
cd ../revenueshield-task-16
# New branch, fresh install
npm install
cd backend && npx prisma generate && cd ..
```

## Working in a worktree

```bash
cd ../revenueshield-task-16

# Do your work — write tests, implement, commit
git add .
git commit -m "feat(task16): ..."
git push -u origin feat/task-16-auth
```

Main repo is untouched. You can keep working on other tasks there.

## Merging back

```bash
cd <main-repo>
git checkout main
git merge feat/task-16-auth
# or use PR on GitHub
```

## Cleanup

```bash
git worktree remove ../revenueshield-task-16
git branch -d feat/task-16-auth
```

## Rules

- **One task per worktree.** Don't cross-contaminate.
- **Don't share the `node_modules`** — each worktree installs its own
- **Each worktree gets its own `.env`** (copy from `.env.example`, not from main)
- **Don't share DB** in development — use `DATABASE_URL` per worktree if data would conflict
- **Delete the worktree when done** — they accumulate fast

## When NOT to use

- Tiny changes (just use a branch in the main repo)
- When you only have one task at a time
- When switching context is cheap

## Why use it

- Main repo stays in a known-good state
- Tests in main don't break because of unfinished work
- Reviewers can check out the worktree to test
- You can truly work on multiple tasks in parallel
