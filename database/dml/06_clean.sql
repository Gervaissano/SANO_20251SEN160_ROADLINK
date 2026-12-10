-- =====================================================
-- FILE: 06_clean.sql
-- PURPOSE: Check and clean staging data
-- =====================================================

-- 1. Check DISTRICT staging data
SELECT *
FROM STG_DISTRICT;

SELECT COUNT(*) AS TOTAL_DISTRICT_RECORDS
FROM STG_DISTRICT;

-- 2. Check SETTLEMENT staging data
SELECT *
FROM STG_SETTLEMENT;

SELECT COUNT(*) AS TOTAL_SETTLEMENT_RECORDS
FROM STG_SETTLEMENT;

-- 3. Check ROAD_STATUS staging data
SELECT *
FROM STG_ROAD_STATUS;

SELECT COUNT(*) AS TOTAL_ROAD_STATUS_RECORDS
FROM STG_ROAD_STATUS;

-- 4. Check ROAD_TYPE staging data
SELECT *
FROM STG_ROAD_TYPE;

SELECT COUNT(*) AS TOTAL_ROAD_TYPE_RECORDS
FROM STG_ROAD_TYPE;

-- 5. Check ROAD_SOURCE staging data
SELECT *
FROM STG_ROAD_SOURCE;

SELECT COUNT(*) AS TOTAL_ROAD_SOURCE_RECORDS
FROM STG_ROAD_SOURCE;

-- 6. Check ROAD_SEGMENT staging data
SELECT *
FROM STG_ROAD_SEGMENT;

SELECT COUNT(*) AS TOTAL_ROAD_SEGMENT_RECORDS
FROM STG_ROAD_SEGMENT;

-- 7. Check for NULL values in each table.
-- Review the actual columns and identify which fields
-- are required before deciding which records to remove.
