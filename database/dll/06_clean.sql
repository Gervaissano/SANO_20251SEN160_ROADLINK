
-- =====================================================
-- FILE: 06_clean.sql
-- PURPOSE: Clean and validate staging data
-- =====================================================

-- 1. Remove unnecessary spaces
UPDATE STG_ROAD_SEGMENT
SET
    ROAD_NAME = TRIM(ROAD_NAME),
    DISTRICT_NAME = TRIM(DISTRICT_NAME),
    SETTLEMENT_NAME = TRIM(SETTLEMENT_NAME),
    STATUS_NAME = TRIM(STATUS_NAME),
    TYPE_NAME = TRIM(TYPE_NAME),
    SOURCE_NAME = TRIM(SOURCE_NAME),
    START_LOCATION = TRIM(START_LOCATION),
    END_LOCATION = TRIM(END_LOCATION);

-- 2. Convert empty text values to NULL
UPDATE STG_ROAD_SEGMENT
SET
    ROAD_NAME = NULLIF(ROAD_NAME, ''),
    DISTRICT_NAME = NULLIF(DISTRICT_NAME, ''),
    SETTLEMENT_NAME = NULLIF(SETTLEMENT_NAME, ''),
    STATUS_NAME = NULLIF(STATUS_NAME, ''),
    TYPE_NAME = NULLIF(TYPE_NAME, ''),
    SOURCE_NAME = NULLIF(SOURCE_NAME, ''),
    START_LOCATION = NULLIF(START_LOCATION, ''),
    END_LOCATION = NULLIF(END_LOCATION, '');

-- 3. Standardize names
UPDATE STG_ROAD_SEGMENT
SET
    DISTRICT_NAME = INITCAP(DISTRICT_NAME),
    SETTLEMENT_NAME = INITCAP(SETTLEMENT_NAME),
    STATUS_NAME = INITCAP(STATUS_NAME),
    TYPE_NAME = INITCAP(TYPE_NAME),
    SOURCE_NAME = INITCAP(SOURCE_NAME);

-- 4. Identify invalid records
UPDATE STG_ROAD_SEGMENT
SET
    LOAD_STATUS = 'REJECTED',
    ERROR_MESSAGE =
        CASE
            WHEN ROAD_NAME IS NULL
                THEN 'Missing road name'
            WHEN DISTRICT_NAME IS NULL
                THEN 'Missing district'
            WHEN SETTLEMENT_NAME IS NULL
                THEN 'Missing settlement'
            WHEN STATUS_NAME IS NULL
                THEN 'Missing road status'
            WHEN TYPE_NAME IS NULL
                THEN 'Missing road type'
            WHEN SOURCE_NAME IS NULL
                THEN 'Missing road source'
            WHEN LENGTH_KM IS NULL
                THEN 'Missing road length'
            WHEN NOT REGEXP_LIKE(
                TRIM(LENGTH_KM),
                '^[0-9]+([.][0-9]+)?$'
            )
                THEN 'Invalid road length format'
            WHEN TO_NUMBER(LENGTH_KM DEFAULT NULL ON CONVERSION ERROR) < 0
                THEN 'Road length cannot be negative'
            ELSE 'Invalid record'
        END
WHERE
    ROAD_NAME IS NULL
    OR DISTRICT_NAME IS NULL
    OR SETTLEMENT_NAME IS NULL
    OR STATUS_NAME IS NULL
    OR TYPE_NAME IS NULL
    OR SOURCE_NAME IS NULL
    OR LENGTH_KM IS NULL
    OR NOT REGEXP_LIKE(
        TRIM(LENGTH_KM),
        '^[0-9]+([.][0-9]+)?$'
    )
    OR TO_NUMBER(LENGTH_KM DEFAULT NULL ON CONVERSION ERROR) < 0;

-- 5. Mark valid records
UPDATE STG_ROAD_SEGMENT
SET LOAD_STATUS = 'READY',
    ERROR_MESSAGE = NULL
WHERE LOAD_STATUS = 'NEW'
AND ROAD_NAME IS NOT NULL
AND DISTRICT_NAME IS NOT NULL
AND SETTLEMENT_NAME IS NOT NULL
AND STATUS_NAME IS NOT NULL
AND TYPE_NAME IS NOT NULL
AND SOURCE_NAME IS NOT NULL
AND LENGTH_KM IS NOT NULL
AND REGEXP_LIKE(
    TRIM(LENGTH_KM),
    '^[0-9]+([.][0-9]+)?$'
)
AND TO_NUMBER(LENGTH_KM DEFAULT NULL ON CONVERSION ERROR) >= 0;

COMMIT;

-- 6. Review rejected records
SELECT
    STAGE_ID,
    ROAD_NAME,
    ERROR_MESSAGE,
    LOAD_STATUS
FROM STG_ROAD_SEGMENT
WHERE LOAD_STATUS = 'REJECTED';

-- 7. Count valid and rejected records
SELECT
    LOAD_STATUS,
    COUNT(*) AS TOTAL_RECORDS
FROM STG_ROAD_SEGMENT
GROUP BY LOAD_STATUS;
