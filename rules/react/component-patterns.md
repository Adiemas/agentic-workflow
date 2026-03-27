# React Component Patterns

## Composition over Configuration
```typescript
// Good: composable
<Card>
  <CardHeader>
    <CardTitle>{title}</CardTitle>
  </CardHeader>
  <CardContent>{children}</CardContent>
</Card>

// Avoid: prop-heavy
<Card title={title} headerActions={actions} content={content} />
```

## Data Fetching with TanStack Query
```typescript
function useUser(id: string) {
  return useQuery({
    queryKey: ['user', id],
    queryFn: () => fetchUser(id),
    staleTime: 5 * 60 * 1000,
  });
}
```

## Form Patterns
- Use React Hook Form + Zod for validation
- Validate on blur, not on every keystroke
- Show server errors inline

## Loading/Error/Empty States
Every data component must handle:
1. Loading state (skeleton or spinner)
2. Error state (retry button + message)
3. Empty state (helpful message + action)
4. Success state (the actual content)
