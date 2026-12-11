--Names: Sano Gervais
--StudentId: 20251sen160
--group: c
--Project_name: Roadlink


SET SERVEROUTPUT ON;

DECLARE
    V_ROAD_USER RL_USERS.USER_ID%TYPE;
    V_OFFICER   RL_USERS.USER_ID%TYPE;

    V_REPORT_ID RL_REPORTS.REPORT_ID%TYPE;
    V_COUNT     NUMBER;

    V_FAILED    BOOLEAN := FALSE;

BEGIN
    SAVEPOINT ROADLINK_ROLLBACK_START;

    -- Find an active road user.
    SELECT MIN(USER_ID)
    INTO V_ROAD_USER
    FROM RL_USERS
    WHERE USER_ROLE = 'ROAD_USER'
      AND IS_ACTIVE = 1;

    -- Find an active transport officer.
    SELECT MIN(USER_ID)
    INTO V_OFFICER
    FROM RL_USERS
    WHERE USER_ROLE = 'TRANSPORT_OFFICER'
      AND IS_ACTIVE = 1;

    IF V_ROAD_USER IS NULL OR V_OFFICER IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20980,
            'Active road user and transport officer accounts are required.'
        );
    END IF;


    -- STEP 1: Submit a test report.
    PKG_ROADLINK.PR_SUBMIT_REPORT(
        P_REPORTER_ID     => V_ROAD_USER,
        P_CATEGORY        => 'Accident',
        P_LOCATION        => 'Rollback Test Location',
        P_DESCRIPTION     => 'This report is for transaction testing.',
        P_ROAD_SEGMENT_ID => NULL,
        P_REPORT_ID       => V_REPORT_ID
    );

    DBMS_OUTPUT.PUT_LINE(
        'STEP 1: Test report created. ID = ' || V_REPORT_ID
    );


    -- STEP 2: Attempt an invalid decision.
    BEGIN

        PKG_ROADLINK.PR_DECIDE_REPORT(
            P_REPORT_ID  => V_REPORT_ID,
            P_OFFICER_ID => V_OFFICER,
            P_DECISION   => 'WRONG_DECISION',
            P_COMMENTS   => 'Intentional failure.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20011 THEN
                V_FAILED := TRUE;

                DBMS_OUTPUT.PUT_LINE(
                    'STEP 2: Invalid decision rejected successfully.'
                );
            ELSE
                RAISE;
            END IF;
    END;


    -- STEP 3: Confirm that the operation failed.
    IF NOT V_FAILED THEN
        RAISE_APPLICATION_ERROR(
            -20981,
            'Expected failure did not occur.'
        );
    END IF;


    -- STEP 4: Roll back the complete test transaction.
    ROLLBACK TO ROADLINK_ROLLBACK_START;

    DBMS_OUTPUT.PUT_LINE(
        'STEP 3: Transaction rolled back.'
    );


    -- STEP 5: Confirm that the test report no longer exists.
    SELECT COUNT(*)
    INTO V_COUNT
    FROM RL_REPORTS
    WHERE REPORT_ID = V_REPORT_ID;

    IF V_COUNT = 0 THEN

        DBMS_OUTPUT.PUT_LINE(
            'STEP 4 PASSED: Test report does not exist after rollback.'
        );

    ELSE

        RAISE_APPLICATION_ERROR(
            -20982,
            'Rollback failed. Test report still exists.'
        );

    END IF;


    -- STEP 6: Confirm no verification record remains.
    SELECT COUNT(*)
    INTO V_COUNT
    FROM RL_VERIFICATIONS
    WHERE REPORT_ID = V_REPORT_ID;

    IF V_COUNT = 0 THEN

        DBMS_OUTPUT.PUT_LINE(
            'STEP 5 PASSED: No verification record remains.'
        );

    ELSE

        RAISE_APPLICATION_ERROR(
            -20983,
            'Unexpected verification record remains.'
        );

    END IF;


    DBMS_OUTPUT.PUT_LINE('--------------------------------');
    DBMS_OUTPUT.PUT_LINE(
        'ROLLBACK TEST COMPLETED SUCCESSFULLY.'
    );
    DBMS_OUTPUT.PUT_LINE('--------------------------------');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO ROADLINK_ROLLBACK_START;

        DBMS_OUTPUT.PUT_LINE(
            'ROLLBACK TEST FAILED: ' || SQLERRM
        );

        RAISE;
END;
/
