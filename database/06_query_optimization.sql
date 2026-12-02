
-- ============================================================
-- SAKAYSENSE
-- CRITERION 5: QUERY PERFORMANCE AND OPTIMIZATION
-- Database: puv_passenger_counting_dev
-- Schema: passenger_counting
-- ============================================================

-- SAFETY CHECK
DO $$
BEGIN
    IF current_database() <> 'puv_passenger_counting_dev' THEN
        RAISE EXCEPTION 'Wrong database. Stop execution.';
    END IF;
END $$;

-- 1. Counting history optimization
CREATE INDEX IF NOT EXISTS
idx_counting_records_processed_at
ON passenger_counting.counting_records_tbl
(processed_at DESC);

-- 2. User-specific counting history
CREATE INDEX IF NOT EXISTS
idx_counting_records_user_processed_at
ON passenger_counting.counting_records_tbl
(user_id, processed_at DESC);

-- 3. Detection record lookup
CREATE INDEX IF NOT EXISTS
idx_detection_count_id
ON passenger_counting.detection_tbl
(count_id);

-- 4. Audit history lookup
CREATE INDEX IF NOT EXISTS
idx_audit_count_changed_at
ON passenger_counting.counting_status_audit_tbl
(count_id, changed_at DESC);

-- 5. Update query planner statistics
ANALYZE passenger_counting.counting_records_tbl;
ANALYZE passenger_counting.detection_tbl;
ANALYZE passenger_counting.counting_status_audit_tbl;

-- 6. Verify created indexes
SELECT
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'passenger_counting'
AND indexname IN (
    'idx_counting_records_processed_at',
    'idx_counting_records_user_processed_at',
    'idx_detection_count_id',
    'idx_audit_count_changed_at'
)
ORDER BY indexname;

-- 7. Analyze counting history query
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    c.count_id,
    c.passenger_count,
    c.processed_at,
    c.status,
    u.full_name,
    p.puv_type
FROM passenger_counting.counting_records_tbl c
JOIN passenger_counting.users_tbl u
    ON u.user_id = c.user_id
LEFT JOIN passenger_counting.puvs_tbl p
    ON p.puv_id = c.puv_id
ORDER BY c.processed_at DESC
LIMIT 20;

-- 8. Analyze detection lookup
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    detection_id,
    object_class,
    confidence
FROM passenger_counting.detection_tbl
WHERE count_id = (
    SELECT count_id
    FROM passenger_counting.counting_records_tbl
    ORDER BY processed_at DESC
    LIMIT 1
)
ORDER BY detection_id;

-- 9. Analyze audit lookup
EXPLAIN (ANALYZE, BUFFERS)
SELECT
    audit_id,
    old_status,
    new_status,
    changed_at
FROM passenger_counting.counting_status_audit_tbl
WHERE count_id = (
    SELECT count_id
    FROM passenger_counting.counting_records_tbl
    ORDER BY processed_at DESC
    LIMIT 1
)
ORDER BY changed_at DESC;
