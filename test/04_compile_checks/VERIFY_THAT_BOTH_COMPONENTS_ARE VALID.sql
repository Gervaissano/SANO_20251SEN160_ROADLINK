--Names: Sano Gervais
--StudentId: 20251sen160
--group: c
--Project_name: Roadlink

-- =========================================================
-- 3. VERIFY THAT BOTH COMPONENTS ARE VALID
-- =========================================================

DECLARE
    V_SPEC_STATUS VARCHAR2(20);
    V_BODY_STATUS VARCHAR2(20);
BEGIN
    SELECT STATUS
    INTO V_SPEC_STATUS
    FROM USER_OBJECTS
    WHERE OBJECT_NAME = 'PKG_ROADLINK'
      AND OBJECT_TYPE = 'PACKAGE';

    SELECT STATUS
    INTO V_BODY_STATUS
    FROM USER_OBJECTS
    WHERE OBJECT_NAME = 'PKG_ROADLINK'
      AND OBJECT_TYPE = 'PACKAGE BODY';

    IF V_SPEC_STATUS = 'VALID'
       AND V_BODY_STATUS = 'VALID' THEN
        DBMS_OUTPUT.PUT_LINE(
            'SUCCESS: ROADLINK package compiled successfully.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'ERROR: Check the compilation errors.'
        );
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE(
            'ERROR: Package or package body has not been created.'
        );
END;
/
