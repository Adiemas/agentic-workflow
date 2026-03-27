# Global Security Rules

## Secrets Management
- NEVER hardcode passwords, API keys, tokens, or connection strings in source code
- Use environment variables for all secrets
- Use `.env` files for local development (always gitignored)
- Use Docker secrets or vault for production
- If you see a hardcoded secret, replace it with an env var immediately

## Input Validation
- Validate ALL external input (user input, API responses, file contents)
- Use allowlists over denylists for input validation
- Validate on the server side, never rely on client-side validation alone
- Sanitize all output to prevent XSS

## SQL Injection Prevention
- ALWAYS use parameterized queries
- C#: Use SqlParameter or EF Core LINQ
- Python: Use SQLAlchemy ORM or parameterized execute()
- NEVER concatenate user input into SQL strings

## Authentication & Authorization
- Check authorization on every endpoint
- Use role-based access control (RBAC)
- Implement principle of least privilege
- Log all authentication failures

## Logging
- NEVER log passwords, tokens, credit card numbers, or PII
- Use structured logging (JSON format)
- Include correlation IDs for request tracing
- Log security events (login, logout, permission changes)

## Dependencies
- Review new dependencies before adding
- Keep dependencies up to date
- Check for known vulnerabilities (npm audit, pip-audit, dotnet list package --vulnerable)
