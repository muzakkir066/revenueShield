# Skill — Testing Square Webhooks Locally

## Expose local server
```bash
ngrok http 4000
# or: cloudflared tunnel --url http://localhost:4000
```
Paste HTTPS URL into Square webhook subscription.

## Simulate webhook with signature
```bash
URL="http://localhost:4000/api/v1/webhooks/square"
BODY=$(cat fixture.json)
SIG=$(node -e "
  const c=require('crypto');
  const k=process.env.SQUARE_WEBHOOK_SIGNATURE_KEY;
  console.log(c.createHmac('sha256',k).update('$URL'+process.argv[1]).digest('base64'));
" "$BODY")
curl -X POST "$URL" \
  -H "Content-Type: application/json" \
  -H "x-square-hmacsha256-signature: $SIG" \
  -d "$BODY"
```

## Test checklist
- Valid signature → 200 + row inserted
- Wrong signature → 401
- Same payload twice → only 1 row (idempotent)
- Store fixtures in `backend/test/fixtures/webhooks/*.json`
