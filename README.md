# Employee Portal

Spring MVC and Hibernate web application for employee registration, sign-in, and directory management, built with Java 11, JSP, JDBC, and MySQL 8 for Apache Tomcat 9.

## What it does

- **Employee registration (`/register`)**: Collects name, date of birth, gender, address, city, state, login ID, and password. Validates fields with Hibernate Validator, rejects duplicate login IDs, hashes passwords with Java 11 `PBKDF2WithHmacSHA256` (16-byte random salt, 65,536 iterations), and redirects to `/login`.
- **Sign in (`/login`)**: Verifies credentials against MySQL through Hibernate HQL and constant-time hash comparison, then stores a lightweight `LoggedInUser` projection in `HttpSession`.
- **Welcome and directory (`/welcome`)**: Requires an active session. Displays `Hello, <Name>`, a searchable table of all registered employees ordered by ID, and a footer strip showing live MySQL connection metadata read over JDBC.
- **Sign out (`/logout`)**: Invalidates the session and redirects back to `/login`.

## Stack

| Layer | Technology |
| :--- | :--- |
| Runtime | Java 11 |
| Container | Apache Tomcat 9.0.x (Servlet 4.0 / JSP 2.3) |
| Framework | Spring 5.3.39 (`webmvc`, `orm`, `jdbc`, `tx`) |
| ORM | Hibernate 5.6.15.Final (`SessionFactory`, HQL) |
| Validation | Hibernate Validator 6.2.5.Final |
| Database | MySQL 8.0 + `mysql-connector-j` 8.0.33 |
| Views | JSP, JSTL 1.2, Spring form tags, CSS |
| Build and tests | Maven WAR (`pom.xml`), JUnit 5.10.2, `spring-test` |

## Layout

```text
├── pom.xml
├── README.md
├── sql/
│   └── schema.sql
├── screenshots/
└── src/
    ├── main/
    │   ├── java/com/oakland/employee/
    │   │   ├── controller/
    │   │   ├── dao/
    │   │   ├── dto/
    │   │   ├── model/
    │   │   ├── service/
    │   │   └── util/
    │   ├── resources/
    │   │   ├── db.properties
    │   │   └── hibernate.cfg.xml
    │   └── webapp/
    │       ├── WEB-INF/
    │       │   ├── spring-mvc-servlet.xml
    │       │   ├── web.xml
    │       │   └── views/
    │       │       ├── register.jsp
    │       │       ├── login.jsp
    │       │       └── welcome.jsp
    │       └── resources/css/style.css
    └── test/java/com/oakland/employee/
        ├── controller/
        ├── service/
        └── util/
```

The Maven build outputs `target/employee-portal.war`.

## Running locally

### Prerequisites

- JDK 11
- Maven 3.6 or newer
- MySQL 8
- Apache Tomcat 9

### 1. Database setup

Create the database and application user expected by [`src/main/resources/db.properties`](src/main/resources/db.properties):

```sql
CREATE DATABASE IF NOT EXISTS employee_portal_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'emp_user'@'localhost' IDENTIFIED BY 'EmpPortal@2026';
CREATE USER IF NOT EXISTS 'emp_user'@'%' IDENTIFIED BY 'EmpPortal@2026';
GRANT ALL PRIVILEGES ON employee_portal_db.* TO 'emp_user'@'localhost';
GRANT ALL PRIVILEGES ON employee_portal_db.* TO 'emp_user'@'%';
FLUSH PRIVILEGES;
```

Then run [`sql/schema.sql`](sql/schema.sql) to create the `employees` table.

### 2. Build and test

```powershell
mvn clean test package
```

This runs the 6 JUnit 5 tests (`PasswordUtilTest`, `EmployeeServiceImplTest`, `EmployeeControllerTest`) and builds `target/employee-portal.war`.

If you are using an early JDK 11 build (such as `11.0.2`) that hits TLS 1.3 handshake errors against Maven Central, set the Maven TLS protocol:

```powershell
$env:MAVEN_OPTS = "-Djdk.tls.client.protocols=TLSv1.2"
```

### 3. Deploy to Tomcat 9

Use Tomcat 9 (Spring 5 uses `javax.servlet.*`, which is not compatible with Tomcat 10+).

- **Standalone Tomcat**: Copy `target/employee-portal.war` to `<CATALINA_HOME>/webapps/employee-portal.war` and start Tomcat with Java 11.
- **IntelliJ IDEA**: Open `pom.xml`, set the project SDK to Java 11, and add a **Tomcat Server (Local)** configuration deploying `employee-portal:war exploded` at context `/employee-portal`.
- **Eclipse**: Import via **Existing Maven Projects**, then add `employee-portal` to a **Tomcat v9.0 Server** in the Servers view.

