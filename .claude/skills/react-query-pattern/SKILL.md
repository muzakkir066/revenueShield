# Skill — React Query Pattern

## Query hook
```ts
export function usePayments(filters) {
  return useQuery({
    queryKey: ['payments', filters],
    queryFn: () => api.get('/payments', { params: filters }).then(r => r.data),
    placeholderData: (prev) => prev,
  });
}
```

## Mutation hook
```ts
export function useCreatePayment() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (data) => api.post('/payments', data),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['payments'] });
      toast.success('Created');
    },
    onError: (err) => toast.error(getErrorMessage(err)),
  });
}
```

## Page usage
```tsx
const { data, isLoading, error } = usePayments(filters);
if (isLoading) return <Skeleton />;
if (error) return <ErrorState />;
if (!data?.data.length) return <EmptyState />;
return <DataTable data={data.data} meta={data.meta} />;
```

## Rules
- Keys include all filters
- `placeholderData: (prev) => prev` for smooth pagination
- Invalidate related keys on mutation
- Handle loading/error/empty everywhere
