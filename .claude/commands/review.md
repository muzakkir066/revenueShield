Run the `qa-engineer` agent on files changed in the last commit (`git diff HEAD~1`).

Check for:
- No `any` types in TypeScript
- Proper error handling with typed HttpException
- Tenant isolation (restaurantId from JWT, never query)
- No secrets in code
- DTOs validated with class-validator
- Tests exist for new logic

Report findings and fix issues.
