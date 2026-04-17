# Task 17 — Square OAuth 🔴

## Agent
`backend-engineer`

## Why
Currently you have ONE hardcoded `SQUARE_ACCESS_TOKEN`. To onboard real restaurants, each must connect their own Square account via OAuth.

## Prompt
Read `CLAUDE.md`. Execute Step 17.

### Square Developer Setup (do manually first)
1. Go to Square Developer Dashboard.
2. Create an app.
3. Set OAuth redirect URL: `https://YOUR_API/api/v1/square/oauth/callback` (use ngrok for local).
4. Note `SQUARE_APP_ID` and `SQUARE_APP_SECRET`.
5. Required scopes: `MERCHANT_PROFILE_READ`, `PAYMENTS_READ`, `ORDERS_READ`, `CUSTOMERS_READ`, `DISPUTES_READ`, `DISPUTES_WRITE`.

### Schema Changes
Add `SquareConnection` model:
- id, restaurantId (fk, unique)
- merchantId
- accessToken (encrypted at rest)
- refreshToken (encrypted)
- expiresAt
- scopes (String[])
- createdAt, updatedAt

Run migration `square-oauth`.

### Token Encryption
- Add `ENCRYPTION_KEY` env var (32 bytes).
- Create `CryptoService` with `encrypt(plaintext)` / `decrypt(ciphertext)` using AES-256-GCM.
- Store all access/refresh tokens encrypted.

### OAuth Flow
1. `GET /api/v1/square/oauth/authorize` (auth required) → builds Square authorize URL with `state` = signed JWT containing `restaurantId`, redirects user.
2. `GET /api/v1/square/oauth/callback?code=&state=`:
   - Verify `state` JWT.
   - Exchange `code` for tokens via Square OAuth `obtainToken` endpoint.
   - Encrypt and upsert `SquareConnection` for the restaurant.
   - Redirect to frontend `/dashboard?connected=true`.
3. `POST /api/v1/square/oauth/disconnect` → revokes token via Square, deletes connection.
4. `GET /api/v1/square/oauth/status` → returns `{ connected: boolean, merchantId }`.

### Refresh Token Job
- Background job runs daily: find connections where `expiresAt < now + 7 days`, refresh token, update DB.

### Refactor SquareService (CRITICAL)
- `SquareService` methods must now take `restaurantId` and load that restaurant's token from `SquareConnection` (decrypt before use).
- Remove the hardcoded `SQUARE_ACCESS_TOKEN` env var path. Keep it only as a sandbox fallback for tests.

## Done When
- A restaurant owner clicks "Connect Square" → completes OAuth → tokens stored encrypted.
- All Square API calls use the per-restaurant token.
- Refresh job tested.
