`Names: Sano Gervais`
`StudentId: 20251sen160`
`group: c`
`Project_name: Roadlink`

# ROADLINK – PL/SQL Design and Testing Documentation

## 1. Project Overview

ROADLINK is a road disruption reporting and transport coordination system. It allows road users to report road problems such as accidents, flooding, road construction, vehicle breakdowns, and blocked roads. Transport officers review submitted reports and either verify or reject them. Verified information helps road users understand road conditions and make better travel decisions.

The PL/SQL implementation will centralize important business rules in the Oracle database. This helps maintain consistent data, protects the integrity of records, and ensures that the same rules apply regardless of which application interface accesses the database.

The database objects will work with the ROADLINK operational tables, including:

- `RL_USERS`
- `RL_REPORTS`
- `RL_VERIFICATIONS`
- `RL_ROUTES`
- `RL_NOTIFICATIONS`

The original road dataset tables will remain available as the project's reference data.

---

## 2. Business Problems Solved by Procedures and Functions

The following subprograms are planned for ROADLINK.

### 2.1 `PR_SUBMIT_REPORT`

**Business problem:** Road users need a reliable way to submit road disruption reports. Reports must be stored with an initial pending status so that they can be reviewed by a transport officer.

**Database responsibility:** This procedure will validate the submitted information, create the report, assign its initial status, and create the necessary notification.

**Why database logic:** Report creation affects related database records. Keeping this operation in the database helps ensure that report submission follows the same rules and that related changes are handled consistently.

### 2.2 `PR_REVIEW_REPORT`

**Business problem:** Transport officers need to verify or reject submitted reports. Only authorized transport officers should make these decisions.

**Database responsibility:** This procedure will check the officer's role, confirm that the report exists and is awaiting review, record the decision, update the report status, and create a notification for the report owner.

**Why database logic:** Authorization and report-status rules protect important business data. Enforcing them in the database reduces the risk of unauthorized or inconsistent updates from different application interfaces.

### 2.3 `FN_PENDING_REPORT_COUNT`

**Business problem:** Administrators and transport officers need to know how many reports are waiting for review.

**Database responsibility:** This function will return the number of reports whose status is pending.

**Why database logic:** The function provides a reusable and consistent database calculation that can be used by dashboards and reports.

These names and responsibilities define the intended PL/SQL interface. The final implementation must match the actual table columns and constraints.

---

## 3. Handling Future Column Changes

The implementation will use Oracle's anchored declarations, such as `%TYPE` and `%ROWTYPE`, wherever appropriate.

For example, a variable that stores a report identifier should use the type of the corresponding table column rather than repeating a fixed data type.

This approach reduces maintenance when a column's data type or size changes. The PL/SQL code can inherit the updated definition from the table.

The code will also use explicit column lists in SQL statements. This makes the code safer and easier to maintain when tables are modified.

A column change may still require code changes if the business meaning, constraints, or query logic changes. Anchored declarations do not automatically solve every schema change.

---

## 4. Values That May Change in the Future

The following values may change as ROADLINK develops:

- Report statuses, such as `PENDING`, `VERIFIED`, and `REJECTED`.
- User roles, such as `ROAD_USER` and `TRANSPORT_OFFICER`.
- Notification message templates.
- Other configurable business rules, such as report-review limits.

These values should not be repeated throughout the PL/SQL code.

ROADLINK will store configurable values in a database configuration or lookup table. Procedures will retrieve the required values from that table.

This makes future changes easier because an authorized administrator can update configuration data without changing every procedure.

---

## 5. Oracle Errors and User-Friendly Messages

Each subprogram will handle expected errors and return clear messages that explain what went wrong.

Examples include:

| Situation | Oracle error or application error | User-friendly message |
|---|---|---|
| Required input is missing | `-20001` | Please provide all required report information. |
| Report does not exist | `-20002` | The selected report could not be found. |
| User is not a transport officer | `-20003` | You are not authorized to review reports. |
| Report has already been reviewed | `-20004` | This report has already been reviewed. |
| Invalid review decision | `-20005` | Please select a valid review decision. |
| Duplicate record | `DUP_VAL_ON_INDEX` | This record already exists. |
| Invalid database reference | `ORA-02291` | The selected related record does not exist. |
| Unexpected database error | `WHEN OTHERS` | The operation could not be completed. Please contact the system administrator. |

Application-specific errors will use Oracle's `RAISE_APPLICATION_ERROR` with error numbers between `-20000` and `-20999`.

Unexpected errors will be recorded for technical investigation while users receive a clear and non-technical message.

---

## 6. Transaction and COMMIT Responsibility

The ROADLINK PL/SQL procedures will not issue `COMMIT` statements internally.

The application or program that calls a procedure will control the transaction.

This approach is important because one business operation may involve several database changes. For example, submitting a report may insert a report record and a notification record.

If one operation fails, the calling program can issue `ROLLBACK` so that incomplete changes are not saved.

The calling program will issue `COMMIT` only after all required operations succeed.

This design gives the application control over the complete business transaction.

---

## 7. Window Functions and Their Business Meaning

ROADLINK will use Oracle analytic functions to understand report activity and road disruption patterns.

### 7.1 `ROW_NUMBER()`

This function can rank reports by their submission date, for example, to identify the latest report for each road segment.

