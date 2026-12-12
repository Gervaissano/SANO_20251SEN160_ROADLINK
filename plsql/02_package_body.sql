--Names: Sano Gervais
--StudentId: 20251sen160
--group: c
--Project_name: Roadlink


CREATE OR REPLACE PACKAGE BODY PKG_ROADLINK AS

    ----------------------------------------------------------------
    -- PROCEDURE 1: SUBMIT REPORT
    ----------------------------------------------------------------
    PROCEDURE PR_SUBMIT_REPORT (
        P_REPORTER_ID       IN RL_REPORTS.REPORTER_ID%TYPE,
        P_CATEGORY          IN RL_REPORTS.CATEGORY%TYPE,
        P_LOCATION          IN RL_REPORTS.AFFECTED_LOCATION%TYPE,
        P_DESCRIPTION       IN RL_REPORTS.DESCRIPTION%TYPE,
        P_ROAD_SEGMENT_ID   IN RL_REPORTS.ROAD_SEGMENT_ID%TYPE,
        P_REPORT_ID         OUT RL_REPORTS.REPORT_ID%TYPE
    )
    IS
        V_ROLE       RL_USERS.USER_ROLE%TYPE;
        V_ACTIVE     RL_USERS.IS_ACTIVE%TYPE;
    BEGIN
        IF P_CATEGORY IS NULL
           OR P_LOCATION IS NULL
           OR P_DESCRIPTION IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20001,
                'Category, location and description are required.'
            );
        END IF;

        SELECT USER_ROLE, IS_ACTIVE
        INTO V_ROLE, V_ACTIVE
        FROM RL_USERS
        WHERE USER_ID = P_REPORTER_ID;

        IF V_ACTIVE <> 1 OR V_ROLE <> 'ROAD_USER' THEN
            RAISE_APPLICATION_ERROR(
                -20002,
                'Only active road users can submit reports.'
            );
        END IF;

        INSERT INTO RL_REPORTS (
            REPORTER_ID,
            ROAD_SEGMENT_ID,
            CATEGORY,
            AFFECTED_LOCATION,
            DESCRIPTION,
            REPORT_STATUS,
            CREATED_AT,
            UPDATED_AT
        )
        VALUES (
            P_REPORTER_ID,
            P_ROAD_SEGMENT_ID,
            TRIM(P_CATEGORY),
            TRIM(P_LOCATION),
            P_DESCRIPTION,
            'PENDING',
            CURRENT_TIMESTAMP,
            CURRENT_TIMESTAMP
        )
        RETURNING REPORT_ID INTO P_REPORT_ID;

        -- Notify all active administrators.
        INSERT INTO RL_NOTIFICATIONS (
            USER_ID,
            REPORT_ID,
            MESSAGE,
            IS_READ,
            CREATED_AT
        )
        SELECT
            USER_ID,
            P_REPORT_ID,
            'New ROADLINK report #' || P_REPORT_ID ||
            ' is awaiting review.',
            0,
            CURRENT_TIMESTAMP
        FROM RL_USERS
        WHERE USER_ROLE = 'ADMIN'
          AND IS_ACTIVE = 1;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(
                -20003,
                'The reporting user does not exist.'
            );

        WHEN VALUE_ERROR THEN
            RAISE_APPLICATION_ERROR(
                -20004,
                'Invalid report data. Check the supplied values and lengths.'
            );

        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20999 AND -20000 THEN
                RAISE;
            END IF;
            RAISE_APPLICATION_ERROR(
                -20005,
                'Report submission failed: ' || SQLERRM
            );
    END PR_SUBMIT_REPORT;


    ----------------------------------------------------------------
    -- PROCEDURE 2: DECIDE REPORT
    ----------------------------------------------------------------
    PROCEDURE PR_DECIDE_REPORT (
        P_REPORT_ID     IN RL_REPORTS.REPORT_ID%TYPE,
        P_OFFICER_ID    IN RL_VERIFICATIONS.OFFICER_ID%TYPE,
        P_DECISION      IN RL_VERIFICATIONS.DECISION%TYPE,
        P_COMMENTS      IN RL_VERIFICATIONS.COMMENTS%TYPE
    )
    IS
        V_ROLE       RL_USERS.USER_ROLE%TYPE;
        V_ACTIVE     RL_USERS.IS_ACTIVE%TYPE;
        V_REPORTER   RL_REPORTS.REPORTER_ID%TYPE;
        V_STATUS     RL_REPORTS.REPORT_STATUS%TYPE;
    BEGIN
        IF P_DECISION NOT IN ('VERIFIED', 'REJECTED')
           OR P_DECISION IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20011,
                'Decision must be VERIFIED or REJECTED.'
            );
        END IF;

        SELECT USER_ROLE, IS_ACTIVE
        INTO V_ROLE, V_ACTIVE
        FROM RL_USERS
        WHERE USER_ID = P_OFFICER_ID;

        IF V_ROLE <> 'TRANSPORT_OFFICER'
           OR V_ACTIVE <> 1 THEN
            RAISE_APPLICATION_ERROR(
                -20012,
                'Only active transport officers can review reports.'
            );
        END IF;

        -- Lock the report while the decision is being processed.
        BEGIN
            SELECT REPORTER_ID, REPORT_STATUS
            INTO V_REPORTER, V_STATUS
            FROM RL_REPORTS
            WHERE REPORT_ID = P_REPORT_ID
            FOR UPDATE;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(
                    -20013,
                    'The requested report does not exist.'
                );
        END;

        IF V_STATUS <> 'PENDING' THEN
            RAISE_APPLICATION_ERROR(
                -20014,
                'This report has already been reviewed.'
            );
        END IF;

        UPDATE RL_REPORTS
        SET REPORT_STATUS = P_DECISION,
            UPDATED_AT = CURRENT_TIMESTAMP
        WHERE REPORT_ID = P_REPORT_ID;

        INSERT INTO RL_VERIFICATIONS (
            REPORT_ID,
            OFFICER_ID,
            DECISION,
            COMMENTS,
            DECIDED_AT
        )
        VALUES (
            P_REPORT_ID,
            P_OFFICER_ID,
            P_DECISION,
            P_COMMENTS,
            CURRENT_TIMESTAMP
        );

        INSERT INTO RL_NOTIFICATIONS (
            USER_ID,
            REPORT_ID,
            MESSAGE,
            IS_READ,
            CREATED_AT
        )
        VALUES (
            V_REPORTER,
            P_REPORT_ID,
            'Your ROADLINK report #' || P_REPORT_ID ||
            ' was ' || LOWER(P_DECISION) || '.',
            0,
            CURRENT_TIMESTAMP
        );

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(
                -20015,
                'The transport officer does not exist.'
            );

        WHEN VALUE_ERROR THEN
            RAISE_APPLICATION_ERROR(
                -20016,
                'Invalid verification data.'
            );

        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20999 AND -20000 THEN
                RAISE;
            END IF;
            RAISE_APPLICATION_ERROR(
                -20017,
                'Report review failed: ' || SQLERRM
            );
    END PR_DECIDE_REPORT;


    ----------------------------------------------------------------
    -- PROCEDURE 3: ADD ALTERNATIVE ROUTE
    ----------------------------------------------------------------
    PROCEDURE PR_ADD_ROUTE (
        P_REPORT_ID       IN RL_ROUTES.REPORT_ID%TYPE,
        P_TITLE           IN RL_ROUTES.ROUTE_TITLE%TYPE,
        P_FROM_LOCATION   IN RL_ROUTES.FROM_LOCATION%TYPE,
        P_TO_LOCATION     IN RL_ROUTES.TO_LOCATION%TYPE,
        P_INSTRUCTIONS    IN RL_ROUTES.INSTRUCTIONS%TYPE,
        P_CREATED_BY      IN RL_ROUTES.CREATED_BY%TYPE
    )
    IS
        V_ROLE       RL_USERS.USER_ROLE%TYPE;
        V_ACTIVE     RL_USERS.IS_ACTIVE%TYPE;
    BEGIN
        IF P_TITLE IS NULL
           OR P_FROM_LOCATION IS NULL
           OR P_TO_LOCATION IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20021,
                'Route title, starting point and destination are required.'
            );
        END IF;

        SELECT USER_ROLE, IS_ACTIVE
        INTO V_ROLE, V_ACTIVE
        FROM RL_USERS
        WHERE USER_ID = P_CREATED_BY;

        IF V_ACTIVE <> 1
           OR V_ROLE NOT IN ('ADMIN', 'TRANSPORT_OFFICER') THEN
            RAISE_APPLICATION_ERROR(
                -20022,
                'Only active administrators or transport officers can add routes.'
            );
        END IF;

        INSERT INTO RL_ROUTES (
            REPORT_ID,
            ROUTE_TITLE,
            FROM_LOCATION,
            TO_LOCATION,
            INSTRUCTIONS,
            IS_ACTIVE,
            CREATED_BY,
            CREATED_AT
        )
        VALUES (
            P_REPORT_ID,
            TRIM(P_TITLE),
            TRIM(P_FROM_LOCATION),
            TRIM(P_TO_LOCATION),
            P_INSTRUCTIONS,
            1,
            P_CREATED_BY,
            CURRENT_TIMESTAMP
        );

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(
                -20023,
                'The route creator does not exist.'
            );

        WHEN VALUE_ERROR THEN
            RAISE_APPLICATION_ERROR(
                -20024,
                'Invalid route information or field length.'
            );

        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20999 AND -20000 THEN
                RAISE;
            END IF;
            RAISE_APPLICATION_ERROR(
                -20025,
                'Alternative route creation failed: ' || SQLERRM
            );
    END PR_ADD_ROUTE;


    ----------------------------------------------------------------
    -- PROCEDURE 4: MARK NOTIFICATION AS READ
    ----------------------------------------------------------------
    PROCEDURE PR_MARK_NOTIFICATION_READ (
        P_NOTIFICATION_ID IN RL_NOTIFICATIONS.NOTIFICATION_ID%TYPE,
        P_USER_ID         IN RL_NOTIFICATIONS.USER_ID%TYPE
    )
    IS
    BEGIN
        UPDATE RL_NOTIFICATIONS
        SET IS_READ = 1
        WHERE NOTIFICATION_ID = P_NOTIFICATION_ID
          AND USER_ID = P_USER_ID;

        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20031,
                'Notification not found or does not belong to this user.'
            );
        END IF;

    END PR_MARK_NOTIFICATION_READ;


    ----------------------------------------------------------------
    -- FUNCTION 5: COUNT PENDING REPORTS
    ----------------------------------------------------------------
    FUNCTION FN_PENDING_REPORT_COUNT (
        P_USER_ID IN RL_USERS.USER_ID%TYPE
    ) RETURN NUMBER
    IS
        V_ROLE       RL_USERS.USER_ROLE%TYPE;
        V_ACTIVE     RL_USERS.IS_ACTIVE%TYPE;
        V_COUNT      NUMBER;
    BEGIN
        SELECT USER_ROLE, IS_ACTIVE
        INTO V_ROLE, V_ACTIVE
        FROM RL_USERS
        WHERE USER_ID = P_USER_ID;

        IF V_ACTIVE <> 1
           OR V_ROLE NOT IN ('ADMIN', 'TRANSPORT_OFFICER') THEN
            RAISE_APPLICATION_ERROR(
                -20041,
                'Only active administrators and transport officers can view pending report totals.'
            );
        END IF;

        SELECT COUNT(*)
        INTO V_COUNT
        FROM RL_REPORTS
        WHERE REPORT_STATUS = 'PENDING';

        RETURN V_COUNT;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(
                -20042,
                'The requested user does not exist.'
            );
    END FN_PENDING_REPORT_COUNT;

END PKG_ROADLINK;
/
