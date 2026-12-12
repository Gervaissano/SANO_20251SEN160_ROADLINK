--Names: Sano Gervais
--StudentId: 20251sen160
--group: c
--Project_name: Roadlink


CREATE OR REPLACE PROCEDURE PR_UPDATE_REPORT_STATUS (
    P_REPORT_ID IN NUMBER,
    P_ADMIN_ID IN NUMBER,
    P_STATUS IN OUT VARCHAR2,
    P_MESSAGE OUT VARCHAR2
)
IS
    V_ROLE RL_USERS.USER_ROLE%TYPE;
    V_ACTIVE RL_USERS.IS_ACTIVE%TYPE;
    V_REPORTER_ID RL_REPORTS.REPORTER_ID%TYPE;
    V_NEW_STATUS RL_REPORTS.REPORT_STATUS%TYPE;

BEGIN
    SAVEPOINT RL_STATUS_START;

    P_MESSAGE := NULL;

    -- Validate requested status
    IF P_STATUS IS NULL
       OR UPPER(TRIM(P_STATUS)) NOT IN
          ('PENDING', 'VERIFIED', 'REJECTED') THEN

        RAISE_APPLICATION_ERROR(
            -20081,
            'Status must be PENDING, VERIFIED or REJECTED.'
        );
    END IF;

    V_NEW_STATUS := UPPER(TRIM(P_STATUS));

    -- Validate administrator
    SELECT USER_ROLE, IS_ACTIVE
    INTO V_ROLE, V_ACTIVE
    FROM RL_USERS
    WHERE USER_ID = P_ADMIN_ID;

    IF V_ROLE <> 'ADMIN' OR V_ACTIVE <> 1 THEN
        RAISE_APPLICATION_ERROR(
            -20082,
            'Only active administrators can correct report statuses.'
        );
    END IF;

    -- Lock and retrieve report
    SELECT REPORTER_ID
    INTO V_REPORTER_ID
    FROM RL_REPORTS
    WHERE REPORT_ID = P_REPORT_ID
    FOR UPDATE;

    -- Update report status
    UPDATE RL_REPORTS
    SET REPORT_STATUS = V_NEW_STATUS,
        UPDATED_AT = CURRENT_TIMESTAMP
    WHERE REPORT_ID = P_REPORT_ID;

    -- Notify the reporter
    INSERT INTO RL_NOTIFICATIONS (
        USER_ID,
        REPORT_ID,
        MESSAGE
    )
    VALUES (
        V_REPORTER_ID,
        P_REPORT_ID,
        'The status of your ROADLINK report #' ||
        P_REPORT_ID || ' was updated to ' || V_NEW_STATUS || '.'
    );

    -- Return the saved status through IN OUT
    P_STATUS := V_NEW_STATUS;

    P_MESSAGE :=
        'Report status successfully updated to ' || P_STATUS || '.';

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO RL_STATUS_START;
        RAISE_APPLICATION_ERROR(
            -20083,
            'Administrator or report record was not found.'
        );

    WHEN OTHERS THEN
        ROLLBACK TO RL_STATUS_START;

        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;

        RAISE_APPLICATION_ERROR(
            -20084,
            'Report status update failed: ' || SQLERRM
        );
END;
/
