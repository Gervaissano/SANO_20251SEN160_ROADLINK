-- =====================================================
-- FILE: 05_staging_load.sql
-- PURPOSE: Create staging tables for raw road data
-- =====================================================

-- DISTRICT staging table
CREATE TABLE STG_DISTRICT AS
SELECT *
FROM DISTRICT
WHERE 1 = 0;

-- SETTLEMENT staging table
CREATE TABLE STG_SETTLEMENT AS
SELECT *
FROM SETTLEMENT
WHERE 1 = 0;

-- ROAD_STATUS staging table
CREATE TABLE STG_ROAD_STATUS AS
SELECT *
FROM ROAD_STATUS
WHERE 1 = 0;

-- ROAD_TYPE staging table
CREATE TABLE STG_ROAD_TYPE AS
SELECT *
FROM ROAD_TYPE
WHERE 1 = 0;

-- ROAD_SOURCE staging table
CREATE TABLE STG_ROAD_SOURCE AS
SELECT *
FROM ROAD_SOURCE
WHERE 1 = 0;

-- ROAD_SEGMENT staging table
CREATE TABLE STG_ROAD_SEGMENT AS
SELECT *
FROM ROAD_SEGMENT
WHERE 1 = 0;

-- Check that staging tables were created
SELECT TABLE_NAME
FROM USER_TABLES
WHERE TABLE_NAME LIKE 'STG\_%' ESCAPE '\'
ORDER BY TABLE_NAME;
