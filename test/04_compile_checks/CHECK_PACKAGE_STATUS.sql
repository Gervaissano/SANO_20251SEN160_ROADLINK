--Names: Sano Gervais
--StudentId: 20251sen160
--group: c
--Project_name: Roadlink

SET SERVEROUTPUT ON;

-- =========================================================
-- 1. CHECK PACKAGE STATUS
-- =========================================================

SELECT
    OBJECT_NAME,
    OBJECT_TYPE,
    STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME = 'PKG_ROADLINK'
ORDER BY OBJECT_TYPE;
