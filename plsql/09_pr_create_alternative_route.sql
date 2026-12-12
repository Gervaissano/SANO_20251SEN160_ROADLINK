--Names: Sano Gervais
--StudentId: 20251sen160
--group: c
--Project_name: Roadlink


CREATE OR REPLACE PROCEDURE PR_CREATE_ALTERNATIVE_ROUTE (
    P_OFFICER_ID IN NUMBER,
    P_REPORT_ID IN NUMBER,
    P_TITLE IN VARCHAR2,
    P_FROM_LOCATION IN VARCHAR2,
    P_TO_LOCATION IN VARCHAR2,
    P_INSTRUCTIONS IN VARCHAR2,
    P_ROUTE_ID OUT NUMBER,
    P_MESSAGE OUT VARCHAR2
)
IS
    V_ROLE RL_USERS.USER_ROLE%TYPE;
    V_ACTIVE RL_USERS.IS_ACTIVE%TYPE;
    V_REPORT_ID RL_REPORTS.REPORT_ID%TYPE;

BEGIN
    SAVEPOINT RL_ROUTE_START;

    P_ROUTE_ID := NULL;
    P_MESSAGE := NULL;

    -- Validate required fields
    IF P_OFFICER_ID IS NULL
       OR TRIM(P_TITLE) IS NULL
       OR TRIM(P_FROM_LOCATION) IS NULL
       OR TRIM(P_TO_LOCATION) IS NULL THEN

        RAISE_APPLICATION_ERROR(
            -20071,
            'Officer, title, starting point and destination are required.'
        );
    END IF;

    -- Validate officer account
    SELECT USER_ROLE, IS_ACTIVE
    INTO V_ROLE, V_ACTIVE
    FROM RL_USERS
    WHERE USER_ID = P_OFFICER_ID;

    IF V_ROLE <> 'TRANSPORT_OFFICER' OR V_ACTIVE <> 1 THEN
        RAISE_APPLICATION_ERROR(
            -20072,
            'Only active transport officers can create routes.'
        );
    END IF;

    -- Validate optional report ID
    IF P_REPORT_ID IS NOT NULL THEN

        SELECT REPORT_ID
        INTO V_REPORT_ID
        FROM RL_REPORTS
        WHERE REPORT_ID = P_REPORT_ID;

    END IF;

    -- Insert alternative route
    INSERT INTO RL_ROUTES (
        REPORT_ID,
        ROUTE_TITLE,
        FROM_LOCATION,
        TO_LOCATION,
        INSTRUCTIONS,
        CREATED_BY
    )
    VALUES (
        P_REPORT_ID,
        TRIM(P_TITLE),
        TRIM(P_FROM_LOCATION),
        TRIM(P_TO_LOCATION),
        P_INSTRUCTIONS,
        P_OFFICER_ID
    )
    RETURNING ROUTE_ID INTO P_ROUTE_ID;

    P_MESSAGE :=
        'Alternative route created successfully. Route ID: ' ||
        P_ROUTE_ID;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO RL_ROUTE_START;
        RAISE_APPLICATION_ERROR(
            -20073,
            'Officer account or related report was not found.'
        );

    WHEN OTHERS THEN
        ROLLBACK TO RL_ROUTE_START;

        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        END IF;

        RAISE_APPLICATION_ERROR(
            -20074,
            'Alternative route creation failed: ' || SQLERRM
        );
END;
/
