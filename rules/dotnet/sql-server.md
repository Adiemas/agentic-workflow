# SQL Server Best Practices

## Query Patterns
- Always use parameterized queries
- Use `SET NOCOUNT ON` in stored procedures
- Include `TRY...CATCH` for error handling
- Use `OPTION (RECOMPILE)` for parameter-sniffing issues
- Use CTEs for readability over nested subqueries

## Indexing
- Primary key = clustered index (default)
- Create non-clustered indexes for common WHERE/JOIN columns
- Include columns to avoid key lookups
- Use filtered indexes for partial data
- Review index usage with DMVs periodically

## Schema Design
- Use appropriate data types (don't use NVARCHAR(MAX) for everything)
- Add foreign key constraints
- Use CHECK constraints for data validation
- Include CreatedAt/UpdatedAt audit columns
- Use soft deletes (IsDeleted flag) over hard deletes

## Performance
- Avoid SELECT * - specify columns
- Use OFFSET/FETCH for pagination (not ROW_NUMBER in old pattern)
- Monitor with `sys.dm_exec_query_stats`
- Use query store for regression detection
