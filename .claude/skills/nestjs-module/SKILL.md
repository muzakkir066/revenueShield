# Skill — New NestJS Module

## When to use
Creating any new feature module.

## Structure
```
src/<feature>/
├── <feature>.module.ts
├── <feature>.controller.ts
├── <feature>.service.ts
├── dto/create-<feature>.dto.ts
├── dto/update-<feature>.dto.ts
└── <feature>.service.spec.ts
```

## Controller template
```ts
@ApiTags('<feature>')
@ApiBearerAuth('JWT-auth')
@Controller({ path: '<feature>', version: '1' })
export class FeatureController {
  constructor(private service: FeatureService) {}

  @Post()
  @ApiOperation({ summary: 'Create' })
  create(@CurrentUser() user: CurrentUser, @Body() dto: CreateFeatureDto) {
    return this.service.create(user.restaurantId, dto);
  }
}
```

## Rules
- Inject `@CurrentUser()` for tenant filter
- Never accept `restaurantId` from body/query (use JWT)
- DTOs use `class-validator` decorators
- List methods return `{ data, meta }` from PaginationDto
- Register module in `app.module.ts`
