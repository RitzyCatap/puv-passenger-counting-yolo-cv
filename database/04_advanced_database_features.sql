
-- ============================================================
-- SAKAYSENSE
-- ADVANCED DATABASE FEATURES
-- IT 108 - CRITERION 2
-- Database: puv_passenger_counting_dev
-- Schema: passenger_counting
-- ============================================================

BEGIN;

-- ============================================================
-- 1. VIEW: COUNTING SUMMARY
-- ============================================================

CREATE OR REPLACE VIEW
passenger_counting.counting_summary_vw AS

SELECT
    c.count_id,
    c.processed_at,
    c.passenger_count,
    c.confidence_threshold,
    c.status,
    u.user_id,
    u.full_name AS operator_name,
    u.role,
    p.puv_id,
    p.puv_type,
    p.capacity,
    COALESCE(d.detection_total, 0) AS detection_total

FROM passenger_counting.counting_records_tbl c

INNER JOIN passenger_counting.users_tbl u
    ON u.user_id = c.user_id

LEFT JOIN passenger_counting.puvs_tbl p
    ON p.puv_id = c.puv_id

LEFT JOIN (
    SELECT count_id, COUNT(*) AS detection_total
    FROM passenger_counting.detection_tbl
    GROUP BY count_id
) d ON d.count_id = c.count_id;


-- ============================================================
-- 2. FUNCTION: COUNTING STATISTICS
-- ============================================================

CREATE OR REPLACE FUNCTION
passenger_counting.get_counting_summary(
    p_start TIMESTAMP DEFAULT NULL,
    p_end TIMESTAMP DEFAULT NULL
)

RETURNS TABLE (
    total_records BIGINT,
    total_passengers BIGINT,
    average_passengers NUMERIC,
    completed_records BIGINT,
    failed_records BIGINT
)

LANGUAGE SQL
STABLE

AS $$

    SELECT
        COUNT(*)::BIGINT,
        COALESCE(SUM(c.passenger_count), 0)::BIGINT,
        ROUND(
            COALESCE(AVG(c.passenger_count), 0::NUMERIC),
            2
        ),
        COUNT(*) FILTER (
            WHERE c.status = 'completed'
        ),
        COUNT(*) FILTER (
            WHERE c.status = 'failed'
        )

    FROM passenger_counting.counting_records_tbl c

    WHERE
        (p_start IS NULL OR c.processed_at >= p_start)
        AND
        (p_end IS NULL OR c.processed_at <= p_end);

$$;


-- ============================================================
-- 3. PROCEDURE: CLEAN EXPIRED REVOKED TOKENS
-- ============================================================

CREATE OR REPLACE PROCEDURE
passenger_counting.cleanup_expired_revoked_tokens()

LANGUAGE plpgsql

AS $$

DECLARE
    deleted_rows BIGINT;

BEGIN

    DELETE FROM passenger_counting.revoked_tokens_tbl
    WHERE expires_at <= CURRENT_TIMESTAMP;

    GET DIAGNOSTICS deleted_rows = ROW_COUNT;

    RAISE NOTICE
        'Expired revoked-token records removed: %',
        deleted_rows;

END;

$$;


-- ============================================================
-- 4. TRIGGER FUNCTION: STATUS AUDIT
-- ============================================================

CREATE OR REPLACE FUNCTION
passenger_counting.log_counting_status_change()

RETURNS TRIGGER

LANGUAGE plpgsql

AS $$

BEGIN

    IF NEW.status IS DISTINCT FROM OLD.status THEN

        INSERT INTO
        passenger_counting.counting_status_audit_tbl (
            count_id,
            old_status,
            new_status,
            changed_at
        )

        VALUES (
            NEW.count_id,
            OLD.status,
            NEW.status,
            CURRENT_TIMESTAMP
        );

    END IF;

    RETURN NEW;

END;

$$;


-- ============================================================
-- 5. TRIGGER: AUTOMATIC STATUS AUDIT
-- ============================================================

DROP TRIGGER IF EXISTS
trg_counting_status_audit
ON passenger_counting.counting_records_tbl;

CREATE TRIGGER trg_counting_status_audit

AFTER UPDATE OF status

ON passenger_counting.counting_records_tbl

FOR EACH ROW

WHEN (OLD.status IS DISTINCT FROM NEW.status)

EXECUTE FUNCTION
passenger_counting.log_counting_status_change();

COMMIT;


-- ============================================================
-- 6. JOIN DEMONSTRATION
-- ============================================================

