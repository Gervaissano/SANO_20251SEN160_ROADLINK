--Names: Sano Gervais
--StudentId: 20251sen160
--group: c
--Project_name: Roadlink

SET SERVEROUTPUT ON;

DECLARE
    V_ROAD_USER       RL_USERS.USER_ID%TYPE;
    V_OFFICER         RL_USERS.USER_ID%TYPE;
    V_ADMIN           RL_USERS.USER_ID%TYPE;

    V_REPORT_ID       RL_REPORTS.REPORT_ID%TYPE;
    V_PENDING_COUNT   NUMBER;
    V_NOTIFICATION_ID RL_NOTIFICATIONS.NOTIFICATION_ID%TYPE;

    V_TESTS_PASSED    NUMBER := 0;

BEGIN
    SAVEPOINT ROADLINK_TEST_START;

    -- Find existing active test accounts.
    SELECT MIN(USER_ID)
    INTO V_ROAD_USER
    FROM RL_USERS
    WHERE USER_ROLE = 'ROAD_USER'
      AND IS_ACTIVE = 1;

    SELECT MIN(USER_ID)
    INTO V_OFFICER
    FROM RL_USERS
    WHERE USER_ROLE = 'TRANSPORT_OFFICER'
      AND IS_ACTIVE = 1;

    SELECT MIN(USER_ID)
    INTO V_ADMIN
    FROM RL_USERS
    WHERE USER_ROLE = 'ADMIN'
      AND IS_ACTIVE = 1;

    IF V_ROAD_USER IS NULL
       OR V_OFFICER IS NULL
       OR V_ADMIN IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20990,
            'Create active ROAD_USER, TRANSPORT_OFFICER and ADMIN accounts before testing.'
        );
    END IF;


    -- =====================================================
    -- TEST 1: SUBMIT REPORT
    -- =====================================================

    PKG_ROADLINK.PR_SUBMIT_REPORT(
        P_REPORTER_ID     => V_ROAD_USER,
        P_CATEGORY        => 'Flooding',
        P_LOCATION        => 'Kigali Test Road',
        P_DESCRIPTION     => 'Testing ROADLINK report submission.',
        P_ROAD_SEGMENT_ID => NULL,
        P_REPORT_ID       => V_REPORT_ID
    );

    DBMS_OUTPUT.PUT_LINE(
        'TEST 1 PASSED: Report submitted. ID = ' || V_REPORT_ID
    );

    V_TESTS_PASSED := V_TESTS_PASSED + 1;


    -- =====================================================
    -- TEST 2: CHECK REPORT STATUS
    -- =====================================================

    DECLARE
        V_STATUS RL_REPORTS.REPORT_STATUS%TYPE;
    BEGIN
        SELECT REPORT_STATUS
        INTO V_STATUS
        FROM RL_REPORTS
        WHERE REPORT_ID = V_REPORT_ID;

        IF V_STATUS <> 'PENDING' THEN
            RAISE_APPLICATION_ERROR(
                -20991,
                'New report should have PENDING status.'
            );
        END IF;

        DBMS_OUTPUT.PUT_LINE(
            'TEST 2 PASSED: New report is PENDING.'
        );

        V_TESTS_PASSED := V_TESTS_PASSED + 1;
    END;


    -- =====================================================
    -- TEST 3: DECIDE REPORT
    -- =====================================================

    PKG_ROADLINK.PR_DECIDE_REPORT(
        P_REPORT_ID  => V_REPORT_ID,
        P_OFFICER_ID => V_OFFICER,
        P_DECISION   => 'VERIFIED',
        P_COMMENTS   => 'Test verification completed.'
    );

    DBMS_OUTPUT.PUT_LINE(
        'TEST 3 PASSED: Report verified successfully.'
    );

    V_TESTS_PASSED := V_TESTS_PASSED + 1;


    -- =====================================================
    -- TEST 4: ADD ALTERNATIVE ROUTE
    -- =====================================================

    PKG_ROADLINK.PR_ADD_ROUTE(
        P_REPORT_ID      => V_REPORT_ID,
        P_TITLE          => 'Test Alternative Route',
        P_FROM_LOCATION  => 'Kigali Test Road',
        P_TO_LOCATION    => 'Alternative Test Road',
        P_INSTRUCTIONS   => 'Use the alternative test road.',
        P_CREATED_BY     => V_OFFICER
    );

    DBMS_OUTPUT.PUT_LINE(
        'TEST 4 PASSED: Alternative route created.'
    );

    V_TESTS_PASSED := V_TESTS_PASSED + 1;


    -- =====================================================
    -- TEST 5: MARK NOTIFICATION AS READ
    -- =====================================================

    SELECT MIN(NOTIFICATION_ID)
    INTO V_NOTIFICATION_ID
    FROM RL_NOTIFICATIONS
    WHERE USER_ID = V_ADMIN
      AND REPORT_ID = V_REPORT_ID;

    IF V_NOTIFICATION_ID IS NOT NULL THEN

        PKG_ROADLINK.PR_MARK_NOTIFICATION_READ(
            P_NOTIFICATION_ID => V_NOTIFICATION_ID,
            P_USER_ID         => V_ADMIN
        );

        DBMS_OUTPUT.PUT_LINE(
            'TEST 5 PASSED: Administrator notification marked as read.'
        );

        V_TESTS_PASSED := V_TESTS_PASSED + 1;

    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'TEST 5 SKIPPED: No administrator notification was generated.'
        );
    END IF;


    -- =====================================================
    -- TEST 6: PENDING REPORT COUNT FUNCTION
    -- =====================================================

    V_PENDING_COUNT :=
        PKG_ROADLINK.FN_PENDING_REPORT_COUNT(V_OFFICER);

    DBMS_OUTPUT.PUT_LINE(
        'TEST 6 PASSED: Pending report count = ' ||
        V_PENDING_COUNT
    );

    V_TESTS_PASSED := V_TESTS_PASSED + 1;


    -- =====================================================
    -- TEST 7: INVALID DECISION
    -- =====================================================

    BEGIN
        PKG_ROADLINK.PR_DECIDE_REPORT(
            P_REPORT_ID  => V_REPORT_ID,
            P_OFFICER_ID => V_OFFICER,
            P_DECISION   => 'INVALID',
            P_COMMENTS   => 'Invalid test decision.'
        );

        RAISE_APPLICATION_ERROR(
            -20992,
            'Invalid decision was unexpectedly accepted.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20011 THEN
                DBMS_OUTPUT.PUT_LINE(
                    'TEST 7 PASSED: Invalid decision correctly rejected.'
                );
                V_TESTS_PASSED := V_TESTS_PASSED + 1;
            ELSE
                RAISE;
            END IF;
    END;


    DBMS_OUTPUT.PUT_LINE('--------------------------------');
    DBMS_OUTPUT.PUT_LINE(
        'TOTAL TESTS PASSED: ' || V_TESTS_PASSED
    );
    DBMS_OUTPUT.PUT_LINE('--------------------------------');

    -- Undo test data. Keep your original records unchanged.
    ROLLBACK TO ROADLINK_TEST_START;

    DBMS_OUTPUT.PUT_LINE(
        'TEST DATA ROLLED BACK SUCCESSFULLY.'
    );

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO ROADLINK_TEST_START;
        DBMS_OUTPUT.PUT_LINE(
            'TEST FAILED: ' || SQLERRM
        );
        RAISE;
END;
/
