-- ROADLINK foreign-key delete behaviour test plan.
-- IMPORTANT: The application schema is designed to preserve audit history.
-- Do not delete real users/reports. This script checks the configured rules.
-- A blocked parent deletion (ORA-02292) is expected for RESTRICT/NO ACTION FKs.

SELECT fk.TABLE_NAME CHILD_TABLE,
       fk.CONSTRAINT_NAME,
       fk.DELETE_RULE,
       pk.TABLE_NAME PARENT_TABLE
FROM USER_CONSTRAINTS fk
JOIN USER_CONSTRAINTS pk
  ON pk.CONSTRAINT_NAME = fk.R_CONSTRAINT_NAME
WHERE fk.CONSTRAINT_TYPE = 'R'
  AND fk.TABLE_NAME IN (
    'RL_REPORTS','RL_VERIFICATIONS','RL_ROUTES','RL_NOTIFICATIONS'
  )
ORDER BY pk.TABLE_NAME, fk.TABLE_NAME;

-- Safe test procedure:
-- 1. Create a disposable test user with a unique username.
-- 2. Create one test report for that user.
-- 3. Create a notification and (if suitable) a route tied to the test report.
-- 4. Attempt to delete the test parent user in a separate test transaction.
-- 5. If dependent rows exist and DELETE_RULE is NO ACTION, expect ORA-02292.
-- 6. ROLLBACK the test transaction.
--
-- Example only; run only if the columns match your installed schema:
--
-- SAVEPOINT cascade_test_start;
-- INSERT INTO RL_USERS
--   (FULL_NAME, USERNAME, EMAIL, PASSWORD_HASH, USER_ROLE)
-- VALUES
--   ('ROADLINK Cascade Test', 'RL_CASCADE_TEST_001', NULL,
--    'test-hash-not-for-login', 'ROAD_USER');
-- SELECT USER_ID FROM RL_USERS WHERE USERNAME='RL_CASCADE_TEST_001';
--
-- Use the returned USER_ID in the following inserts:
-- INSERT INTO RL_REPORTS
--   (REPORTER_ID, CATEGORY, AFFECTED_LOCATION, DESCRIPTION)
-- VALUES
--   (<TEST_USER_ID>, 'Other', 'TEST LOCATION',
--    'Disposable cascade test report');
--
-- After confirming child rows exist, try:
-- DELETE FROM RL_USERS WHERE USER_ID = <TEST_USER_ID>;
-- Expected with NO ACTION: ORA-02292.
-- ROLLBACK TO cascade_test_start;
--
-- Replace placeholders with numeric IDs. Do not include angle brackets in SQL.