Once running, open `http://localhost:8080/employee-portal/register` or `http://localhost:8080/employee-portal/login`.

## Deploying to Render

This repository includes a multi-stage [`Dockerfile`](Dockerfile) (Java 11 + Tomcat 9) for Render Docker Web Services. Pair it with an external MySQL 8 database (such as Aiven, TiDB Cloud, or Railway MySQL) and configure these environment variables on Render:

- `JDBC_URL`: `jdbc:mysql://<host>:<port>/<database>?useSSL=true&requireSSL=true&serverTimezone=UTC`
- `JDBC_USERNAME`: your MySQL username
- `JDBC_PASSWORD`: your MySQL password

The Docker image deploys the WAR as `ROOT.war` and binds Tomcat to Render's `PORT` variable, serving the app at `/register`, `/login`, and `/welcome`. Set Render's health check path to `/login`.

## Screenshots

### Registration page
![Registration page](screenshots/01-registration-page.png)

### Login page
![Login page](screenshots/02-login-page.png)

### Welcome page and registered users
![Welcome page](screenshots/03-welcome-page.png)

### MySQL database table
![Database table](screenshots/04-database-page.png)

### Source code captures
- [Entity and DAO (`Employee.java`, `EmployeeDaoImpl.java`)](screenshots/05-code-entity-and-dao.png)
- [Service and controller (`EmployeeServiceImpl.java`, `EmployeeController.java`)](screenshots/05-code-service-and-controller.png)
- [Spring, Tomcat, and SQL config (`web.xml`, `spring-mvc-servlet.xml`, `db.properties`, `schema.sql`)](screenshots/05-code-spring-hibernate-config.png)
- [JSP views (`register.jsp`, `login.jsp`, `welcome.jsp`)](screenshots/05-code-jsp-views.png)

## System design and architecture

The sections below describe the solution architecture, high-level design (HLD), low-level design (LLD), database schema, request flows, deployment constraints, and illustrative cross-domain adaptations.

## 1. Employee Portal

### 1.1 Proposed solution

The portal is a stateful, server-rendered Java 11 web application deployed as a WAR on Apache Tomcat 9.

- **Employee registration (`/register`)** binds eight employee fields, validates them with Hibernate Validator, rejects duplicate login IDs, hashes passwords with PBKDF2-HMAC-SHA256, and uses Post-Redirect-Get.
- **Sign in (`/login`)** looks up the employee through Hibernate HQL, verifies the password hash in constant time, and stores a minimal `LoggedInUser` projection in `HttpSession`.
- **Welcome and directory (`/welcome`)** requires an active session, displays `Hello, <Name>`, lists employees ordered by ID, provides client-side filtering, and shows live MySQL/JDBC status.
- **Sign out (`/logout`)** invalidates the session and redirects to `/login`.

### 1.2 System architecture

```mermaid
flowchart TD
    Browser["Browser / HttpSession cookie"]
    subgraph Tomcat["Apache Tomcat 9"]
        Filter["UTF-8 CharacterEncodingFilter"]
        Dispatcher["Spring DispatcherServlet"]
        Controller["EmployeeController"]
        Service["EmployeeServiceImpl"]
        Password["PasswordUtil"]
        DAO["EmployeeDaoImpl"]
        Hibernate["Hibernate SessionFactory"]
        JDBC["Spring DriverManagerDataSource"]
        JSP["JSP + JSTL"]
    end
    MySQL[("MySQL 8 employee_portal_db")]

    Browser --> Filter --> Dispatcher --> Controller
    Controller --> Service
    Service --> Password
    Service --> DAO
    DAO --> Hibernate
    DAO --> JDBC
    Hibernate --> JDBC
    JDBC --> MySQL
    Controller --> JSP
    JSP --> Browser
```

### 1.3 High-level request flows

