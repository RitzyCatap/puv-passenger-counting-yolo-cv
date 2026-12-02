
-- ============================================================
-- SAKAYSENSE
-- CRITERION 3: DATA INTEGRITY AND TRANSACTION MANAGEMENT
-- Database: puv_passenger_counting_dev
-- Schema: passenger_counting
-- ============================================================

-- SAFETY CHECK
DO $$
BEGIN
    IF current_database() <> 'puv_passenger_counting_dev' THEN
        RAISE EXCEPTION 'Wrong database! Use puv_passenger_counting_dev.';
    END IF;
END;
$$;


-- ============================================================
-- TEST 1: SUCCESSFUL TRANSACTION USING COMMIT
-- ============================================================

BEGIN;

INSERT INTO passenger_counting.puvs_tbl (
    puv_type,
    capacity
)
SELECT
    'IT108_C3_COMMIT_DEMO_20261202',
    1
WHERE NOT EXISTS (
    SELECT 1
    FROM passenger_counting.puvs_tbl
    WHERE puv_type = 'IT108_C3_COMMIT_DEMO_20261202'
)
RETURNING puv_id, puv_type, capacity;

-- Permanently save the successful transaction.
COMMIT;


-- Verify committed data.
DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM passenger_counting.puvs_tbl
        WHERE puv_type = 'IT108_C3_COMMIT_DEMO_20261202'
    ) THEN
        RAISE NOTICE 'SUCCESS: COMMIT verified. Record persisted.';
    ELSE
        RAISE EXCEPTION 'COMMIT verification failed.';
    END IF;
END;
$$;


-- ============================================================
-- TEST 2: FAILED OPERATION USING ROLLBACK
-- ============================================================

BEGIN;

-- First operation succeeds.
INSERT INTO passenger_counting.puvs_tbl (
    puv_type,
    capacity
)
VALUES (
    'IT108_C3_ROLLBACK_STEP_20261202',
    1
);


-- Second operation deliberately violates CHECK constraint.
DO $$
DECLARE
    error_message TEXT;
BEGIN

    INSERT INTO passenger_counting.puvs_tbl (
        puv_type,
        capacity
    )
    VALUES (
        'IT108_C3_INVALID_PUV_20261202',
        -1
    );

    RAISE NOTICE 'UNEXPECTED: Invalid capacity was accepted.';

EXCEPTION
    WHEN check_violation THEN

        GET STACKED DIAGNOSTICS
            error_message = MESSAGE_TEXT;

        RAISE NOTICE
            'EXPECTED FAILURE: %',
            error_message;

END;
$$;


-- Undo the entire unfinished transaction.
-- This also removes the first successful INSERT.
ROLLBACK;


-- Verify rollback.
SELECT
    NOT EXISTS (
        SELECT 1
        FROM passenger_counting.puvs_tbl
        WHERE puv_type = 'IT108_C3_ROLLBACK_STEP_20261202'
    ) AS rollback_verified,

    NOT EXISTS (
        SELECT 1
        FROM passenger_counting.puvs_tbl
        WHERE puv_type = 'IT108_C3_INVALID_PUV_20261202'
    ) AS invalid_record_not_saved,

    EXISTS (
        SELECT 1
        FROM passenger_counting.puvs_tbl
        WHERE puv_type = 'IT108_C3_COMMIT_DEMO_20261202'
    ) AS commit_verified;


