# React Project Structure and Anti-Patterns

## Feature-Based Folder Structure

Organize code by feature, not by file type. Each feature is a self-contained module
with its own types, API layer, hooks, components, pages, and tests.

```
src/
  app/                          # App shell and routing
    layout.tsx                  # Root layout (sidebar + content area)
    routes.tsx                  # Route definitions
    providers.tsx               # QueryClientProvider, ThemeProvider, AuthProvider

  components/                   # Shared UI components (not feature-specific)
    ui/                         # shadcn/ui primitives (Button, Card, Input, etc.)
    layout/
      AppShell.tsx              # Sidebar + header + content area wrapper
      Sidebar.tsx               # Navigation sidebar
      Header.tsx                # Top bar with user menu, breadcrumbs
      PageHeader.tsx            # Page title + description + action buttons
    feedback/
      ErrorBoundary.tsx         # Catch unexpected render errors
      ErrorState.tsx            # "Something went wrong" with retry button
      EmptyState.tsx            # "No items found" with create action
      LoadingState.tsx          # Full-page spinner
      NotFoundState.tsx         # 404 page
    data/
      DataTable.tsx             # Generic reusable data table wrapper (if needed)

  features/                     # One folder per feature
    users/
      types.ts                  # Zod schemas + TypeScript types
      api.ts                    # API functions
      hooks.ts                  # TanStack Query hooks
      components/
        UserTable.tsx
        UserForm.tsx
        UserDetail.tsx
      pages/
        UserListPage.tsx
        UserDetailPage.tsx
        UserCreatePage.tsx
        UserEditPage.tsx
      __tests__/
        UserTable.test.tsx
        UserForm.test.tsx
        hooks.test.tsx

    orders/
      types.ts
      api.ts
      hooks.ts
      components/
      pages/
      __tests__/

    dashboard/
      components/
        StatCard.tsx
        RecentActivity.tsx
        SummaryChart.tsx
      pages/
        DashboardPage.tsx
      hooks.ts

  lib/                          # Shared utilities (not React components)
    api-client.ts               # Base fetch wrapper
    api-types.ts                # Shared API error/response types
    auth.ts                     # Auth helpers (getToken, useAuth hook)
    constants.ts                # App-wide constants
    date.ts                     # Date formatting utilities
    env.ts                      # Environment variable validation
    url.ts                      # URL/query param utilities
```

## Naming Conventions Summary

| Item | Convention | Example |
|------|-----------|---------|
| Feature folder | lowercase plural | `features/users/` |
| Component file | PascalCase | `UserTable.tsx` |
| Page file | PascalCase + `Page` suffix | `UserListPage.tsx` |
| Hook file | camelCase | `hooks.ts` or `useUsers.ts` |
| Type file | camelCase | `types.ts` |
| API file | camelCase | `api.ts` |
| Test file | match source + `.test.tsx` | `UserTable.test.tsx` |
| Utility file | camelCase | `formatDate.ts` |
| Shared component folder | camelCase category | `components/feedback/` |
| Environment variable | SCREAMING_SNAKE + prefix | `VITE_API_BASE_URL` |

## Route Structure Conventions

### URL Patterns
```
/                           # Dashboard / home
/{entities}                 # List page        (e.g., /users)
/{entities}/new             # Create page       (e.g., /users/new)
/{entities}/:id             # Detail page       (e.g., /users/abc-123)
/{entities}/:id/edit        # Edit page         (e.g., /users/abc-123/edit)
/settings                   # Settings page
/settings/{section}         # Settings sub-page (e.g., /settings/notifications)
```

### Route Definition Pattern
```typescript
// app/routes.tsx
const routes = [
  { path: '/', element: <DashboardPage /> },
  { path: '/users', element: <UserListPage /> },
  { path: '/users/new', element: <UserCreatePage /> },
  { path: '/users/:id', element: <UserDetailPage /> },
  { path: '/users/:id/edit', element: <UserEditPage /> },
];
```

### Rules
1. Use lowercase plural nouns for entity routes (`/users`, not `/user`)
2. Use `/new` for create routes (not `/create` or `/add`)
3. Use `/:id/edit` for edit routes (not `/edit/:id`)
4. Keep routes flat -- avoid deeply nested routes beyond 3 segments
5. Use query parameters for list filtering (`/users?status=active&page=2`)
6. Use hash fragments for in-page sections (`/settings#notifications`)

## Environment Variable Handling

```typescript
// lib/env.ts -- validate at startup, import this instead of using import.meta.env directly

import { z } from 'zod';

const envSchema = z.object({
  VITE_API_BASE_URL: z.string().url('VITE_API_BASE_URL must be a valid URL'),
  VITE_AUTH_DOMAIN: z.string().min(1, 'VITE_AUTH_DOMAIN is required'),
  VITE_AUTH_CLIENT_ID: z.string().min(1, 'VITE_AUTH_CLIENT_ID is required'),
  // Optional vars with defaults
  VITE_LOG_LEVEL: z.enum(['debug', 'info', 'warn', 'error']).default('info'),
});

function validateEnv() {
  const result = envSchema.safeParse(import.meta.env);
  if (!result.success) {
    const missing = result.error.issues.map((i) => `  ${i.path.join('.')}: ${i.message}`);
    throw new Error(`Missing or invalid environment variables:\n${missing.join('\n')}`);
  }
  return result.data;
}

export const env = validateEnv();
```

