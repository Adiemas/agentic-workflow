# React/TypeScript Coding Standards

## TypeScript
- Enable strict mode
- No `any` type (use `unknown` if truly unknown)
- Use interfaces for object shapes, types for unions
- Use `as const` for literal types
- Use discriminated unions for state machines

## Component Structure
```typescript
// 1. Imports
import { useState, useCallback } from 'react';
import { Button } from '@/components/ui/button';

// 2. Types
interface UserCardProps {
  user: User;
  onEdit: (id: string) => void;
}

// 3. Component
export function UserCard({ user, onEdit }: UserCardProps) {
  // 4. Hooks
  const [isExpanded, setIsExpanded] = useState(false);

  // 5. Handlers
  const handleEdit = useCallback(() => {
    onEdit(user.id);
  }, [user.id, onEdit]);

  // 6. Render
  return (
    <div>
      <h3>{user.name}</h3>
      <Button onClick={handleEdit}>Edit</Button>
    </div>
  );
}
```

## File Naming
- Components: PascalCase (`UserCard.tsx`)
- Hooks: camelCase with `use` prefix (`useAuth.ts`)
- Utils: camelCase (`formatDate.ts`)
- Types: PascalCase (`UserTypes.ts`)
- Tests: `*.test.tsx` or `*.spec.tsx`