```mermaid
sequenceDiagram
    actor User
    participant Controller as EmployeeController
    participant Service as EmployeeServiceImpl
    participant DAO as EmployeeDaoImpl
    participant DB as MySQL

    User->>Controller: GET /register
    Controller-->>User: register.jsp
    User->>Controller: POST /register
    Controller->>Service: registerEmployee(employee)
    Service->>DAO: existsByLoginId(loginId)
    DAO->>DB: SELECT COUNT(id)
    Service->>Service: Hash password
    Service->>DAO: save(employee)
    DAO->>DB: INSERT employee
    Controller-->>User: 302 /login

    User->>Controller: POST /login
    Controller->>Service: authenticate(loginId, password)
    Service->>DAO: findByLoginId(loginId)
    DAO->>DB: SELECT employee
    Service->>Service: PBKDF2 comparison
    Controller->>Controller: Store LoggedInUser
    Controller-->>User: 302 /welcome

    User->>Controller: GET /welcome
    Controller->>Service: getAllRegisteredEmployees()
    Controller->>Service: getJdbcStatus()
    Service->>DAO: HQL list + JDBC metadata
    Controller-->>User: welcome.jsp
```

### 1.4 Low-level design

| Component | Responsibility |
| :--- | :--- |
| `Employee` | Hibernate/JPA entity and server-side validation model for `employees` |
| `LoginRequest` | Login form backing object |
| `LoggedInUser` | Minimal non-sensitive session projection |
| `JdbcStatus` | Database product, schema, driver, and employee-row metadata |
| `PasswordUtil` | PBKDF2-HMAC-SHA256 hashing and constant-time verification |
| `EmployeeController` | HTTP routes, form binding, session handling, and view selection |
| `EmployeeServiceImpl` | Registration rules, authentication, directory retrieval, and transactions |
| `EmployeeDaoImpl` | Hibernate persistence/HQL and direct JDBC status queries |

```mermaid
classDiagram
    class Employee
    class LoginRequest
    class LoggedInUser
    class JdbcStatus
    class PasswordUtil
    class EmployeeController
    class EmployeeService
    class EmployeeServiceImpl
    class EmployeeDao
    class EmployeeDaoImpl

    EmployeeController --> EmployeeService
    EmployeeController ..> LoginRequest
    EmployeeController ..> LoggedInUser
    EmployeeService <|.. EmployeeServiceImpl
    EmployeeServiceImpl --> EmployeeDao
    EmployeeServiceImpl ..> PasswordUtil
    EmployeeServiceImpl ..> JdbcStatus
    EmployeeDao <|.. EmployeeDaoImpl
    EmployeeDaoImpl ..> Employee
    EmployeeDaoImpl ..> JdbcStatus
```

### 1.5 Controller routes

| Route | Method | Behavior |
| :--- | :--- | :--- |
| `/` | `GET` | Redirects to `/welcome` for an active session, otherwise `/login` |
| `/register` | `GET` | Prepares an empty `Employee` model and renders `register.jsp` |
| `/register` | `POST` | Validates fields, rejects duplicate login IDs, hashes and saves the employee |
| `/login` | `GET` | Prepares `LoginRequest` and renders `login.jsp` |
| `/login` | `POST` | Authenticates, stores `LoggedInUser`, and redirects to `/welcome` |
| `/welcome` | `GET` | Requires `loggedInUser`; loads the directory and JDBC status |
| `/logout` | `GET` | Invalidates `HttpSession` and redirects to `/login` |

### 1.6 Database schema

| Column | Type | Constraint | Purpose |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT` | `PRIMARY KEY AUTO_INCREMENT` | Surrogate employee identifier |
| `name` | `VARCHAR(120)` | `NOT NULL` | Employee full name |
| `dob` | `DATE` | `NOT NULL` | Date of birth |
| `gender` | `VARCHAR(20)` | `NOT NULL` | `Male`, `Female`, or `Other` |
| `address` | `VARCHAR(255)` | `NOT NULL` | Street address |
| `city` | `VARCHAR(80)` | `NOT NULL` | City |
| `state` | `VARCHAR(80)` | `NOT NULL` | State or region |
| `login_id` | `VARCHAR(60)` | `NOT NULL UNIQUE` | Login identifier |
| `password` | `VARCHAR(255)` | `NOT NULL` | PBKDF2 salt and derived hash |
| `created_at` | `TIMESTAMP` | `NOT NULL DEFAULT CURRENT_TIMESTAMP` | Registration timestamp |

### 1.7 Application flow

```mermaid
flowchart TD
    Start(["Visit /"]) --> Session{"Active loggedInUser?"}
    Session -->|Yes| Welcome["GET /welcome"]
    Session -->|No| Login["GET /login"]

    Login -->|Register| Register["GET /register"]
    Register -->|Submit| Valid{"Valid employee fields?"}
    Valid -->|No| Register
    Valid -->|Yes| Unique{"Login ID unique?"}
    Unique -->|No| Register
    Unique -->|Yes| Save["PBKDF2 hash + Hibernate save"]
    Save --> LoginSuccess["302 /login with success message"]

    Login -->|Submit credentials| AuthValid{"Login fields present?"}
    AuthValid -->|No| Login
    AuthValid -->|Yes| Auth{"HQL lookup + PBKDF2 match?"}
    Auth -->|No| AuthError["Show invalid credentials"] --> Login
    Auth -->|Yes| SetSession["Set LoggedInUser"] --> Welcome

    Welcome --> Fetch["Load employees + JDBC status"]
    Fetch --> Render["Render directory"]
    Render --> Logout["GET /logout"]
    Logout --> Login
