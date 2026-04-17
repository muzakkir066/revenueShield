Deploy to staging:
1. Run `/test` first — abort if any test fails
2. Run `/fix-lint`
3. Ensure working directory clean (`git status`)
4. Push to `staging` branch → GitHub Actions deploys
5. Poll staging health endpoint for 2 min until 200
6. Report staging URLs
