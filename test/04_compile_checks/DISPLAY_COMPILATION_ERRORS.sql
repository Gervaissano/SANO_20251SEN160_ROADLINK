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
