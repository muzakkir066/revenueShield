# Skill — Multi-Tenant Isolation

## Core rule
**`restaurantId` is ALWAYS from JWT. NEVER from query/body/params** (except SUPER_ADMIN bypass).

## Service pattern
```ts
async list(restaurantId: string, filters: FilterDto) {
  return this.prisma.payment.findMany({
    where: { restaurantId, ...filters }
  });
}
```

## Controller pattern
```ts
@Get()
list(@CurrentUser() user: CurrentUser, @Query() filters: FilterDto) {
  return this.service.list(user.restaurantId, filters);
}
```

## Updates must scope both keys
```ts
await this.prisma.payment.update({
  where: { id, restaurantId },  // BOTH required
  data: { ... }
});
```

## Super admin bypass
Use `resolveRestaurantScope(user, queryRestaurantId)` helper.

## Test requirement
Every new endpoint: test that User A cannot access User B's data.
