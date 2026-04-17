# Task 40 — CI/CD Pipeline 🟡

## Agent
`devops-engineer`

## Why
Right now you push to GitHub and pray. CI/CD ensures broken code never reaches production, and deployments are one-click.

## Prompt
Read `CLAUDE.md`. Execute Step 40.

### GitHub Actions Workflows

Create `.github/workflows/` directory with these files:

### 1. `backend-ci.yml` — runs on every push to backend
```yaml
name: Backend CI
on:
  push:
    paths: ['backend/**']
  pull_request:
    paths: ['backend/**']

jobs:
  test:
    runs-on: ubuntu-latest
    services:
      postgres:
        image: postgres:16
        env:
          POSTGRES_PASSWORD: test
          POSTGRES_DB: test
        ports: ['5432:5432']
        options: --health-cmd pg_isready --health-interval 10s
      redis:
        image: redis:7
        ports: ['6379:6379']
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'npm'
          cache-dependency-path: backend/package-lock.json
      - run: cd backend && npm ci
      - run: cd backend && npx prisma generate
      - run: cd backend && npx prisma migrate deploy
        env:
          DATABASE_URL: postgresql://postgres:test@localhost:5432/test
      - run: cd backend && npm run lint
      - run: cd backend && npm run test
      - run: cd backend && npm run test:e2e
        env:
          DATABASE_URL: postgresql://postgres:test@localhost:5432/test
          REDIS_URL: redis://localhost:6379
          JWT_SECRET: test-secret-do-not-use
          ENCRYPTION_KEY: 0000000000000000000000000000000000000000000000000000000000000000
      - run: cd backend && npm run build
```

### 2. `frontend-ci.yml`
```yaml
name: Frontend CI
on:
  push:
    paths: ['frontend/**']
  pull_request:
    paths: ['frontend/**']

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'npm'
          cache-dependency-path: frontend/package-lock.json
      - run: cd frontend && npm ci
      - run: cd frontend && npm run lint
      - run: cd frontend && npm run type-check
      - run: cd frontend && npm run test
      - run: cd frontend && npm run build
        env:
          NEXT_PUBLIC_API_URL: http://localhost:4000/api/v1
```

### 3. `migration-check.yml` — prevents destructive schema changes
```yaml
name: Migration Safety Check
on:
  pull_request:
    paths: ['backend/prisma/migrations/**']
jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Check for destructive operations
        run: |
          if grep -rE "DROP TABLE|DROP COLUMN|ALTER COLUMN.*TYPE" backend/prisma/migrations/; then
            echo "::warning::Destructive migration detected. Manual review required."
            exit 1
          fi
```

### 4. `deploy-staging.yml` — auto-deploy staging branch
```yaml
name: Deploy Staging
on:
  push:
    branches: [staging]
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Deploy to Railway (staging)
        run: |
          npm install -g @railway/cli
          railway up --service api-staging
        env:
          RAILWAY_TOKEN: ${{ secrets.RAILWAY_TOKEN_STAGING }}
```

### 5. `deploy-production.yml` — manual approval required
```yaml
name: Deploy Production
on:
  workflow_dispatch:  # manual trigger only
  push:
    branches: [main]
    paths: ['backend/**', 'frontend/**']

jobs:
  deploy:
    runs-on: ubuntu-latest
    environment: production  # GitHub environment with required reviewers
    steps:
      - uses: actions/checkout@v4
      - name: Deploy backend
        run: |
          npm install -g @railway/cli
          railway up --service api
        env:
          RAILWAY_TOKEN: ${{ secrets.RAILWAY_TOKEN_PROD }}
      - name: Deploy frontend
        run: |
          npm install -g vercel
          vercel --prod --token=${{ secrets.VERCEL_TOKEN }}
      - name: Notify Slack/Discord
        run: |
          curl -X POST ${{ secrets.WEBHOOK_URL }} -d '{"text":"Production deployed: ${{ github.sha }}"}'
```

### Branch Protection
In GitHub repo settings → Branches → main:
- Require pull request before merging
- Require approvals: 1 (or 0 if solo)
- Require status checks to pass: backend-ci, frontend-ci
- Require branches to be up to date
- Do not allow bypassing
- Require linear history

### Environments
GitHub repo settings → Environments:
- `staging` — auto-deploy, no approval
- `production` — required reviewers (yourself), wait timer 5 min

### Secrets to Add
GitHub repo settings → Secrets and variables → Actions:
- `RAILWAY_TOKEN_STAGING`
- `RAILWAY_TOKEN_PROD`
- `VERCEL_TOKEN`
- `WEBHOOK_URL` (Slack/Discord notification)

### Staging Environment Setup
1. Create separate Railway services: `api-staging`, `worker-staging`
2. Create separate Supabase project for staging
3. Create separate Vercel project pointing to `staging` branch
4. Use Stripe test mode keys in staging
5. Use Square sandbox in staging

### Rollback Plan
Document in `RUNBOOK.md`:
- How to roll back Railway: `railway rollback` or redeploy previous commit
- How to roll back Vercel: instant rollback button in dashboard
- How to roll back DB migration: down migration script + `prisma migrate resolve`

### Tests
- [ ] PR with failing test → CI red, merge blocked
- [ ] Push to staging → deploys to staging environment
- [ ] Merge to main → triggers production deploy with approval gate
- [ ] Migration with DROP TABLE → safety check fails

## Done When
- Every PR runs full test suite
- Merging to main requires green CI + approval
- Staging environment auto-deploys
- Production deploys are gated and notified
- Rollback procedure tested
