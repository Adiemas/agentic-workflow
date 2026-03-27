---
name: scaffold-react-feature
description: Scaffold a complete React feature module with types, API layer, hooks, components, pages, and tests for a named entity. Use when starting a new CRUD feature or internal tool screen.
---

# Scaffold React Feature

Generate a complete, production-ready feature module for a React internal tool.

## Usage
```
/scaffold-react-feature <EntityName> [options]
```

### Arguments
- `EntityName` (required): PascalCase entity name (e.g., `User`, `Order`, `Product`, `LabResult`)

### Options (ask the user if not provided)
- `--fields`: Comma-separated field definitions (e.g., `name:string,email:string,status:enum(active|inactive),createdAt:date`)
- `--api-base`: API base path (e.g., `/api/users`). Defaults to `/api/{entityName}s`.
- `--no-detail`: Skip detail page generation
- `--no-edit`: Skip edit page (create-only)
- `--read-only`: Skip all mutation components (no create, edit, delete)

## Instructions

### Step 1: Gather Information
If the user did not provide `--fields`, ask them:
> What fields does a **{EntityName}** have? List them as `fieldName:type` pairs.
> Supported types: `string`, `number`, `boolean`, `date`, `enum(val1|val2|val3)`, `text` (long string)
>
> Example: `name:string, email:string, role:enum(admin|user|viewer), isActive:boolean, notes:text`

### Step 2: Read Rules and Templates
Before generating any code, read these files:
1. `rules/react/coding-standards.md`
2. `rules/react/api-integration.md`
3. `rules/react/component-patterns.md`
4. `templates/react/data-table.tsx.template`
5. `templates/react/form.tsx.template`
6. `templates/react/hook.ts.template`

### Step 3: Determine the Target Directory
Look for the project's source root:
- If `src/features/` exists, use `src/features/{entityName}s/`
- If `app/` exists (Next.js), use `app/(dashboard)/{entityName}s/` for pages and `lib/features/{entityName}s/` for logic
- Otherwise, ask the user where to create the feature folder

### Step 4: Generate Files
Create the following files in order. Use the templates as starting points and customize based on the entity's fields.

#### 4a. `types.ts` -- Zod schemas and TypeScript types
```
- Define a Zod schema with all entity fields
- Export the inferred TypeScript type
- Define CreateInput schema (omit id, createdAt, updatedAt)
- Define UpdateInput schema (make all CreateInput fields optional with .partial())
- Define ListParams type (page, pageSize, search, sort, order, plus filter fields)
```

#### 4b. `api.ts` -- API functions
```
- Import the typed API client from @/lib/api-client
- Export an object with: list, getById, create, update, delete functions
- Use proper TypeScript types for inputs and outputs
- Use encodeURIComponent for path params
- Follow patterns from rules/react/api-integration.md
```

#### 4c. `hooks.ts` -- TanStack Query hooks
```
- Define query key factory (all, lists, list(params), details, detail(id))
- useEntityList(params) -- paginated list query
- useEntity(id) -- single entity query
- useCreateEntity() -- create mutation with list invalidation
- useUpdateEntity() -- update mutation with optimistic update
- useDeleteEntity() -- delete mutation with list invalidation
- Set appropriate staleTime values
```

#### 4d. `components/{Entity}Table.tsx` -- Data table
```
- Use data-table.tsx.template as the base
- Define columns for each field:
  - string/text -> sortable text column
  - number -> right-aligned sortable number column
  - boolean -> Badge showing Yes/No
  - date -> formatted date string, sortable
  - enum -> Badge with variant based on value
- Include row actions: View, Edit, Delete
- Include global search and relevant column filters
- Include loading skeleton
```

#### 4e. `components/{Entity}Form.tsx` -- Create/Edit form
```
- Use form.tsx.template as the base
- Generate a FormField for each field:
  - string -> Input
  - text -> Textarea
  - number -> Input type="number"
  - boolean -> Switch
  - date -> Date picker (Calendar + Popover)
  - enum -> Select with options
- Include proper Zod validation messages
- Handle both create and edit modes via initialData prop
- Surface server errors inline
```

#### 4f. `components/{Entity}Detail.tsx` -- Read-only detail view
```
- Display all fields in a Card with a description list layout
- Include Edit and Delete action buttons
- Handle loading/error/not-found states
```

#### 4g. `pages/{Entity}ListPage.tsx` -- List page
```
- Page header with title and "Create {Entity}" button
- Entity table component
- Wire up navigation to detail/edit pages
- Handle the delete confirmation with AlertDialog
```

#### 4h. `pages/{Entity}DetailPage.tsx` -- Detail page
```
- Breadcrumb navigation
- Entity detail component
- Loading and error states
```

#### 4i. `pages/{Entity}CreatePage.tsx` -- Create page
```
- Breadcrumb navigation
- Entity form in create mode
- On success: toast + navigate to list or detail
```

#### 4j. `pages/{Entity}EditPage.tsx` -- Edit page
```
- Breadcrumb navigation
- Entity form in edit mode, pre-filled with current data
- On success: toast + navigate to detail
```

#### 4k. `__tests__/{Entity}Table.test.tsx` -- Table tests
```
- Renders column headers
- Renders row data
- Search filters results
- Calls onEdit/onDelete when row actions clicked
- Shows empty state when no data
- Shows loading skeleton when isLoading
```

#### 4l. `__tests__/{Entity}Form.test.tsx` -- Form tests
```
- Renders all form fields
- Shows validation errors on invalid submit
- Calls onSubmit with correct data on valid submit
- Pre-fills fields in edit mode
- Shows server error when onSubmit rejects
- Disables submit button while submitting
```

### Step 5: Summary
After generating all files, print a summary:
```
Feature scaffolded: {EntityName}

Files created:
  src/features/{entityName}s/
    types.ts
    api.ts
    hooks.ts
    components/{Entity}Table.tsx
    components/{Entity}Form.tsx
    components/{Entity}Detail.tsx
    pages/{Entity}ListPage.tsx
    pages/{Entity}DetailPage.tsx
    pages/{Entity}CreatePage.tsx
    pages/{Entity}EditPage.tsx
    __tests__/{Entity}Table.test.tsx
    __tests__/{Entity}Form.test.tsx

Next steps:
  1. Verify the API base URL matches your backend: {apiBase}
  2. Add routes to your router for the list/detail/create/edit pages
  3. Run `npx vitest run src/features/{entityName}s` to verify tests pass
  4. Customize column widths, filter options, and validation as needed
```
