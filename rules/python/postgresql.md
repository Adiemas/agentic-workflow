# PostgreSQL Best Practices

## Query Patterns
- Use parameterized queries ($1 or %s)
- Use CTEs for complex queries
- Use `EXPLAIN ANALYZE` to verify query plans
- Use `LIMIT` and `OFFSET` for pagination
- Use `FOR UPDATE` for row-level locking

## Indexing
- Create indexes for common WHERE columns
- Use partial indexes for filtered queries
- Use GIN indexes for JSONB and full-text search
- Use expression indexes for computed lookups
- Monitor with `pg_stat_user_indexes`

## Schema Design
- Use `uuid` type for primary keys (with gen_random_uuid())
- Use `timestamptz` not `timestamp` for time data
- Use `text` instead of `varchar` (same performance in PG)
- Use JSONB for semi-structured data
- Add CHECK constraints for data validation

## Performance
- Use connection pooling (PgBouncer or async pool)
- Use `pg_stat_statements` for slow query detection
- VACUUM ANALYZE regularly
- Use COPY for bulk inserts
