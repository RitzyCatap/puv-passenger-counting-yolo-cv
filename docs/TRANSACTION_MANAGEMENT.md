# SakaySense Transaction Management and Data Integrity

## 1. Overview

SakaySense uses PostgreSQL transactions and database constraints to maintain reliable and consistent passenger-counting records.

The active database is `puv_passenger_counting_dev`, under the `passenger_counting` schema.

## 2. Transaction Boundaries

A transaction groups related database operations into one logical unit of work.

The system uses the following transaction commands:

- `BEGIN` – Starts a transaction.
- `COMMIT` – Permanently saves successful changes.
- `ROLLBACK` – Cancels uncommitted changes.

The transaction demonstration is available in `database/05_data_integrity_transactions.sql`.

The successful transaction inserts a demonstration PUV record and commits the change.

The failed transaction first inserts a temporary record, then attempts to insert a PUV with a negative capacity. The database rejects the invalid capacity because of its CHECK constraint. The transaction is rolled back, removing the earlier uncommitted insertion as well.

## 3. ACID Properties

### Atomicity

All related operations must succeed together. If an operation fails, the transaction can be rolled back to prevent incomplete database changes.

### Consistency

Database constraints maintain valid data. Examples include:

- Passenger counts cannot be negative.
- PUV capacity must be greater than zero.
- Confidence values must remain between 0 and 1.
- Counting records must have valid statuses.
- Foreign keys maintain valid relationships between tables.

### Isolation

PostgreSQL uses transaction isolation and row-level locking to coordinate concurrent database operations.

When two transactions attempt to update the same row, one transaction may wait until the other commits or rolls back.

For status updates, a conditional UPDATE can prevent an operation from overwriting an unexpected status:

```sql
UPDATE passenger_counting.counting_records_tbl
SET status = 'processing'
WHERE count_id = 1
AND status = 'pending';
```

The application should check the number of affected rows. One affected row means the transition succeeded; zero means the record was not available in the expected state.

### Durability

Changes successfully committed using COMMIT remain stored in the database.

## 4. Application to SakaySense

Transactions are important when saving related passenger-counting information.

For example, saving a counting record and its associated detection records should be treated as one logical operation. If a required operation fails, the transaction should be rolled back to avoid incomplete records.

The `counting_status_audit_tbl` also records status changes through the database trigger. These audit entries participate in the same transaction as the corresponding status update.

## 5. Handling Conflicting Operations

PostgreSQL coordinates concurrent updates using row-level locks.

For example, if two operators attempt to update the same counting record simultaneously:

1. The first transaction obtains the required row lock.
2. The second transaction waits while the conflicting operation is unfinished.
3. When the first transaction commits or rolls back, the second transaction can proceed.
4. Conditional updates and affected-row checks help prevent invalid or duplicate status transitions.

This helps maintain consistency when multiple users access the system.

## 6. Verification Evidence

The following tests were performed using the development database:

| Test | Expected Result | Actual Result |
|---|---|---|
| Successful COMMIT | Record persists | Passed |
| Failed operation | Invalid capacity rejected | Passed |
| ROLLBACK | Uncommitted record removed | Passed |
| COMMIT verification | TRUE | Passed |
| ROLLBACK verification | TRUE | Passed |
| Invalid record verification | TRUE | Passed |

## 7. Conclusion

SakaySense uses PostgreSQL transactions, constraints, foreign keys, and row-level locking to support data integrity and reliable database operations.

The COMMIT and ROLLBACK tests demonstrate how successful operations are saved and failed transactions are cancelled.
