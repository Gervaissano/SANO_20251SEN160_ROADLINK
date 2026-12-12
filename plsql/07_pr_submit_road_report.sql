--Names: Sano Gervais
--StudentId: 20251sen160
--group: c
--Project_name: Roadlink


CREATE OR REPLACE PROCEDURE PR_SUBMIT_ROAD_REPORT (
    P_REPORTER_ID IN NUMBER,
    P_CATEGORY IN VARCHAR2,
    P_LOCATION IN VARCHAR2,
    P_DESCRIPTION IN VARCHAR2,
    P_REPORT_ID OUT NUMBER,
    P_MESSAGE OUT VARCHAR2
)
IS
    V_USER_ROLE RL_USERS.USER_ROLE%TYPE;
    V_ACTIVE RL_USERS.IS_ACTIVE%TYPE;

    SAVEPOINT_ERROR EXCEPTION;
BEGIN
    SAVEPOINT RL_SUBMIT_START;

    P_REPORT_ID := NULL;
    P_MESSAGE := NULL;

    -- Validate required inputs
    IF P_REPORTER_ID IS NULL
       OR TRIM(P_CATEGORY) IS NULL
       OR TRIM(P_LOCATION) IS NULL
       OR TRIM(P_DESCRIPTION) IS NULL THEN

        RAISE_APPLICATION_ERROR(
            -20051,
            'Reporter, category, location and description are required.'
        );
    END IF;

    -- Confirm that the reporter is an active road user
    SELECT USER_ROLE, IS_ACTIVE
    INTO V_USER_ROLE, V_ACTIVE
    FROM RL_USERS
    WHERE USER_ID = P_REPORTER_ID;

    IF V_USER_ROLE <> 'ROAD_USER' OR V_ACTIVE <> 1 THEN
        RAISE_APPLICATION_ERROR(
            -20052,
            'Only active road users can submit reports.'
        );
    END IF;

    -- Insert new report
    INSERT INTO RL_REPORTS (
        REPORTER_ID,
        CATEGORY,
        AFFECTED_LOCATION,
        DESCRIPTION
    )
    VALUES (
        P_REPORTER_ID,
        TRIM(P_CATEGORY),
        TRIM(P_LOCATION),
        TRIM(P_DESCRIPTION)
    )
    RETURNING REPORT_ID INTO P_REPORT_ID;

    -- Notify all active administrators
    INSERT INTO RL_NOTIFICATIONS (
        USER_ID,
        REPORT_ID,
        MESSAGE
    )
    SELECT
        USER_ID,
        P_REPORT_ID,
        'New ROADLINK report #' || P_REPORT_ID ||
        ' is awaiting review.'
    FROM RL_USERS
    WHERE USER_ROLE = 'ADMIN'
      AND IS_ACTIVE = 1;

    P_MESSAGE :=
        'Report submitted successfully. Report ID: ' ||
        P_REPORT_ID;

    -- Transaction is controlled by the caller.

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO RL_SUBMIT_START;
        RAISE_APPLICATION_ERROR(
            -20053,
            'The specified road user account does not exist.'
        );

    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO RL_SUBMIT_START;
        RAISE_APPLICATION_ERROR(
            -20054,
            'A duplicate record prevented report submission.'
        );

    WHEN OTHERS THEN
        ROLLBACK TO RL_SUBMIT_START;

        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;

        RAISE_APPLICATION_ERROR(
            -20055,
            'Report submission failed: ' || SQLERRM
        );
END;
/
