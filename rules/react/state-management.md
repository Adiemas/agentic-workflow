# State Management Patterns

## State Location Decision Tree
1. Used by one component? → `useState`
2. Derived from props/other state? → computed value (no state)
3. Shared between siblings? → lift to parent
4. Shared across distant components? → Context or TanStack Query
5. Server state? → TanStack Query (not local state)
6. Complex client state? → Zustand (not Redux)

## Server State (TanStack Query)
- All API data should use TanStack Query
- Configure staleTime per data type
- Use `useMutation` for write operations
- Invalidate queries after mutations

## Avoid
- Global state for server data (use TanStack Query)
- Prop drilling more than 2 levels (use Context)
- Redux for simple apps (use Zustand if needed)
- Storing derived data in state
