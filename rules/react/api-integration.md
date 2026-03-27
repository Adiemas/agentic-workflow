# API Integration Patterns

## API Client Architecture

Every React app must have a centralized API client. Never call `fetch()` directly in
components or hooks -- always go through the API client layer.

### File Structure
```
src/
  lib/
    api-client.ts        # Base fetch wrapper with auth, errors, retry
    api-types.ts         # Shared API response/error types
  features/
    users/
      api.ts             # Feature-specific API functions (fetchUsers, createUser, etc.)
      hooks.ts           # TanStack Query hooks that call api.ts functions
      components/
        UserList.tsx      # Component calls hooks, never api.ts directly
```

### Layer Rules
1. **Components** call **hooks** (never raw API functions)
2. **Hooks** call **API functions** (from the feature's `api.ts`)
3. **API functions** call the **API client** (`lib/api-client.ts`)
4. **API client** wraps `fetch()` with auth headers, base URL, error handling

## API Client Implementation

```typescript
// lib/api-client.ts

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL;

if (!API_BASE_URL) {
  throw new Error('VITE_API_BASE_URL environment variable is not set');
}

interface ApiError {
  status: number;
  message: string;
  code?: string;
  details?: Record<string, string[]>;
}

class ApiClientError extends Error {
  constructor(
    public readonly status: number,
    public readonly code: string | undefined,
    public readonly details: Record<string, string[]> | undefined,
    message: string,
  ) {
    super(message);
    this.name = 'ApiClientError';
  }

  /** True for 400-level errors that indicate bad input */
  get isValidationError(): boolean {
    return this.status === 400 || this.status === 422;
  }

  /** True for 401 (needs login) */
  get isUnauthorized(): boolean {
    return this.status === 401;
  }

  /** True for 403 (logged in but not allowed) */
  get isForbidden(): boolean {
    return this.status === 403;
  }

  /** True for 404 */
  get isNotFound(): boolean {
    return this.status === 404;
  }
}

async function apiClient<T>(
  endpoint: string,
  options: RequestInit = {},
): Promise<T> {
  const url = `${API_BASE_URL}${endpoint}`;

  const headers: HeadersInit = {
    'Content-Type': 'application/json',
    ...options.headers,
  };

  // Add auth token if available
  const token = getAuthToken(); // Implement based on your auth strategy
  if (token) {
    (headers as Record<string, string>)['Authorization'] = `Bearer ${token}`;
  }

  const response = await fetch(url, { ...options, headers });

  if (!response.ok) {
    const body = await response.json().catch(() => ({}));
    throw new ApiClientError(
      response.status,
      body.code,
      body.details,
      body.message ?? `API error: ${response.status}`,
    );
  }

  // Handle 204 No Content
  if (response.status === 204) {
    return undefined as T;
  }

  return response.json();
}
```

## Feature API Functions

```typescript
// features/users/api.ts
import { apiClient } from '@/lib/api-client';
import type { User, CreateUserInput, UpdateUserInput } from './types';

export const usersApi = {
  list: (params?: { page?: number; search?: string }) =>
    apiClient<{ data: User[]; total: number }>('/users', {
      method: 'GET',
      // Use URLSearchParams for query strings -- never concatenate
    }),

  getById: (id: string) =>
    apiClient<User>(`/users/${encodeURIComponent(id)}`),

  create: (input: CreateUserInput) =>
    apiClient<User>('/users', {
      method: 'POST',
      body: JSON.stringify(input),
    }),

  update: (id: string, input: UpdateUserInput) =>
    apiClient<User>(`/users/${encodeURIComponent(id)}`, {
      method: 'PATCH',
      body: JSON.stringify(input),
    }),

  delete: (id: string) =>
    apiClient<void>(`/users/${encodeURIComponent(id)}`, {
      method: 'DELETE',
    }),
} as const;
```

## TanStack Query Integration

### Query Key Conventions
```typescript
// Always use a tuple: [entity, ...params]
// This enables granular cache invalidation.
const queryKeys = {
  all:      ['users'] as const,
  lists:    () => [...queryKeys.all, 'list'] as const,
  list:     (params: ListParams) => [...queryKeys.lists(), params] as const,
  details:  () => [...queryKeys.all, 'detail'] as const,
  detail:   (id: string) => [...queryKeys.details(), id] as const,
};
```

### Stale Time Guidelines
| Data Type | staleTime | Reason |
|-----------|-----------|--------|
| User profile / session | 5 min | Changes infrequently |
| List / table data | 30 sec | Other users may modify |
| Dashboard aggregates | 1 min | Acceptable lag |
| Static reference data | 30 min | Rarely changes |
| Real-time data | 0 | Always refetch |

### Mutation Pattern with Optimistic Updates
```typescript
export function useUpdateUser() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: ({ id, data }: { id: string; data: UpdateUserInput }) =>
      usersApi.update(id, data),
    onMutate: async ({ id, data }) => {
      // Cancel in-flight queries so they don't overwrite our optimistic update
      await queryClient.cancelQueries({ queryKey: queryKeys.detail(id) });
      const previous = queryClient.getQueryData<User>(queryKeys.detail(id));
      // Optimistically update the cache
      if (previous) {
        queryClient.setQueryData(queryKeys.detail(id), { ...previous, ...data });
      }
      return { previous };
    },
    onError: (_err, { id }, context) => {
      // Roll back on error
      if (context?.previous) {
        queryClient.setQueryData(queryKeys.detail(id), context.previous);
      }
    },
    onSettled: (_data, _err, { id }) => {
      // Always refetch to get the true server state
      queryClient.invalidateQueries({ queryKey: queryKeys.detail(id) });
      queryClient.invalidateQueries({ queryKey: queryKeys.lists() });
    },
  });
}
```

## Error Handling in Components

```typescript
// Pattern: handle errors at the hook consumer level
function UserDetail({ userId }: { userId: string }) {
  const { data: user, error, isLoading } = useUser(userId);

  if (isLoading) return <UserDetailSkeleton />;

  if (error instanceof ApiClientError) {
    if (error.isNotFound) return <NotFoundState entity="user" />;
    if (error.isForbidden) return <ForbiddenState />;
    return <ErrorState message={error.message} onRetry={() => refetch()} />;
  }

  if (error) return <ErrorState message="An unexpected error occurred" />;

  return <UserDetailContent user={user} />;
}
```

## Environment Variables

### Naming Convention
All client-exposed env vars MUST use the framework prefix:
- **Vite:** `VITE_` prefix (e.g., `VITE_API_BASE_URL`)
- **Next.js:** `NEXT_PUBLIC_` prefix (e.g., `NEXT_PUBLIC_API_BASE_URL`)

### Required Variables
Document required env vars in `.env.example` (committed to git):
```
# .env.example -- copy to .env and fill in values
VITE_API_BASE_URL=http://localhost:8000/api
VITE_AUTH_DOMAIN=
VITE_AUTH_CLIENT_ID=
```

### Rules
1. Never import `process.env` directly in components -- use the API client or a config module
2. Validate all required env vars at app startup (fail fast)
3. Never log env var values -- only log that they are set or missing
4. Never commit `.env` files -- only `.env.example`

## Anti-Patterns to Avoid

### Do NOT fetch inside components
```typescript
// BAD: fetch in a useEffect inside a component
useEffect(() => {
  fetch('/api/users').then(r => r.json()).then(setUsers);
}, []);

// GOOD: use a TanStack Query hook
const { data: users } = useUsers();
```

### Do NOT duplicate server state in local state
```typescript
// BAD: copy query data into useState
const { data } = useUsers();
const [users, setUsers] = useState(data); // stale copy!

// GOOD: use the query data directly
const { data: users } = useUsers();
```

### Do NOT put auth tokens in localStorage for sensitive apps
```typescript
// BAD: anyone with XSS can steal this
localStorage.setItem('token', jwt);

// BETTER: use httpOnly cookies set by the server
// or in-memory storage that clears on tab close
```

### Do NOT swallow errors silently
```typescript
// BAD: empty catch
try { await createUser(data); } catch {}

// GOOD: surface the error to the user
const { mutate, error } = useCreateUser();
// Render error.message in the UI
```