### Rules
1. Always validate env vars at app startup with Zod -- fail fast
2. Never access `import.meta.env` or `process.env` directly in components
3. Import from `lib/env.ts` instead
4. Keep `.env.example` in git with placeholder values
5. Never commit `.env` files with real values
6. Use `VITE_` prefix for client-exposed vars (Vite) or `NEXT_PUBLIC_` (Next.js)
7. Server-only secrets must never have the client prefix

## Common Anti-Patterns AI Agents Produce

### 1. God Component
```typescript
// BAD: One component doing everything -- data fetching, state, UI, validation
function UserManagement() {
  const [users, setUsers] = useState([]);
  const [form, setForm] = useState({});
  const [errors, setErrors] = useState({});
  const [isEditing, setIsEditing] = useState(false);
  const [search, setSearch] = useState('');
  const [page, setPage] = useState(0);
  // ... 300 lines of interleaved logic and JSX
}

// GOOD: Split into focused components with a clear data flow
// UserListPage -> UserTable (display) + UserForm (via dialog or page)
// Data fetching in hooks, not in the component
```

### 2. Fetching in useEffect
```typescript
// BAD: manual fetch + useState + useEffect
const [data, setData] = useState(null);
const [loading, setLoading] = useState(true);
const [error, setError] = useState(null);
useEffect(() => {
  fetch('/api/users')
    .then((r) => r.json())
    .then(setData)
    .catch(setError)
    .finally(() => setLoading(false));
}, []);

// GOOD: TanStack Query handles caching, loading, errors, refetching
const { data, isLoading, error } = useUsers();
```

### 3. Prop Drilling Through Many Levels
```typescript
// BAD: passing callbacks down 4+ levels
<App onSave={onSave}>
  <Layout onSave={onSave}>
    <Page onSave={onSave}>
      <Form onSave={onSave}>
        <SubmitButton onSave={onSave} />

// GOOD: use context, or restructure so the form calls the hook directly
function UserForm() {
  const { mutate: createUser } = useCreateUser();
  return <form onSubmit={() => createUser(data)}>...</form>;
}
```

### 4. Duplicating Server State
```typescript
// BAD: copying query results into local state
const { data } = useUsers();
const [users, setUsers] = useState(data ?? []);
// Now you have TWO sources of truth that drift apart

// GOOD: derive everything from the query
const { data: users = [] } = useUsers();
const activeUsers = users.filter((u) => u.isActive);
```

### 5. Inline Styles and Magic Numbers
```typescript
// BAD: scattered magic values
<div style={{ padding: '17px', marginTop: '23px', color: '#3b82f6' }}>

// GOOD: use Tailwind classes and design tokens
<div className="p-4 mt-6 text-primary">
```

### 6. Missing Error and Loading States
```typescript
// BAD: only handles the happy path
function UserList() {
  const { data } = useUsers();
  return data.map((u) => <UserCard key={u.id} user={u} />);
  // Crashes if data is undefined (loading) or if fetch failed
}

// GOOD: handle all four states
function UserList() {
  const { data: users, isLoading, error } = useUsers();
  if (isLoading) return <UserListSkeleton />;
  if (error) return <ErrorState message={error.message} />;
  if (users.length === 0) return <EmptyState entity="user" />;
  return users.map((u) => <UserCard key={u.id} user={u} />);
}
```

### 7. Not Cleaning Up Mutations
```typescript
// BAD: fire and forget mutation
const { mutate } = useCreateUser();
mutate(formData);
// List is now stale -- user sees old data

// GOOD: invalidate related queries after mutation
const { mutate } = useCreateUser(); // hook internally invalidates user list queries
```

### 8. Giant Import Blocks
```typescript
// BAD: importing 20 things from 15 files at the top
// This usually means the component is doing too much

// GOOD: if imports exceed ~10 lines, the component should probably be split
```

### 9. Hardcoded API URLs in Components
```typescript
// BAD: URL scattered across components
fetch('http://localhost:8000/api/v1/users');

// GOOD: centralized in api.ts, base URL from env
usersApi.list(); // internally uses env.VITE_API_BASE_URL
```

### 10. Not Using TypeScript Properly
```typescript
// BAD: escape hatches everywhere
const data = response as any;
const user = data!.user!;
// @ts-ignore
onClick={(e) => handleClick(e)}

// GOOD: proper typing
const data: ApiResponse<User> = await apiClient<ApiResponse<User>>('/users');
```
