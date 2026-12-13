
# ROADLINK — Innovation

## 1. Innovation overview

I selected a web-based user interface as the innovation for my ROADLINK project. The application connects the ROADLINK website to my Oracle Database 21c PDB so that road users, transport officers and administrators can work with project data through a browser.

The innovation is part of my existing ROADLINK application. I use Node.js, Express and `node-oracledb` on the server side, with HTML, CSS and browser JavaScript on the client side.

This is a real database-connected application, not a static mock-up. During the demonstration, I must run it against my own PDB and show records and results from that database.

## 2. Purpose and users

The application supports three authenticated roles:

- **Road User:** registers, signs in, submits road disruption reports and views their reports and notifications.
- **Transport Officer:** reviews pending reports, records verification decisions and adds alternative routes.
- **Administrator:** manages user roles and account status and inspects the existing road dataset where the connected schema has the required access.

Public visitors can view verified reports and active alternative routes.

## 3. Main functions

1. User registration and login.
2. Role-based access for Road Users, Transport Officers and Administrators.
3. Road disruption reporting, including category, affected location and description.
4. Report verification or rejection by an authorised Transport Officer.
5. Alternative route creation and display.
6. Notifications for report submission and verification decisions.
7. Dashboard counts for reports, verified reports, pending reports and active routes.
8. Oracle database connectivity through the Express backend.
9. Display of database validation errors to the user.

## 4. Technology used

| Component | Technology |
|---|---|
| User interface | HTML, CSS and browser JavaScript |
| Backend | Node.js and Express |
| Database | Oracle Database 21c |
| Oracle connection | `node-oracledb` |
| Authentication | `express-session` and `bcryptjs` |
| Configuration | `dotenv` |

Record the exact installed versions used for the final demonstration with `node --version` and `npm list --depth=0`.

## 5. Database connection

The backend connects to my Oracle PDB using environment variables. I do not place database passwords or session secrets in source code or commit them to GitHub.

Create a local `.env` file in the application directory using the placeholders below, then enter my own connection details privately:

```dotenv
PORT=3000
DB_USER=ROADLINK
DB_PASSWORD=<your_password>
DB_CONNECT_STRING=localhost:1521/<your_pdb_service_name>
SESSION_SECRET=<a_long_random_secret>
NODE_ENV=development
```

The actual PDB service name, database username and password must match my own Oracle installation. The values above are examples/placeholders and must be checked before running the application.

## 6. How I run the innovation

1. Start Oracle Database and make sure my PDB is open.
2. Open a terminal in the ROADLINK application directory.
3. Install the dependencies:

   ```bash
   npm install
   ```

4. Create the local `.env` file and configure the Oracle connection.
5. Start the application:

   ```bash
   node server.js
   ```

6. Open `http://localhost:3000` in a browser.
7. Sign in with a development or project account that exists in my database.
8. Demonstrate the functions available to that account's role.

If port 3000 is already in use, I must stop the earlier application process or set a different `PORT` value in `.env`.

## 7. How the innovation uses the database trigger

The website sends route changes to the Express backend. The backend executes the relevant SQL statement against Oracle. Oracle then evaluates the trigger on `RL_ROUTES`.

For the `TR_CHECK_ROUTE_DATE` trigger:

- If the database rule permits the operation, Oracle completes the operation and the website can show a success message.
- If the trigger rejects the operation, Oracle returns an application error. The backend must return a clear error response, and the website must display that response to the user.
- The trigger is enforced in the database. Hiding or disabling a website button is not a replacement for database enforcement.

The trigger must be tested against the actual function and policy configured in my PDB. I should not claim that an operation is denied on a particular day unless the live database test confirms it.

## 8. Security

- Passwords are stored as bcrypt hashes, not plain text.
- Protected API routes check the authenticated user's role.
- SQL values are passed using bind variables rather than concatenated from user input.
- Database credentials and session secrets are kept in `.env`, which must be excluded from Git.
- The Oracle trigger remains active as a database-side rule, even if someone attempts an operation outside the website.
- I must demonstrate that a user without the required role is blocked.

Before deployment, I must also configure a production session store, HTTPS, secure cookie settings, appropriate database privileges and safe error handling. The in-memory session configuration is suitable only for local development.

## 9. Screenshots to capture from my running application

I will save genuine screenshots from my own running ROADLINK application in this folder. The screenshots should show the application and, where appropriate, evidence that it is connected to my own PDB.

Suggested evidence:

| Suggested filename | What I should capture |
|---|---|
| `01_home.png` | ROADLINK home page in the browser |
| `02_login.png` | Login page |
| `03_road_user.png` | Road User dashboard and report form |
| `04_report_submitted.png` | A report submitted to my database |
| `05_officer_verification.png` | Officer view of a pending report and verification controls |
| `06_alternative_routes.png` | Alternative route displayed in the application |
| `07_admin_dashboard.png` | Administrator dashboard |
| `08_trigger_denied.png` | A route operation rejected by the Oracle trigger and the clear error displayed in the website |
| `09_database_evidence.png` | SQL Developer showing the relevant PDB and matching database record or trigger evidence |

These are screenshot targets, not screenshots supplied as proof. I must capture them myself while the application is running against my own PDB. I must not include passwords, session cookies or other secrets in screenshots.

## 10. Demonstration plan

For my final demonstration, I will:

1. Open the ROADLINK website.
2. Show the application running and identify the Oracle PDB to which it is connected.
3. Sign in as a Road User and submit a test disruption report.
4. Sign in as a Transport Officer and verify or reject the report.
5. Add an alternative route and show it in the application.
6. Sign in as an Administrator and show the administration functions.
7. Attempt a route operation that the database trigger should reject under the configured rule.
8. Show the clear error on the website and confirm the database-side result.

I will use test records and will explain which actions succeeded and which were denied.

## 11. Limitations and future improvements

The current application is a development implementation. Future improvements may include a persistent production session store, stronger input validation, more detailed audit-log viewing, live notification updates, map-based road selection and deployment over HTTPS.

## 12. Project ownership

I am developing ROADLINK as my final-year Software Engineering project. I am responsible for connecting the web application to my Oracle database, testing the functions and presenting the working innovation.

**Project:** ROADLINK — Road Disruption Reporting and Transport Coordination System  
**Project owner:** Sano Gervais  
**Student ID:** 20251SEN160
