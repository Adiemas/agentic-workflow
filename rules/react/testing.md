# React Testing Patterns

## Test Structure
```typescript
import { render, screen, userEvent } from '@testing-library/react';
import { UserCard } from './UserCard';

describe('UserCard', () => {
  it('displays user name', () => {
    render(<UserCard user={mockUser} onEdit={vi.fn()} />);
    expect(screen.getByText('John Doe')).toBeInTheDocument();
  });

  it('calls onEdit when edit button clicked', async () => {
    const onEdit = vi.fn();
    render(<UserCard user={mockUser} onEdit={onEdit} />);
    await userEvent.click(screen.getByRole('button', { name: /edit/i }));
    expect(onEdit).toHaveBeenCalledWith(mockUser.id);
  });
});
```

## What to Test
- User interactions (click, type, submit)
- Conditional rendering
- Error states and loading states
- Accessibility (roles, labels)

## What Not to Test
- Internal state implementation
- CSS/styling
- Third-party library behavior
- Snapshot tests (fragile, low value)

## Testing Utilities
- Use `@testing-library/react` (not Enzyme)
- Use `@testing-library/user-event` over `fireEvent`
- Use `msw` for API mocking
- Use `vi.fn()` for function mocks
