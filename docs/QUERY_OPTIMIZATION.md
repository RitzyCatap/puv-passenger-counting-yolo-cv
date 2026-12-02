
# SAKAYSENSE
# QUERY PERFORMANCE AND OPTIMIZATION

## 1. Introduction

SakaySense uses PostgreSQL indexes and query execution plans to improve database query performance.

The database uses the `puv_passenger_counting_dev` database and `passenger_counting` schema.

## 2. Indexes Implemented

Four additional indexes were created:

| Index Name | Table | Column(s) |
|---|---|---|
| idx_counting_records_processed_at | counting_records_tbl | processed_at DESC |
| idx_counting_records_user_processed_at | counting_records_tbl | user_id, processed_at DESC |
| idx_detection_count_id | detection_tbl | count_id |
| idx_audit_count_changed_at | counting_status_audit_tbl | count_id, changed_at DESC |

## 3. Query Optimization Techniques

The following techniques were implemented:

1. Indexing timestamp columns used for sorting counting history.
2. Composite indexing for user-specific counting history.
3. Indexing foreign-key lookup columns for detection records.
4. Indexing audit records by counting record and change timestamp.
5. Using ANALYZE to update PostgreSQL query planner statistics.
6. Using EXPLAIN ANALYZE and BUFFERS to inspect query execution plans.

## 4. Verification Results

The database verification query returned:

| Verification | Result |
|---|---:|
| Additional indexes created | 4 |
| Counting records | 31 |
| Individual detections | 200 |
| Audit entries | 0 |

All four additional indexes were verified through PostgreSQL's pg_indexes catalog.

## 5. Query Execution Plan

EXPLAIN (ANALYZE, BUFFERS) was used to inspect the counting history, detection lookup, and audit lookup queries.

The observed counting history plan included an Index Scan using `idx_counting_records_processed_at`.

The audit lookup used a Sequential Scan because the audit table contained no records at the time of testing. PostgreSQL can choose sequential scans when they are more appropriate for the available data.

One observed audit lookup execution completed in approximately 0.064 ms.

These measurements represent the tested database state and are not a universal performance guarantee.

## 6. Conclusion

SakaySense implements additional database indexes and query execution analysis to support efficient retrieval of counting records, detection details, and audit information.

The four additional indexes were successfully created and verified in the active PostgreSQL database.
