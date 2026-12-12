--Names: Sano Gervais
--StudentId: 20251sen160
--group: c
--Project_name: Roadlink


SET SERVEROUTPUT ON;

DECLARE
    V_ROAD_USER_ID NUMBER;
    V_OFFICER_ID NUMBER;
    V_ADMIN_ID NUMBER;

    V_REPORT_ID NUMBER;
    V_ROUTE_ID NUMBER;

    V_NOTIFICATION_COUNT NUMBER;
    V_STATUS VARCHAR2(20);

    V_MESSAGE VARCHAR2(1000);

BEGIN
    SAVEPOINT RL_ALL_TESTS_START;

    -- Find active test accounts
    SELECT MIN(USER_ID)
    INTO V_ROAD_USER_ID
    FROM RL_USERS
    WHERE USER_ROLE = 'ROAD_USER'
      AND IS_ACTIVE = 1;

    SELECT MIN(USER_ID)
    INTO V_OFFICER_ID
    FROM RL_USERS
    WHERE USER_ROLE = 'TRANSPORT_OFFICER'
      AND IS_ACTIVE = 1;

    SELECT MIN(USER_ID)
    INTO V_ADMIN_ID
    FROM RL_USERS
    WHERE USER_ROLE = 'ADMIN'
      AND IS_ACTIVE = 1;

    IF V_ROAD_USER_ID IS NULL
       OR V_OFFICER_ID IS NULL
       OR V_ADMIN_ID IS NULL THEN

        RAISE_APPLICATION_ERROR(
            -20090,
            'Create active road user, officer and administrator accounts first.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE('STARTING ROADLINK TESTS');
    DBMS_OUTPUT.PUT_LINE('-------------------------------');

    -- TEST 1: NOTIFICATION PROCEDURE
    PR_NOTIFY_PENDING_REPORTS(
        P_BATCH_SIZE => 100,
        P_NOTIFICATIONS_CREATED => V_NOTIFICATION_COUNT
    );

    DBMS_OUTPUT.PUT_LINE(
        'TEST 1 PASS: Notification procedure. Notifications: '
        || V_NOTIFICATION_COUNT
    );

    -- TEST 2: SUBMIT ROAD REPORT
    PR_SUBMIT_ROAD_REPORT(
        P_REPORTER_ID => V_ROAD_USER_ID,
        P_CATEGORY => 'Flooding',
        P_LOCATION => 'Kigali Test Road',
        P_DESCRIPTION => 'Temporary ROADLINK procedure test.',
        P_REPORT_ID => V_REPORT_ID,
        P_MESSAGE => V_MESSAGE
    );

    DBMS_OUTPUT.PUT_LINE(
        'TEST 2 PASS: ' || V_MESSAGE
    );

    -- TEST 3: REVIEW ROAD REPORT
    PR_REVIEW_ROAD_REPORT(
        P_REPORT_ID => V_REPORT_ID,
        P_OFFICER_ID => V_OFFICER_ID,
        P_DECISION => 'VERIFIED',
        P_COMMENTS => 'Test verification.',
        P_MESSAGE => V_MESSAGE
    );

    DBMS_OUTPUT.PUT_LINE(
        'TEST 3 PASS: ' || V_MESSAGE
    );

    -- TEST 4: CREATE ALTERNATIVE ROUTE
    PR_CREATE_ALTERNATIVE_ROUTE(
        P_OFFICER_ID => V_OFFICER_ID,
        P_REPORT_ID => V_REPORT_ID,
        P_TITLE => 'Test Alternative Route',
        P_FROM_LOCATION => 'Kigali Test Road',
        P_TO_LOCATION => 'Kigali City Centre',
        P_INSTRUCTIONS => 'Use the alternative road.',
        P_ROUTE_ID => V_ROUTE_ID,
        P_MESSAGE => V_MESSAGE
    );

    DBMS_OUTPUT.PUT_LINE(
        'TEST 4 PASS: ' || V_MESSAGE
    );

    -- TEST 5: UPDATE STATUS USING IN OUT
    V_STATUS := 'PENDING';

    PR_UPDATE_REPORT_STATUS(
        P_REPORT_ID => V_REPORT_ID,
        P_ADMIN_ID => V_ADMIN_ID,
        P_STATUS => V_STATUS,
        P_MESSAGE => V_MESSAGE
    );

    DBMS_OUTPUT.PUT_LINE(
        'TEST 5 PASS: ' || V_MESSAGE
    );

    DBMS_OUTPUT.PUT_LINE(
        'IN OUT returned status: ' || V_STATUS
    );

    -- TEST 6: VERIFY FINAL DATABASE STATUS
    SELECT REPORT_STATUS
    INTO V_STATUS
    FROM RL_REPORTS
    WHERE REPORT_ID = V_REPORT_ID;

    IF V_STATUS = 'PENDING' THEN
        DBMS_OUTPUT.PUT_LINE(
            'TEST 6 PASS: Database status matches IN OUT result.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'TEST 6 FAIL: Database status does not match.'
        );
    END IF;

    -- Roll back all test changes
    ROLLBACK TO RL_ALL_TESTS_START;

    DBMS_OUTPUT.PUT_LINE('-------------------------------');
    DBMS_OUTPUT.PUT_LINE('ALL TEST DATA ROLLED BACK.');
    DBMS_OUTPUT.PUT_LINE('ROADLINK TESTS COMPLETED.');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO RL_ALL_TESTS_START;

        DBMS_OUTPUT.PUT_LINE(
            'TEST FAILED: ' || SQLERRM
        );

        RAISE;
END;
/
