# ROADLINK --- Road Disruption Reporting and Transport Coordination System

> A web-based system for reporting road disruptions, verifying reports,
> and sharing alternative-route information.

## 1. Project identity

  -----------------------------------------------------------------------
  Item                                Details
  ----------------------------------- -----------------------------------
  Project title                       ROADLINK

  Full title                          Road Disruption Reporting and
                                      Transport Coordination System

  Project owner                       Sano Gervais

  Student ID                          `20251SEN160`

  Group                               **c**

  Course                              INSY 8311 --- Database Development
                                      with PL/SQL

  Instructor                          Eric Maniraguha

  Database                            Oracle Database 21c

  PDB / database service              **groupc_20261sen160_sano_roadlink**

  Application                         Web application

  Backend                             Node.js and Express

  Oracle connectivity                 `node-oracledb`

  Front end                           HTML, CSS and browser JavaScript

  AI integration                      Not included

  Development status                  In progress
  -----------------------------------------------------------------------

I am developing ROADLINK as my final-year Software Engineering project.
The system and documentation are being built and tested against my own
Oracle database. Features described as planned or pending below should
not be treated as completed until I have implemented and demonstrated
them.

## 2. Project overview

ROADLINK is intended to give road users a central place to report road
disruptions and help other users access verified information. Road users
can submit reports about accidents, flooding, road construction, vehicle
breakdowns and blocked roads. Authorized transport officers review
reports and record a verification decision. The system can then display
verified disruption information and alternative routes.

The project combines a web interface with Oracle Database and PL/SQL.
The web application provides the user-facing functions, while database
constraints, procedures and triggers enforce important business rules.

## 3. Problem statement

Road users may not know about accidents, flooding, road construction,
vehicle breakdowns or blocked roads before reaching an affected
location. This can cause avoidable delays, extra travel costs and
difficulty planning journeys. Information may also be scattered across
different communication channels, making it difficult for users to know
whether a report is reliable.

I am developing ROADLINK to provide a centralized reporting and
verification process. Road users submit disruption information,
authorized officers review it, and the system shares verified reports
and alternative-route information.

## 4. Objectives

### Main objective

To develop a web-based system that enables road users to report
transport disruptions and allows authorized officers to verify reports
and share updated road information.

### Specific objectives

1.  Provide registration and sign-in for road users and authorized
    staff.
2.  Allow road users to submit disruption reports with a category,
    location and description.
3.  Allow transport officers to verify or reject submitted reports.
4.  Display road disruption information and alternative routes.
5.  Store and manage application data in a relational Oracle database.
6.  Use PL/SQL procedures, functions, triggers and security controls to
    enforce database business rules.
7.  Maintain an audit trail for protected database operations and
    relevant decisions.

## 5. Data sources

### Primary geographic source

**Rwanda Road Network --- Rwanda Spatial Data Infrastructure**

