# Task 10 — Frontend Setup

## Agent
`frontend-engineer`

## Prompt
Read `CLAUDE.md`. Create Next.js 14 app in frontend/.

Requirements:
1. `npx create-next-app@latest frontend` — TS, App Router, Tailwind, ESLint, src/, @/* alias
2. Install: @tanstack/react-query, axios, react-hook-form, zod, @hookform/resolvers, lucide-react, date-fns
3. Setup Shadcn, add: button, card, table, dialog, input, label, select, badge, tabs, calendar, form, sonner
4. src/lib/api.ts with Axios + NEXT_PUBLIC_API_URL
5. src/lib/query-client.tsx with QueryClientProvider
6. Pages (placeholders): /login, /dashboard, /disputes, /payments, /risk-transactions, /reservations
7. AppShell with sidebar nav
8. .env.local: NEXT_PUBLIC_API_URL=http://localhost:4000

## Done When
- npm run dev works on 3000, sidebar navigates between all 6 pages