```

### 1.8 Deployment and operational constraints

- The Maven build outputs `target/employee-portal.war`.
- Standalone Tomcat uses the `/employee-portal` context.
- The multi-stage `Dockerfile` builds with Java 11/Maven and deploys `ROOT.war` under Tomcat 9. It supports Render's `PORT` environment variable.
- [`db.properties`](src/main/resources/db.properties) supplies database connection settings.
- `hibernate.hbm2ddl.auto=update` may synchronize entities with the schema; [`schema.sql`](sql/schema.sql) is the explicit setup source.
- Hibernate provides entity/HQL operations and JDBC provides employee count and connection metadata.
- The application has no role model: every authenticated user can view the complete employee directory.
- Password reset, account lockout, audit logging, application-level CSRF protection, and TLS termination are not implemented. Production deployments should add a reverse proxy/TLS, secure session-cookie settings, CSRF protection, role authorization, and centralized secrets/configuration.

## 2. Cross-domain architecture blueprint

The following scenarios are illustrative adaptations, not implemented modules in this repository.

| Domain | Core entities | Hibernate/concurrency design | Direct JDBC usage | Primary invariant |
| :--- | :--- | :--- | :--- | :--- |
| Automobile | `Customer`, `Vehicle`, `ServiceJob` | Unique VIN and bay locking | Parts lookup and warranty export | One active job card per bay |
| Healthcare and pharma | `Patient`, `MedicineLot`, `Prescription` | Transaction rollback for expiry or shortage | Append-only dispensing audit rows | Never dispense expired or unavailable stock |
| Logistics | `Operator`, `Consignment`, `HubCheckpoint` | Ordered checkpoint transitions | Batch barcode scan ingestion | Monotonic AWB scan history |
| Airlines | `Traveler`, `FlightSeat`, `Booking` | Optimistic-lock seats with `@Version` | Schedule and capacity queries | No double-booked seat |
| Shopping | `Customer`, `ProductSku`, `CustomerOrder` | `@OneToMany` order persistence | Conditional stock decrement | Idempotent checkout without overselling |
| Banking | `BankCustomer`, `Account`, `LedgerEntry` | Sorted row locks and repeatable reads | Ledger reconciliation queries | Balanced debit and credit entries |

### 2.1 Automobile

- Customer registration and vehicle intake share Spring MVC validation and session-based advisor sign-in.
- Hibernate stores customer, vehicle, and service-job entities.
- `FOR UPDATE` on a service-bay record prevents concurrent allocation.
- JDBC checks parts inventory before confirming a service job.

### 2.2 Healthcare and pharmaceuticals

- Patient and pharmacist records use Hibernate entities with strict validation.
- Dispensing transactions verify lot expiry and available quantity.
- A shortage or expired lot triggers rollback.
- JDBC appends immutable dispensing-audit records.

### 2.3 Logistics

- Operators sign in and manage consignment checkpoints.
- Consignment state transitions follow `CREATED -> IN_TRANSIT -> DELIVERED`.
- JDBC batches high-volume scan events.
- Hibernate updates the corresponding consignment status.

### 2.4 Airlines

- Traveler registration and boarding use Spring MVC and session authentication.
- A `@Version` field on `FlightSeat` detects concurrent seat claims.
- An optimistic-lock conflict refreshes the available seat map.
- JDBC handles read-heavy schedule and capacity queries.

### 2.5 Shopping

- Customer and shipping forms use the existing registration pattern.
- Hibernate persists customer, order, and order-line graphs.
- Checkout uses an idempotency key and a conditional inventory update.
- A failed stock update rolls back the order transaction.

### 2.6 Banking

- KYC customer and account models use Hibernate entities.
- Transfers execute in a repeatable-read transaction.
- Account row locks are acquired in sorted account-number order.
- Debit, credit, and ledger entries commit atomically.
- JDBC reconciles debit and credit totals.
