# Task 31 — Swagger / OpenAPI Documentation 🔵

## Agent
`backend-engineer`

## Why
Interactive API documentation so you can test endpoints without Postman, frontend devs know the contract, and integrations are easy.

## Prompt
Read `CLAUDE.md`. Execute Step 31.

### Setup
1. Install in `backend/`: `npm install @nestjs/swagger swagger-ui-express`

2. In `main.ts`, configure Swagger BEFORE `app.listen()`:
   ```ts
   import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';

   const config = new DocumentBuilder()
     .setTitle('RevenueShield API')
     .setDescription('Multi-tenant SaaS API for chargeback protection on Square POS')
     .setVersion('1.0')
     .addBearerAuth({ type: 'http', scheme: 'bearer', bearerFormat: 'JWT' }, 'JWT-auth')
     .addTag('auth')
     .addTag('square-oauth')
     .addTag('payments')
     .addTag('disputes')
     .addTag('evidence')
     .addTag('risk-transactions')
     .addTag('reservations')
     .addTag('locations')
     .addTag('analytics')
     .addTag('notifications')
     .addTag('webhooks')
     .addTag('admin')
     .addServer('http://localhost:4000', 'Local dev')
     .addServer('https://api.yourdomain.com', 'Production')
     .build();

   const document = SwaggerModule.createDocument(app, config);

   if (process.env.NODE_ENV !== 'production' || process.env.ENABLE_SWAGGER === 'true') {
     SwaggerModule.setup('docs', app, document, {
       swaggerOptions: { persistAuthorization: true, tagsSorter: 'alpha', operationsSorter: 'alpha' },
       jsonDocumentUrl: 'docs/openapi.json',
     });
   }
   ```

3. Verify `http://localhost:4000/docs` loads.

### Decorate Every Controller
Add to each controller:
```ts
@ApiTags('payments')
@ApiBearerAuth('JWT-auth')   // omit on public endpoints (login, register, webhooks)
@Controller({ path: 'payments', version: '1' })
```

And each method:
```ts
@ApiOperation({ summary: 'List payments', description: '...' })
@ApiResponse({ status: 200, type: PaginatedPaymentsDto })
@ApiResponse({ status: 401, description: 'Unauthorized' })
@ApiQuery({ name: 'page', required: false, type: Number })
```

Cover controllers for: auth, square-oauth, payments, disputes, evidence, risk, reservations, locations, analytics, notifications, webhooks, admin.

### Decorate Every DTO
Add `@ApiProperty()` / `@ApiPropertyOptional()` to every field in every DTO:
```ts
export class CreateReservationDto {
  @ApiProperty({ example: 'John Smith' })
  @IsString()
  customerName: string;

  @ApiProperty({ example: 4, minimum: 1, maximum: 50 })
  @IsInt() @Min(1) @Max(50)
  partySize: number;

  @ApiPropertyOptional({ example: 'Birthday — bring cake' })
  @IsOptional() @IsString()
  notes?: string;
}
```

### Create Explicit Response DTOs
Don't return raw Prisma types. Create `*ResponseDto` classes for every endpoint so the schema shows correctly in Swagger. Include paginated wrapper DTOs.

### Production Protection
Swagger must NOT be public in production unless `ENABLE_SWAGGER=true` is explicitly set. Add `ENABLE_SWAGGER` to `.env.example`.

### Optional: Generate Frontend Types
In `frontend/`:
```bash
npm install -D openapi-typescript
```
Add script: `"generate:api-types": "openapi-typescript http://localhost:4000/docs/openapi.json -o src/lib/api-types.ts"`

## Done When
- `http://localhost:4000/docs` loads with all endpoints grouped by tag.
- Authorize button works with JWT.
- Every DTO shows full schema with examples.
- Swagger disabled in production unless env flag set.
- `GET /docs/openapi.json` returns valid OpenAPI 3 spec.
