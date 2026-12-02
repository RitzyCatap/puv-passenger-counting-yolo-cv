# Database Security Documentation

## 1. Overview

This document describes the database security measures implemented and verified in the SakaySense Passenger Counting System.

The security review covers PostgreSQL application roles, table privileges, environment-variable credential management, SQL injection prevention, application authentication, and Row-Level Security (RLS).

## 2. PostgreSQL Role Configuration

The system uses two PostgreSQL accounts:

| Account | Superuser | Create Database | Create Roles | Login |
|---|---|---|---|---|
| postgres | Yes | Yes | Yes | Yes |
| sakaysense_app | No | No | No | Yes |

The application uses `sakaysense_app` rather than the PostgreSQL superuser account.

This separates normal application database access from administrative database operations.

## 3. Application Database Privileges

The effective privileges of `sakaysense_app` were inspected using PostgreSQL's `has_table_privilege()` function.

| Database Table | SELECT | INSERT | UPDATE | DELETE |
|---|---|---|---|---|
| counting_records_tbl | Yes | Yes | No | No |
| counting_status_audit_tbl | No | Yes | No | No |
| detection_tbl | Yes | Yes | No | No |
| puvs_tbl | Yes | Yes | Yes | Yes |
| revoked_tokens_tbl | Yes | Yes | No | Yes |
| users_tbl | Yes | Yes | No | No |

The application account does not have unrestricted access to every table operation.

For example, it cannot read the audit table or modify and delete user records through direct table privileges.

## 4. Environment Variable and Credential Protection

Database credentials are loaded through environment variables using Python's `python-dotenv` package.

The backend obtains its database configuration through:

- DB_HOST
- DB_PORT
- DB_NAME
- DB_USER
- DB_PASSWORD
- DB_SCHEMA

The `.gitignore` file excludes `.env` and `.env.*` files while allowing `.env.example`.

Git's `check-ignore` command successfully confirmed that `backend/.env` is ignored.

This prevents local environment files containing database credentials from being accidentally committed to the Git repository.

## 5. SQL Injection Prevention

The backend uses parameterized SQL queries through Psycopg.

Example:

```python
cursor.execute("""
    SELECT user_id
    FROM passenger_counting.users_tbl
    WHERE LOWER(email) = %s
""", (email,))
```

The parameter placeholder `%s` separates user-supplied values from the SQL statement.

Parameterized queries are also used when inserting administrator account information.

This helps prevent SQL injection attacks caused by directly concatenating user input into SQL statements.

## 6. Application Authentication and Authorization

The FastAPI backend implements authentication and role-based authorization.

Verified implementation includes:

- Password verification using password hashes.
- JWT-based access tokens.
- Role validation during authentication.
- An administrator authorization dependency for restricted operations.
- Login rate limiting.

These controls help restrict administrative operations to authorized accounts.

## 7. Row-Level Security Assessment

PostgreSQL Row-Level Security was inspected across all six application tables.

| Table | RLS Enabled | RLS Forced |
|---|---|---|
| counting_records_tbl | No | No |
| counting_status_audit_tbl | No | No |
| detection_tbl | No | No |
| puvs_tbl | No | No |
| revoked_tokens_tbl | No | No |
| users_tbl | No | No |

The `pg_policies` inspection also returned zero existing policies.

RLS was not enabled during this security review. The system currently uses PostgreSQL table privileges and application-layer authentication and authorization.

Enabling RLS requires additional policy design and integration testing to ensure compatibility with existing application operations.

## 8. Security Verification Results

| Security Check | Result |
|---|---|
| Restricted application database role | Verified |
| Application table privileges | Verified |
| Audit table read restriction | Verified |
| Environment variable credential loading | Verified |
| `.env` exclusion from Git | Verified |
| Parameterized SQL queries | Verified |
| Application authentication | Verified in source code |
| Administrator authorization dependency | Verified in source code |
| RLS status inspection | Completed |
| Existing RLS policies | None found |

## 9. Conclusion

The SakaySense Passenger Counting System implements multiple database security measures, including a restricted application database account, table-level privileges, environment-based credential management, parameterized SQL queries, and application-level authentication and authorization.

The database security review also identified that PostgreSQL Row-Level Security is currently disabled.

The inspection results provide documented evidence of the existing security configuration and identify areas for future improvement without disrupting the working application.