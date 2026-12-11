--Names: Sano Gervais
--StudentId: 20251sen160
--group: c
--Project_name: Roadlink


-- 2. DISPLAY COMPILATION ERRORS
-- =========================================================

SELECT
    NAME,
    TYPE,
    LINE,
    POSITION,
    TEXT
FROM USER_ERRORS
WHERE NAME = 'PKG_ROADLINK'
ORDER BY SEQUENCE;