**Business meaning:** It identifies the most recent report for each road segment.

**Possible decision:** Transport officers can prioritize checking the latest information before making a decision.

### 7.2 `COUNT() OVER (PARTITION BY ...)`

This function can count reports for each road segment without combining the individual report rows.

**Business meaning:** It shows how many reports have been submitted for each road segment.

**Possible decision:** Transport officers can identify road segments receiving many reports and investigate them.

### 7.3 `LAG()`

This function can compare a report's submission date with the previous report for the same road segment.

**Business meaning:** It helps identify the time between consecutive reports.

**Possible decision:** Officers can identify locations with repeated disruption reports and consider whether further investigation is needed.

These analytical results support decision-making. They do not automatically verify reports or change road statuses.

---

## 8. Proving That Database Objects Compiled Successfully

After creating the procedures, function, package specification, and package body, the project will check Oracle's compilation information.

The following query will show the status of the relevant objects:

```sql
SELECT
    OBJECT_NAME,
    OBJECT_TYPE,
    STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME IN (
    'PKG_ROADLINK',
    'PR_SUBMIT_REPORT',
    'PR_REVIEW_REPORT',
    'FN_PENDING_REPORT_COUNT'
)
ORDER BY OBJECT_TYPE, OBJECT_NAME;
```

To inspect compilation errors, the project will use:

```sql
SELECT
    NAME,
    TYPE,
    LINE,
    POSITION,
    TEXT
FROM USER_ERRORS
ORDER BY NAME, SEQUENCE;
```

A successful compilation should show `VALID` for each created object and no compilation errors for those objects.

---

## 9. Naming Conventions

ROADLINK will use the following naming conventions:

| Database item | Naming convention | Example |
|---|---|---|
| Procedures | `PR_` | `PR_SUBMIT_REPORT` |
| Functions | `FN_` | `FN_PENDING_REPORT_COUNT` |
| Packages | `PKG_` | `PKG_ROADLINK` |
| Cursors | `CUR_` | `CUR_PENDING_REPORTS` |
| Exceptions | `EX_` | `EX_INVALID_DECISION` |
| Parameters | `P_` | `P_REPORT_ID` |
| Local variables | `V_` | `V_REPORT_STATUS` |
| Constants | `C_` | `C_PENDING_STATUS` |

A consistent naming convention makes the code easier to read, review, debug, and maintain. It also helps developers distinguish parameters, local variables, procedures, functions, and database objects.

---

# Testing Questions and Test Strategy

## 10. Normal Input Testing

Normal input tests will check that valid ROADLINK operations work correctly.

Examples include:

- A road user submits a report with all required information.
- A transport officer verifies a pending report.
- A transport officer rejects a pending report with a reason.
- The pending-report function returns the correct number of pending reports.

**Expected result:** The operation succeeds, the correct records are created or updated, and the function returns the expected count.

## 11. Edge Case Testing

Edge cases will check values at the boundaries of ROADLINK's business rules.

Examples include:

- A report description at the maximum permitted length.
- A report with a valid but optional field left empty.
- Reviewing a report that has just been submitted.
- Checking the pending-report count when there are no pending reports.
- Attempting to review a report that has already been reviewed.

**Expected result:** Valid boundary values are accepted, while values outside the business rules are rejected with understandable messages.

## 12. Invalid Input Testing

Invalid input tests will verify that the system rejects operations that could damage data or violate business rules.

Examples include:

- Submitting a report without required information.
- Reviewing a report using an unknown report identifier.
- Attempting to review a report as a road user.
- Submitting an unsupported review decision.
- Attempting to review an already reviewed report.

**Expected result:** The procedure raises the appropriate application error and does not save an invalid operation.

## 13. Recording Test Results

Every test will be recorded with:

- Test ID.
- Subprogram name.
- Test description.
- Input values.
- Expected result.
- Actual result.
- Pass or fail status.
- Date of execution.

The results will be stored in a test-results document or table and supported by Oracle SQL Developer screenshots.

The screenshots should show the executed test, its result, and the active Oracle Pluggable Database (PDB) name.

## 14. Proving Transaction Rollback

A transaction rollback test will prove that incomplete operations do not leave partial data in ROADLINK.

For example, the test can:

1. Record the number of reports and notifications before the test.
2. Start a report-submission operation.
3. Cause a controlled failure before all related operations finish.
4. Execute `ROLLBACK` in the calling program.
5. Check the report and notification records again.

**Expected result:** The database should contain no partial changes from the failed transaction.

This test demonstrates that transaction control is handled by the calling program and that related operations are rolled back together.

---

## 15. Final Quality Requirements

Before submission, the ROADLINK PL/SQL implementation must satisfy these requirements:

- All procedures and functions must compile successfully.
- All business rules must be enforced.
- Unauthorized report reviews must be rejected.
- Invalid inputs must produce understandable errors.
- Procedures must not commit transactions internally.
- Valid operations must save the correct records when the caller commits.
- Failed operations must be reversible using rollback.
- Analytic queries must produce meaningful results.
- Every procedure and function must have normal, edge-case, and invalid-input tests.
- Test evidence must include screenshots showing the PDB name.

The implementation will be considered complete when the code, test results, and documentation agree with one another.
