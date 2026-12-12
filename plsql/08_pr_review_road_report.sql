--Names: Sano Gervais
--StudentId: 20251sen160
--group: c
--Project_name: Roadlink



CREATE OR REPLACE PROCEDURE PR_REVIEW_ROAD_REPORT (
    P_REPORT_ID IN NUMBER,
    P_OFFICER_ID IN NUMBER,
    P_DECISION IN VARCHAR2,
    P_COMMENTS IN VARCHAR2,
    P_MESSAGE OUT VARCHAR2
)
IS
    V_ROLE RL_USERS.USER_ROLE%TYPE;
    V_ACTIVE RL_USERS.IS_ACTIVE%TYPE;
    V_REPORTER_ID RL_REPORTS.REPORTER_ID%TYPE;
    V_STATUS RL_REPORTS.REPORT_STATUS%TYPE;

BEGIN
    SAVEPOINT RL_REVIEW_START;

    P_MESSAGE := NULL;

    -- Validate decision
    IF P_DECISION IS NULL
       OR UPPER(TRIM(P_DECISION)) NOT IN ('VERIFIED', 'REJECTED') THEN

        RAISE_APPLICATION_ERROR(
            -20061,
            'Decision must be VERIFIED or REJECTED.'
        );
    END IF;

    -- Validate officer
    SELECT USER_ROLE, IS_ACTIVE
    INTO V_ROLE, V_ACTIVE
    FROM RL_USERS
    WHERE USER_ID = P_OFFICER_ID;

    IF V_ROLE <> 'TRANSPORT_OFFICER' OR V_ACTIVE <> 1 THEN
        RAISE_APPLICATION_ERROR(
            -20062,
            'Only active transport officers can review reports.'
        );
    END IF;

    -- Retrieve report
    SELECT REPORTER_ID, REPORT_STATUS
    INTO V_REPORTER_ID, V_STATUS
    FROM RL_REPORTS
    WHERE REPORT_ID = P_REPORT_ID
    FOR UPDATE;

    IF V_STATUS <> 'PENDING' THEN
        RAISE_APPLICATION_ERROR(
            -20063,
            'This report has already been reviewed.'
        );
    END IF;

    -- Update report status
    UPDATE RL_REPORTS
    SET REPORT_STATUS = UPPER(TRIM(P_DECISION)),
        UPDATED_AT = CURRENT_TIMESTAMP
    WHERE REPORT_ID = P_REPORT_ID;

    -- Save verification history
    INSERT INTO RL_VERIFICATIONS (
        REPORT_ID,
        OFFICER_ID,
        DECISION,
        COMMENTS
    )
    VALUES (
        P_REPORT_ID,
        P_OFFICER_ID,
        UPPER(TRIM(P_DECISION)),
        P_COMMENTS
    );

    -- Notify the original reporter
    INSERT INTO RL_NOTIFICATIONS (
        USER_ID,
        REPORT_ID,
        MESSAGE
    )
    VALUES (
        V_REPORTER_ID,
        P_REPORT_ID,
        'Your ROADLINK report #' || P_REPORT_ID ||
        ' was ' || LOWER(TRIM(P_DECISION)) || '.'
    );

    P_MESSAGE :=
        'Report #' || P_REPORT_ID ||
        ' successfully ' || LOWER(TRIM(P_DECISION)) || '.';

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO RL_REVIEW_START;
        RAISE_APPLICATION_ERROR(
            -20064,
            'The report or transport officer account was not found.'
        );

    WHEN OTHERS THEN
        ROLLBACK TO RL_REVIEW_START;

        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;

        RAISE_APPLICATION_ERROR(
            -20065,
            'Report review failed: ' || SQLERRM
        );
END;
/