-   Dataset/service: [Road Network Feature
    Layer](https://infrastructure.space.gov.rw/server/rest/services/Road_Network/FeatureServer/0)
-   Publisher: Rwanda Spatial Data Infrastructure / relevant public data
    authority.
-   Intended use: road-network reference information to support road
    identification and location-related features.
-   Licence: **\[Check the dataset item's metadata or publisher terms
    and record the exact licence here before submission.\]**
-   Dataset size: **\[Record the downloaded file size and/or feature
    count for the exact extract used.\]**

### Supporting geographic source

**Geofabrik --- OpenStreetMap Rwanda extract**

-   Source: [Rwanda OpenStreetMap
    extract](https://download.geofabrik.de/africa/rwanda.html)
-   Intended use: supporting road and geographic reference data where
    appropriate.
-   Licence: OpenStreetMap data is distributed under the Open Database
    License (ODbL); review the source's attribution and share-alike
    requirements before redistributing derived data.
-   Size used in this project: **\[Record the size of the exact
    downloaded extract; do not assume the current download size.\]**

### Application-generated data

ROADLINK also stores operational records created through the
application, including user accounts, disruption reports, verification
decisions, route information and notifications. These are application
records, not records supplied by the geographic dataset.

See [`data/dataset_card.md`](data/dataset_card.md) for the dataset
description, source, licence, download details, size, format, quality
observations and preparation notes. Complete the bracketed fields using
the exact dataset version used in the project.

## 6. Business process

I model the ROADLINK business process using **\[insert the actual
modelling tool, for example diagrams.net (draw.io)\]**.

The process covers these main activities:

1.  A road user signs in and submits a disruption report.
2.  The system stores the report with a pending status.
3.  A transport officer reviews the pending report.
4.  The officer verifies or rejects the report and records comments.
5.  The system stores the decision and creates a notification for the
    reporting user.
6.  Authorized staff can add alternative-route information.
7.  Users view available verified disruption reports and active
    alternative routes.

-   Phase I business-process diagram: **\[Add the published diagram
    URL\]**
-   Local diagram: **\[Add the repository path, for example
    `docs/business_process/roadlink_process.png`\]**

## 7. Database design

The project uses Oracle relational tables. The existing geographic
road-network dataset is kept separate from the operational tables used
by the web application.

### Operational tables currently referenced by the application

  -----------------------------------------------------------------------
  Table                               Purpose
  ----------------------------------- -----------------------------------
  `RL_USERS`                          Stores user accounts, password
                                      hashes, roles and account status.

  `RL_REPORTS`                        Stores road disruption reports and
                                      their review status.

  `RL_VERIFICATIONS`                  Stores officer decisions and
                                      comments on reports.

  `RL_ROUTES`                         Stores alternative-route
                                      information.

  `RL_NOTIFICATIONS`                  Stores notifications for users.
  -----------------------------------------------------------------------

The application code also refers to the existing `ROAD_SEGMENT` dataset
table for read-only inspection. The wider project data model includes
road-reference entities such as `DISTRICT`, `SETTLEMENT`, `ROAD_STATUS`,
`ROAD_TYPE`, `ROAD_SOURCE` and `ROAD_SEGMENT`, as established in the
earlier database-design work. Preserve the approved Phase II ERD and
extend it only when a genuinely new entity or relationship is required.

-   ERD image: [`docs/design/erd.png`](docs/design/ROADLINK_ERD.PNG) **\[Add the
    approved ERD file\]**
-   Data dictionary:
    [`docs/design/data_dictionary.md`](docs/design/data_dictionary.md)
-   Normalization notes:
    [`docs/design/normalization.md`](docs/design/normalization.md)

### Main application relationships

-   One user can submit many reports.
-   Each report is submitted by one user.
-   A report can have multiple verification records.
-   Each verification record is associated with the officer who made the
    decision.
-   A report can be associated with route information.
-   A user can receive many notifications.
-   A notification may refer to a report.

Confirm these relationships against the actual foreign-key constraints
in the Oracle schema and the approved ERD.

## 8. Application roles and functions

  -----------------------------------------------------------------------
  Role                                Main functions
  ----------------------------------- -----------------------------------
  Public visitor                      View verified public disruption
                                      information and active routes.

  Road user                           Register, sign in, submit reports
                                      and view personal notifications.

  Transport officer                   Review pending reports, verify or
                                      reject reports, and add alternative
                                      routes.

  Administrator                       Manage user accounts and inspect
                                      the existing road dataset, subject
                                      to assigned permissions.
  -----------------------------------------------------------------------

The current Node.js application uses Express routes to communicate with
Oracle. The browser does not connect directly to Oracle.

## 9. PL/SQL, triggers, auditing and security

PL/SQL is used to enforce database-side business rules. The web
interface must not be treated as a replacement for database enforcement:
a user who bypasses the browser and attempts a direct database operation
must still be subject to the Oracle rules.

### Trigger: route-date restriction

The project includes the route-change trigger `TR_CHECK_ROUTE_DATE` on
`RL_ROUTES`. Its intended purpose is to prevent route changes on dates
defined as forbidden by the database function `FN_IS_FORBIDDEN_DAY`.

The trigger should call the function using its actual declared
signature. If the function has no parameters, the call is
`FN_IS_FORBIDDEN_DAY` (or `FN_IS_FORBIDDEN_DAY()` where accepted by the
PL/SQL context); if it expects a date argument, pass the appropriate
date. Verify the function specification and trigger compilation status
in the project schema.

The intended user-facing error is:

> Employee changes to routes are not allowed today.

The application should display Oracle's clear application error to the
user. The database trigger remains the authoritative enforcement point.

### Other PL/SQL components

Document the actual names and locations of implemented procedures,
functions, packages, cursors and analytical queries here:

  -----------------------------------------------------------------------
  Component               Purpose                 Script location
  ----------------------- ----------------------- -----------------------
  Procedures              **\[List implemented    `plsql/procedures/`
                          procedures and what     
                          each does\]**           

  Functions               **\[List implemented    `plsql/functions/`
                          functions and return    
                          values\]**              

  Packages                **\[List implemented    `plsql/packages/`
                          packages and their      
                          public operations\]**   

  Triggers                Enforce database rules  `plsql/triggers/`
                          and/or record relevant  
                          changes.                

  Analytics               Queries and             `plsql/analytics/`
                          window-function         
                          analysis.               

  Audit queries           Retrieve audit events,  `queries/`
                          including denied        
                          attempts where          
                          configured.             
  -----------------------------------------------------------------------

### Security controls

-   Passwords are stored as bcrypt hashes, not plain text.
-   The application uses session-based sign-in.
-   Role checks protect privileged API endpoints.
-   SQL statements use bind variables for user-supplied values.
-   Database triggers enforce rules even when an operation is attempted
    outside the web interface.
-   Database users should receive only the privileges required for their
    responsibilities.
-   Connection passwords and session secrets are supplied through
    environment variables and must not be committed to GitHub.
-   Audit evidence should identify the database user, date/time, table,
    operation and outcome as required by the Phase VI task.

The audit trigger or audit mechanism must be tested to confirm whether
it records both permitted and denied attempts. A normal trigger that
raises an exception may roll back its own audit insert; use an
appropriate independent audit design (for example, an autonomous
transaction where justified) if denied attempts must persist. Document
and test the actual implementation rather than assuming it works.

## 10. Innovation --- live web interface connected to Oracle

My innovation is the ROADLINK web interface, built with Node.js,
Express, HTML, CSS and browser JavaScript, connected to Oracle Database
21c through `node-oracledb`.

The interface allows users to interact with operational database records
without using SQL Developer for routine tasks. It supports account
access, report submission, report review, route entry, notifications and
administrator user management according to role permissions.

The application calls the backend API. The backend executes
parameterized SQL against Oracle. PL/SQL triggers and database
privileges continue to enforce database rules, so the interface cannot
legitimately bypass those controls.

-   Innovation documentation:
    [`innovation/README.md`](innovation/README.md)
-   Innovation source: **\[Add the actual application source path\]**
-   Evidence screenshots:
    [`innovation/screenshots/`](innovation/screenshots/)

For the innovation demonstration, run the application against my own PDB
and show a live operation, the resulting database record, and a database
rule being enforced.

## 11. How to install and run

These instructions assume Node.js, the Oracle client requirements for
the installed `node-oracledb` mode, and access to the project Oracle PDB
are already available.

### Requirements

-   Node.js (use the version tested for this project).
-   Oracle Database 21c and the project PDB.
-   Oracle connectivity configured for `node-oracledb`.
-   Git.
-   SQL Developer or another Oracle SQL client for running and checking
    SQL scripts.

### 11.1 Clone the repository

``` bash
git clone <your-github-repository-url>
cd <your-project-folder>
```

### 11.2 Install Node.js dependencies

``` bash
npm install
```

The application uses packages including `express`, `express-session`,
`bcryptjs`, `oracledb` and `dotenv`. Ensure they are listed in
`package.json`.

### 11.3 Configure environment variables

Create a local `.env` file. Do not commit it.

``` env
PORT=3000
NODE_ENV=development
DB_USER=ROADLINK
DB_PASSWORD=<your_database_password>
DB_CONNECT_STRING=localhost:1521/<your_pdb_service_name>
SESSION_SECRET=<a_long_random_secret>
ADMIN_USERNAME=admin
ADMIN_PASSWORD=<a_strong_admin_password>
OFFICER_USERNAME=officer
OFFICER_PASSWORD=<a_strong_officer_password>
```

Use the actual database username and service name configured in your
environment. The values above are examples/placeholders, not
credentials.

### 11.4 Run database scripts in order

Run the repository's SQL scripts in the order documented below. Update
this list to match the real filenames in `database/setup/`.

1.  `database/setup/01_create_pdb.sql` --- create/configure the PDB, if
    this script is part of the supplied setup and you have the required
    administrative privileges.
2.  `database/setup/02_create_tablespaces.sql` --- create the project
    tablespaces, if required.
3.  `database/setup/03_create_users_and_grants.sql` --- create the
    project schema user and grant the minimum required privileges.
4.  Run the Phase II table, constraint and relationship scripts.
5.  Run the Phase IV data preparation and loading scripts.
6.  Run the Phase V procedures, functions, packages and analytical
    queries.
7.  Run the Phase VI triggers, audit objects and security/grant scripts.
8.  Run `database/setup/05_verify.sql` (or the actual verification
    script) and check that objects are valid.

Do not run a PDB-creation script as the application schema user. Use an
appropriately privileged Oracle account and follow your institution's
database setup instructions. If your PDB and schema already exist, do
not recreate them; run only the scripts needed to install or update the
project objects.

### 11.5 Start the application

``` bash
node server.js
```

Open:

``` text
http://localhost:3000
```

The application health endpoint is:

``` text
http://localhost:3000/api/health
```

If Node.js reports `EADDRINUSE` for port 3000, another process is
already using that port. Stop the earlier ROADLINK process or set a
different `PORT` in `.env`, then restart the application.

### 11.6 Verify the application

1.  Check `/api/health` and confirm Oracle connectivity.
2.  Sign in using an account configured for your local environment.
3.  Submit a test disruption report as a road user.
4.  Sign in as a transport officer and verify or reject the report.
5.  Confirm that the decision and notification are stored in Oracle.
6.  Add an alternative route when the database rule permits it.
7.  Attempt a route change on a forbidden date and confirm that the
    Oracle trigger rejects it with a clear message.
8.  Inspect the audit records and confirm that the expected attempt and
    outcome are present.

Use test data and a non-production environment for these checks.

## 12. Tests and evidence

Store SQL test scripts and their results in `tests/`. Keep audit queries
in `queries/` and TKPROF output in `trace/`.

The security demonstration should cover:

-   An `INSERT`, `UPDATE` and `DELETE` on a forbidden weekday or holiday
    being rejected by the database rule.
-   An allowed operation on a permitted date.
-   A denied operation producing a clear message.
-   The audit log recording the user, date/time, table, operation and
    result, including denied attempts if the audit design supports this.
-   A user without the required database privilege being blocked.
-   A SQL injection attempt failing because application SQL uses bind
    variables.
-   The application interface displaying the database error clearly.
-   TKPROF output for both required traced transactions.

Do not claim a test passed until it has been run against the project's
own PDB and its evidence has been saved.

## 13. Data pipeline

The ROADLINK data pipeline connects the public road-network source with
the designed database, application logic and final user-facing
information.

``` text
Public road-network data
(RTDA Road Network / supporting OSM data)
                 |
                 v
       Data quality assessment
       and dataset documentation
                 |
                 v
     Relational design (UNF to 3NF)
       ERD and data dictionary
                 |
                 v
       Oracle Database PDB
     tables, keys and constraints
                 |
                 v
       Cleaning and data loading
        into road reference tables
                 |
                 v
       PL/SQL business logic
 procedures, functions, packages,
       cursors and analysis
                 |
                 v
       Triggers, privileges
         and audit logging
                 |
                 v
      ROADLINK web application
      Node.js / Express / browser JS
                 |
                 v
 Reports, verification outcomes,
 notifications and alternative routes
```

The diagram above is a text explanation. For the final submission, I
will create the required visual diagram myself in diagrams.net,
Lucidchart or Canva and save it as
[`docs/pipeline/data_pipeline.png`](docs/pipeline/data_pipeline.png).

### Challenges

The main technical areas I have had to address include keeping the
existing road dataset separate from operational application tables,
matching the application SQL to the real Oracle table and column
definitions, configuring the Oracle connection, and ensuring that
database triggers remain effective when users act through the website.
Oracle object signatures and privileges also need to match the code that
calls them.

I address these issues by checking the schema metadata, testing SQL and
PL/SQL in Oracle, using parameterized backend queries, and testing each
role and database rule with separate accounts. I record actual errors
and their fixes in the project documentation rather than presenting
untested assumptions as completed work.

### Future work

Possible improvements include integrating a map view with the
road-network dataset, adding more precise geographic coordinates to
disruption reports, improving route guidance, adding stronger session
and deployment protections, and expanding audit reporting. These
improvements would make road information easier to interpret and help
users make better travel decisions.

## 14. Repository structure

The repository should contain the deliverables from Phases 0 to VII.
Keep the actual filenames consistent with the scripts in the repository.

``` text
ROADLINK/
├── README.md
├── data/
│   ├── raw/
│   └── dataset_card.md
├── docs/
│   ├── research/
│   │   └── research_log.md
│   ├── proposal/
│   ├── business_process/
│   ├── design/
│   │   ├── normalization.md
│   │   ├── erd.png
│   │   └── data_dictionary.md
│   ├── pipeline/
│   │   └── data_pipeline.png
│   ├── presentation/
│   └── phase6_report.pdf
├── database/
│   └── setup/
├── plsql/
│   ├── procedures/
│   ├── functions/
│   ├── packages/
│   ├── analytics/
│   └── triggers/
├── queries/
├── tests/
├── trace/
├── innovation/
│   ├── README.md
│   ├── source/
│   └── screenshots/
└── screenshots/
```

Every SQL script should begin with a comment header containing my name,
student ID, group and project name. Screenshots should be genuine
evidence from my own PDB and should clearly show the relevant
project/database context. Do not commit passwords, session secrets or
other credentials.

## 15. References

1.  Geofabrik GmbH. (n.d.). *Rwanda: OpenStreetMap data*.
    https://download.geofabrik.de/africa/rwanda.html
2.  Google. (n.d.). *Report traffic incidents in Google Maps*. Google
    Maps Help. https://support.google.com/maps/answer/9770907
3.  Google. (n.d.). *Report road hazards*. Waze Help.
    https://support.google.com/waze/answer/13739290
4.  Rwanda Spatial Data Infrastructure. (n.d.). *Road Network \[Feature
    Layer\]*.
    https://infrastructure.space.gov.rw/server/rest/services/Road_Network/FeatureServer/0
5.  City of Kigali. (n.d.). *Rwanda Urban Mobility Improvement Project
    (RUMI)*.
    https://www.kigalicity.gov.rw/rwanda-urban-mobility-improvement-rumi-project
6.  World Bank. (2025, June 25). *Transforming Kigali's urban mobility
    to improve commutes and create jobs*.
    https://www.worldbank.org/en/news/press-release/2025/06/25/transforming-afe-kigali-urban-mobility-to-improve-commutes-and-create-jobs

## 16. Project commitment

I am responsible for researching, designing, implementing, testing and
documenting ROADLINK. My aim is to develop a practical system that
addresses road-disruption communication challenges in Rwanda while
applying the database development and software engineering skills I have
gained during my studies.

I will continue validating the application against my own Oracle PDB and
will only mark features as complete when I can demonstrate their
operation and provide supporting evidence.