SELECT
    c.count_id,
    u.full_name AS operator_name,
    p.puv_type,
    c.passenger_count,
    c.status,
    c.processed_at

FROM passenger_counting.counting_records_tbl c

INNER JOIN passenger_counting.users_tbl u
    ON c.user_id = u.user_id

LEFT JOIN passenger_counting.puvs_tbl p
    ON c.puv_id = p.puv_id

ORDER BY c.processed_at DESC

LIMIT 20;


-- ============================================================
-- 7. SUBQUERY DEMONSTRATION
-- ============================================================

SELECT
    puv_id,
    puv_type,
    capacity

FROM passenger_counting.puvs_tbl

WHERE capacity > (
    SELECT AVG(capacity)
    FROM passenger_counting.puvs_tbl
);


-- ============================================================
-- 8. CTE DEMONSTRATION
-- ============================================================

WITH detection_totals AS (

    SELECT
        count_id,
        COUNT(*) AS total_detections

    FROM passenger_counting.detection_tbl

    GROUP BY count_id

),

counting_overview AS (

    SELECT
        c.count_id,
        c.passenger_count,
        c.status,
        COALESCE(d.total_detections, 0)
            AS total_detections

    FROM passenger_counting.counting_records_tbl c

    LEFT JOIN detection_totals d
        ON d.count_id = c.count_id

)

SELECT *

FROM counting_overview

ORDER BY count_id DESC

LIMIT 20;


-- ============================================================
-- 9. VIEW DEMONSTRATION
-- ============================================================

SELECT *

FROM passenger_counting.counting_summary_vw

ORDER BY processed_at DESC

LIMIT 20;


-- ============================================================
-- 10. FUNCTION DEMONSTRATION
-- ============================================================

SELECT *

FROM passenger_counting.get_counting_summary(
    NULL,
    NULL
);


-- ============================================================
-- 11. PROCEDURE DEMONSTRATION
-- ROLLBACK PREVENTS PERMANENT DELETION.
-- ============================================================

BEGIN;

CALL passenger_counting.cleanup_expired_revoked_tokens();

ROLLBACK;


-- ============================================================
-- 12. CRUD DEMONSTRATION
-- TEMPORARY TEST DATA ONLY.
-- ============================================================

BEGIN;

DO $$

DECLARE
    demo_puv_id INTEGER;
    demo_capacity INTEGER;

BEGIN

    -- CREATE
    INSERT INTO passenger_counting.puvs_tbl (
        puv_type,
        capacity
    )

    VALUES (
        'Criterion 2 temporary demo',
        1
    )

    RETURNING puv_id INTO demo_puv_id;


    -- READ
    SELECT capacity
    INTO demo_capacity

    FROM passenger_counting.puvs_tbl

    WHERE puv_id = demo_puv_id;


    RAISE NOTICE
        'INSERT AND SELECT VERIFIED: %',
        demo_puv_id;


    -- UPDATE
    UPDATE passenger_counting.puvs_tbl

    SET capacity = 2

    WHERE puv_id = demo_puv_id;


    -- READ UPDATED VALUE
    SELECT capacity
    INTO demo_capacity

    FROM passenger_counting.puvs_tbl

    WHERE puv_id = demo_puv_id;


    RAISE NOTICE
        'UPDATED CAPACITY: %',
        demo_capacity;


    -- DELETE
    DELETE FROM passenger_counting.puvs_tbl

    WHERE puv_id = demo_puv_id;


    RAISE NOTICE
        'TEMPORARY RECORD DELETED';

END;

$$;

ROLLBACK;


-- ============================================================
-- 13. TRIGGER DEMONSTRATION
-- ORIGINAL DATA IS RESTORED THROUGH ROLLBACK.
-- ============================================================

BEGIN;

UPDATE passenger_counting.counting_records_tbl

SET status = CASE
    WHEN status = 'completed' THEN 'failed'
    ELSE 'completed'
END

WHERE count_id = (
    SELECT count_id
    FROM passenger_counting.counting_records_tbl
    ORDER BY count_id DESC
    LIMIT 1
)

RETURNING count_id, status;


SELECT
    audit_id,
    count_id,
    old_status,
    new_status,
    changed_at

FROM passenger_counting.counting_status_audit_tbl

ORDER BY audit_id DESC

LIMIT 5;

ROLLBACK;


-- ============================================================
-- END OF SAKAYSENSE CRITERION 2 SQL
-- ============================================================
