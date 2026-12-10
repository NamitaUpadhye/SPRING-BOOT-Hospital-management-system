# MediPulse HMS - Hospital Management System REST API

Spring Boot 3 (Java 17) + Spring Data JPA + MySQL, with an animated HTML5 / Bootstrap 5 / Vanilla JS (fetch) frontend
served from `src/main/resources/static/`.

## Architecture (4 layers)
| Layer | Classes |
|-------|---------|
| 1. Presentation (REST) | `PatientController`, `GlobalExceptionHandler`, `static/index.html`, `css/style.css`, `js/app.js` |
| 2. Business logic | `PatientService`, `PatientServiceImpl` (age 0-120, non-empty ailment/doctor, patients-per-doctor count) |
| 3. Persistence | `Patient` (@Entity), `PatientRepository` (JpaRepository) |
| 4. Database | MySQL table `Patients` (see `docs/schema.sql`) |

Custom queries: `findByAdmissionDateBetween`, `findByAilmentContainingIgnoreCase`, `findByAssignedDoctorIgnoreCase`.

## Requirements
- **JDK 17 or 21** (Java 21 recommended). Do NOT use Java 25 with this project.
- Internet connection (first run downloads Maven + libraries; the browser loads Bootstrap from a CDN)
- MySQL 8 is optional: if it is not running, the app automatically uses a built-in H2 database

Maven does **not** need to be installed: the project includes the Maven Wrapper (`mvnw`).

## Quick start (Windows)
1. Extract the zip.
2. Double-click **run.bat** (or in Command Prompt: `cd medipulse-hms` then `mvnw.cmd clean spring-boot:run`).
3. Wait for `Started HospitalApplication`, then open **http://localhost:8080**.

Mac / Linux: `./run.sh`

## Database
- **MySQL (default):** the database `hospital_db` is created automatically. Default login is user `root`, password `root`.
  Change it in `src/main/resources/application.properties` or with environment variables `DB_USERNAME`, `DB_PASSWORD`, `DB_URL`.
- **Automatic fallback:** if MySQL cannot be reached, the console prints the reason and the app starts with the built-in
  H2 database (saved in the `data` folder). Set `DB_FALLBACK=false` to disable this and force MySQL.
- Force H2 manually: `mvnw.cmd clean spring-boot:run -Dspring-boot.run.profiles=h2`
- Sample patients are inserted on the first run when the table is empty (`app.seed-data=false` disables this).

## Build a jar
```
mvnw.cmd clean package
java -jar target/medipulse-hms-1.0.0.jar
```

## Postman
Import both files from `docs/postman/` (Postman > Import):
- `MediPulse-HMS.postman_collection.json` - 10 working requests (POST, GET, PUT, DELETE and the reports), plus 12 validation / 404 error cases, each with automatic tests
- `MediPulse-HMS-Local.postman_environment.json` - `baseUrl` = http://localhost:8080 (select it in the top-right environment dropdown)

Start the server first. Run folder **1. CRUD Operations** in order (or use the Collection Runner); the POST request saves the new patient id for the GET, PUT and DELETE requests.

## Troubleshooting
| Problem | Fix |
|---------|-----|
| `UnsupportedClassVersionError ... class file version 69.0` | Code was compiled with Java 25 but run with older Java. Use JDK 21 everywhere (see below), delete the `target` folder, run again. |
| `Cannot connect to the server` in the page | The Spring Boot server is not running. Start it with `run.bat` and wait for `Started HospitalApplication`. |
| `JAVA_HOME ... not defined correctly` | Set `JAVA_HOME` to your JDK 21 folder, e.g. `C:\Program Files\Eclipse Adoptium\jdk-21.0.13.9-hotspot`, then open a new Command Prompt. |
| `Port 8080 was already in use` | Close the other program, or run with `-Dspring-boot.run.arguments=--server.port=9090`. |
| `Access denied for user 'root'` | Wrong MySQL password: update `application.properties` (the app falls back to H2 meanwhile). |
| Page looks unstyled | Browser needs internet for the Bootstrap CDN. |

**IDE users:** set the Project SDK / JRE to 21 (IntelliJ: File > Project Structure; Eclipse: Window > Preferences > Java > Installed JREs;
VS Code: "Java: Configure Java Runtime"), then reload the Maven project and delete `target`.

## REST API
| Operation | Method | Path | Input | Output | Status |
|-----------|--------|------|-------|--------|--------|
| PatientAdd | POST | /api/v1/patients | Body: PatientDTO | PatientDTO | 201 |
| PatientDisplay | GET | /api/v1/patients | - | List<PatientDTO> | 200 |
| PatientGetById | GET | /api/v1/patients/{patientId} | Path | PatientDTO | 200 |
| PatientUpdate | PUT | /api/v1/patients/{patientId} | Path + Body | PatientDTO | 200 |
| PatientDelete | DELETE | /api/v1/patients/{patientId} | Path | - | 204 |
| Rep: Dates | GET | /api/v1/patients/reports/admissions | `start`, `end` (yyyy-MM-dd) | List<PatientDTO> | 200 |
| Rep: Ailment | GET | /api/v1/patients/reports/ailment | `ailment` | List<PatientDTO> | 200 |
| Rep: Doctor | GET | /api/v1/patients/reports/doctor | `doctor` | List<PatientDTO> | 200 |
| Summary | GET | /api/v1/patients/reports/doctor-counts | - | [{doctor, count}] | 200 |

Errors return JSON: `{ timestamp, status, error, message, fieldErrors? }` with 400 (validation) or 404 (not found).

### Sample requests
```
curl -X POST http://localhost:8080/api/v1/patients -H "Content-Type: application/json" \
  -d '{"patientName":"Neha Kulkarni","age":29,"gender":"Female","admissionDate":"2026-11-27","ailment":"Asthma","assignedDoctor":"Dr. Sneha Nair"}'

curl http://localhost:8080/api/v1/patients
curl "http://localhost:8080/api/v1/patients/reports/admissions?start=2026-11-01&end=2026-11-30"
curl "http://localhost:8080/api/v1/patients/reports/ailment?ailment=fever"
curl "http://localhost:8080/api/v1/patients/reports/doctor?doctor=Dr.%20Meera%20Iyer"
```

## UI features
- Animated gradient background, floating medical icons, heartbeat logo, live ECG line, count-up stats
- Add/Edit modal with client-side validation, delete confirmation modal, toast messages
- Report tabs for Admission Dates, Ailment and Doctor, plus quick search
- Click any GET / POST / PUT / DELETE button in the endpoint table to try that request live and see the status and JSON response
- Doctor workload bars (patients grouped by doctor); click a bar to open that doctor's report

## Troubleshooting
- **Access denied for user 'root'**: update the MySQL password in `application.properties`.
- **Port 8080 busy**: change `server.port`.
- **Page looks unstyled**: the browser needs internet for the Bootstrap CDN.
  
 https://spring-boot-hospital-management-system-production.up.railway.app/

# 🏥 MediPulse – Hospital Management System

**A web-based Hospital Management System developed using Java, Spring Boot, Spring Data JPA, MySQL, HTML, CSS, JavaScript and Bootstrap.**

MediPulse is designed to simplify hospital patient management by providing an interactive dashboard to register patients, manage patient records, assign doctors, and generate reports.

The application provides RESTful APIs for performing CRUD operations and retrieving patient information based on admission dates, ailments, and assigned doctors.

---

## 📌 Table of Contents

1. Project Overview
2. Objectives
3. Key Features
4. Technologies Used
5. Project Architecture
6. Complete Project Structure
7. Modules Description
8. Database Design
9. Application Workflow
10. Installation and Setup
11. Running the Application
12. REST API Documentation
13. Sample API Requests
14. Postman Testing
15. Deployment
16. Screenshots
17. Validation and Exception Handling
18. Future Enhancements
19. Troubleshooting
20. Author

---

## 1. Project Overview

MediPulse is a Hospital Management System that helps manage patient information efficiently.

The system allows hospital staff to:

- Register new patients.
- View all registered patients.
- Update existing patient details.
- Delete patient records.
- Assign doctors to patients.
- Search patients using their name, ailment, or doctor.
- Generate reports based on admission dates.
- Generate reports based on specific ailments.
- Generate reports based on assigned doctors.
- View doctor-wise patient statistics.

The application uses Spring Boot for backend development, Spring Data JPA for database operations, and a responsive Bootstrap-based frontend.

---

## 2. Objectives

The main objectives of this project are:

- To computerize patient record management.
- To reduce manual paperwork in hospitals.
- To maintain patient information systematically.
- To simplify doctor assignment and patient tracking.
- To generate reports quickly using different filters.
- To provide a user-friendly and responsive interface.
- To understand the practical implementation of REST APIs and database connectivity.

---

## 3. Key Features

### Patient Management

- Add new patient records.
- Display all patient details.
- Retrieve individual patient information.
- Edit and update patient records.
- Delete patient records.

### Patient Information

Each patient record contains:

- Patient ID
- Patient Name
- Age
- Gender
- Admission Date
- Ailment
- Assigned Doctor

### Dashboard

The dashboard displays:

- Total number of patients.
- Total number of active doctors.
- Average patient age.
- Number of patients admitted this month.

### Reports and Search

The application provides three major report categories:

1. **Admission Date Report:** Find patients admitted between two selected dates.
2. **Ailment Report:** Search patients based on their disease or ailment.
3. **Doctor Report:** Display patients assigned to a particular doctor.

### Doctor Statistics

- Displays the number of patients assigned to each doctor.
- Shows doctor workload using visual progress bars.
- Allows users to view patients assigned to a selected doctor.

### User Interface

- Responsive dashboard.
- Animated background and heartbeat logo.
- ECG animation.
- Interactive patient registration form.
- Edit and delete confirmation modals.
- Toast notifications.
- Quick search functionality.
- API activity log.

---

## 4. Technologies Used

| Technology | Purpose |
|---|---|
| Java | Backend programming |
| Spring Boot 3.2.5 | Backend framework |
| Spring Web | REST API development |
| Spring Data JPA | Database operations |
| Hibernate | ORM |
| MySQL | Relational database |
| H2 Database | In-memory/file-based alternative database |
| HTML5 | Frontend structure |
| CSS3 | Styling and animations |
| JavaScript | Frontend functionality |
| Bootstrap 5.3.3 | Responsive user interface |
| Bootstrap Icons | Icons |
| Maven | Dependency management and build |
| Postman | API testing |
| Docker | Containerization |
| Git and GitHub | Version control |

---

## 5. Project Architecture

The application follows a layered architecture.

### Four-Layer Architecture

**1. Presentation Layer**

Responsible for receiving user requests and displaying information.

Components:
- PatientController.java
- index.html
- style.css
- app.js

**2. Business Logic Layer**

Responsible for processing patient-related operations and applying validation rules.

Components:
- PatientService.java
- PatientServiceImpl.java

**3. Persistence Layer**

Responsible for communicating with the database.

Components:
- Patient.java
- PatientRepository.java

**4. Database Layer**

Responsible for storing patient information.

Database:
- MySQL
- H2 Database

### Application Architecture Diagram

```text
             USER
               |
               v
       FRONTEND INTERFACE
       HTML, CSS, Bootstrap
          JavaScript
               |
               v
          REST API
       PatientController
               |
               v
        SERVICE LAYER
       PatientService
       PatientServiceImpl
               |
               v
       REPOSITORY LAYER
       PatientRepository
               |
               v
         DATABASE
       MySQL / H2
               |
               v
        PATIENT RECORDS
```

---

## 6. Complete Project Structure

```text
medipulse-hms/
│
├── .gitignore
│
├── Dockerfile
│
├── pom.xml
│
├── mvnw
├── mvnw.cmd
│
├── run.bat
├── run.sh
│
├── README.md
│
├── .mvn/
│   └── wrapper/
│       └── maven-wrapper.properties
│
├── src/
│   └── main/
│       │
│       ├── java/
│       │   └── com/
│       │       └── medipulse/
│       │           └── hms/
│       │               │
│       │               ├── HospitalApplication.java
│       │               │
│       │               ├── config/
│       │               │   ├── DataSeeder.java
│       │               │   └── WebConfig.java
│       │               │
│       │               ├── controller/
│       │               │   └── PatientController.java
│       │               │
│       │               ├── dto/
│       │               │   ├── PatientDTO.java
│       │               │   └── DoctorCountDTO.java
│       │               │
│       │               ├── exception/
│       │               │   ├── GlobalExceptionHandler.java
│       │               │   ├── InvalidPatientException.java
│       │               │   └── ResourceNotFoundException.java
│       │               │
│       │               ├── model/
│       │               │   └── Patient.java
│       │               │
│       │               ├── repository/
│       │               │   └── PatientRepository.java
│       │               │
│       │               └── service/
│       │                   ├── PatientService.java
│       │                   └── PatientServiceImpl.java
│       │
│       └── resources/
│           │
│           ├── application.properties
│           ├── application-h2.properties
│           │
│           └── static/
│               ├── index.html
│               │
│               ├── css/
│               │   └── style.css
│               │
│               └── js/
│                   └── app.js
│
├── docs/
│   ├── schema.sql
│   │
│   └── postman/
│       ├── MediPulse-HMS.postman_collection.json
│       └── MediPulse-HMS-Local.postman_environment.json
│
└── postman/
    ├── MediPulse-HMS.postman_collection.json
    └── MediPulse-HMS-Local.postman_environment.json
```

### Explanation of Important Files

| File / Folder | Description |
|---|---|
| HospitalApplication.java | Main Spring Boot application entry point |
| config/ | Database initialization and web configuration |
| controller/ | Handles incoming REST API requests |
| dto/ | Transfers patient and doctor statistics data |
| exception/ | Handles application errors |
| model/ | Defines the Patient entity |
| repository/ | Performs database operations |
| service/ | Contains patient management business logic |
| application.properties | MySQL and application configuration |
| application-h2.properties | H2 database configuration |
| index.html | Main dashboard interface |
| css/style.css | Frontend styling and animations |
| js/app.js | Frontend functionality and API communication |
| schema.sql | Database table definition |
| Dockerfile | Docker image configuration |
| pom.xml | Maven dependencies and project configuration |
| run.bat | Starts the application on Windows |
| run.sh | Starts the application on Linux/Mac |

---

## 7. Modules Description

### 7.1 Patient Model

File: `Patient.java`

Defines the Patient entity and maps it to the `Patients` database table.

Attributes:

- patientId
- patientName
- age
- gender
- admissionDate
- ailment
- assignedDoctor

### 7.2 Patient DTO

File: `PatientDTO.java`

DTO stands for Data Transfer Object.

It is used to transfer patient information between the frontend, controller and service layers without directly exposing the database entity.

### 7.3 Patient Controller

File: `PatientController.java`

Handles HTTP requests related to patient management.

It provides endpoints for:

- Adding patients.
- Displaying patients.
- Retrieving patients by ID.
- Updating patient details.
- Deleting patients.
- Generating patient reports.

### 7.4 Patient Service

Files:
- PatientService.java
- PatientServiceImpl.java

The service layer implements the main business logic.

Responsibilities:

- Validate patient details.
- Register new patients.
- Retrieve patient records.
- Update existing information.
- Delete patient records.
- Filter patients using admission dates.
- Search by ailment and doctor.
- Calculate doctor-wise patient counts.

### 7.5 Patient Repository

File: `PatientRepository.java`

Uses Spring Data JPA and extends `JpaRepository`.

It provides database operations and custom query methods.

Examples:

```java
findByAdmissionDateBetween()
findByAilmentContainingIgnoreCase()
findByAssignedDoctorIgnoreCase()
countPatientsByDoctor()
```

### 7.6 Exception Handling

Folder: `exception/`

Contains:

- GlobalExceptionHandler.java
- InvalidPatientException.java
- ResourceNotFoundException.java

These classes handle invalid patient information, missing records, incorrect request formats and unexpected server errors.

### 7.7 Data Seeder

File: `DataSeeder.java`

Automatically inserts eight sample patient records when the database is empty and sample-data initialization is enabled.

---

## 8. Database Design

**Database Name:** `hospital_db`

**Table Name:** `Patients`

### Patients Table

| Column Name | Data Type | Description |
|---|---|---|
| PatientID | INT | Primary key |
| PatientName | VARCHAR(100) | Patient name |
| Age | INT | Patient age |
| Gender | VARCHAR(10) | Patient gender |
| AdmissionDate | DATE | Date of admission |
| Ailment | VARCHAR(255) | Patient's ailment |
| AssignedDoctor | VARCHAR(100) | Assigned doctor |

### Database SQL

The SQL file is available at:

`docs/schema.sql`

```sql
CREATE DATABASE IF NOT EXISTS hospital_db;

USE hospital_db;

CREATE TABLE IF NOT EXISTS Patients (
    PatientID INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    PatientName VARCHAR(100) NOT NULL,
    Age INT NOT NULL,
    Gender VARCHAR(10) NOT NULL,
    AdmissionDate DATE NOT NULL,
    Ailment VARCHAR(255) NOT NULL,
    AssignedDoctor VARCHAR(100) NOT NULL
);
```

### Database Connectivity

The project supports two databases:

**MySQL:**
- Used as the default database.
- Database name: hospital_db.
- Database configuration is available in application.properties.

**H2 Database:**
- Used as an alternative when MySQL is unavailable.
- Configured through application-h2.properties.
- Provides persistent local database storage in the data folder.

---

## 9. Application Workflow

The application works through the following steps:

1. The user opens the MediPulse dashboard.
2. The frontend sends HTTP requests to the Spring Boot REST API.
3. The PatientController receives the requests.
4. The controller forwards the operations to the service layer.
5. The service layer validates the information and processes the request.
6. The repository communicates with the database.
7. The database performs the requested operation.
8. The response is returned through the controller.
9. JavaScript updates the dashboard with the latest information.

### Patient Registration Workflow

```text
Start
  |
  v
Open Dashboard
  |
  v
Click Admit Patient
  |
  v
Enter Patient Details
  |
  v
Validate Information
  |
  v
Send POST Request
  |
  v
PatientController
  |
  v
PatientService
  |
  v
PatientRepository
  |
  v
Save in Database
  |
  v
Display Success Message
  |
  v
Refresh Patient Table
  |
  v
End
```

---

## 10. Installation and Setup

Follow these steps to run the project locally.

### Step 1: Install Required Software

Install the following:

1. Java Development Kit (JDK 17 or compatible newer JDK).
2. Eclipse IDE or IntelliJ IDEA.
3. MySQL Server (optional if using H2).
4. Git.
5. Postman (for API testing).

### Step 2: Clone the Repository

Open the terminal and execute:

```bash
git clone https://github.com/NamitaUpadhye/SPRING-BOOT-Hospital-management-system.git
```

### Step 3: Open the Project

Navigate into the project directory:

```bash
cd SPRING-BOOT-Hospital-management-system
```

Open the folder in Eclipse or IntelliJ IDEA as an existing Maven project.

### Step 4: Configure Database

For MySQL, open:

`src/main/resources/application.properties`

Update the following settings according to your MySQL configuration:

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/hospital_db?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC

spring.datasource.username=root

spring.datasource.password=YOUR_MYSQL_PASSWORD
```

Replace `YOUR_MYSQL_PASSWORD` with your actual MySQL password.

The application automatically attempts to use H2 if MySQL is unavailable, unless fallback is disabled.

---

## 11. Running the Application

### Method 1: Using Windows

Double-click:

`run.bat`

Or execute:

```bash
mvnw.cmd clean spring-boot:run
```

### Method 2: Using Linux / Mac

Execute:

```bash
chmod +x mvnw run.sh

./run.sh
```

### Method 3: Using Eclipse IDE

1. Open Eclipse IDE.
2. Import the project as an Existing Maven Project.
3. Wait for Maven dependencies to download.
4. Open `HospitalApplication.java`.
5. Right-click the file.
6. Select Run As → Java Application.

### Step 5: Open the Application

After successful startup, open:

**http://localhost:8080**

The MediPulse dashboard will appear in your browser.

---

## 12. REST API Documentation

Base URL:

```text
http://localhost:8080/api/v1/patients
```

### Patient Management APIs

| Operation | HTTP Method | Endpoint |
|---|---|---|
| Add Patient | POST | /api/v1/patients |
| Get All Patients | GET | /api/v1/patients |
| Get Patient by ID | GET | /api/v1/patients/{patientId} |
| Update Patient | PUT | /api/v1/patients/{patientId} |
| Delete Patient | DELETE | /api/v1/patients/{patientId} |

### Report APIs

| Report | HTTP Method | Endpoint |
|---|---|---|
| Admission Date Report | GET | /api/v1/patients/reports/admissions |
| Ailment Report | GET | /api/v1/patients/reports/ailment |
| Doctor Report | GET | /api/v1/patients/reports/doctor |
| Doctor Patient Count | GET | /api/v1/patients/reports/doctor-counts |

---

## 13. Sample API Requests

### Add Patient

**POST**

```text
http://localhost:8080/api/v1/patients
```

Request Body:

```json
{
    "patientName": "Neha Kulkarni",
    "age": 29,
    "gender": "Female",
    "admissionDate": "2026-11-27",
    "ailment": "Asthma",
    "assignedDoctor": "Dr. Sneha Nair"
}
```

### Get All Patients

**GET**

```text
http://localhost:8080/api/v1/patients
```

### Get Patient by ID

**GET**

```text
http://localhost:8080/api/v1/patients/1
```

### Update Patient

**PUT**

```text
http://localhost:8080/api/v1/patients/1
```

Request Body:

```json
{
    "patientName": "Neha Kulkarni",
    "age": 30,
    "gender": "Female",
    "admissionDate": "2026-11-27",
    "ailment": "Asthma",
    "assignedDoctor": "Dr. Meera Iyer"
}
```

### Delete Patient

**DELETE**

```text
http://localhost:8080/api/v1/patients/1
```

### Admission Date Report

**GET**

```text
http://localhost:8080/api/v1/patients/reports/admissions?start=2026-11-01&end=2026-11-30
```

### Ailment Report

**GET**

```text
http://localhost:8080/api/v1/patients/reports/ailment?ailment=fever
```

### Doctor Report

**GET**

```text
http://localhost:8080/api/v1/patients/reports/doctor?doctor=Dr.%20Meera%20Iyer
```

### Doctor Patient Count

**GET**

```text
http://localhost:8080/api/v1/patients/reports/doctor-counts
```

---

## 14. Postman Testing

The project includes a Postman collection for API testing.

Location:

`docs/postman/`

Files:

1. MediPulse-HMS.postman_collection.json
2. MediPulse-HMS-Local.postman_environment.json

### Steps to Test

1. Open Postman.
2. Click Import.
3. Select the Postman collection JSON file.
4. Import the environment JSON file.
5. Select the MediPulse local environment.
6. Start the Spring Boot application.
7. Execute the API requests.

The collection includes CRUD operations, report requests and validation/error test cases.

---

## 15. Deployment

The project includes a Dockerfile for containerized deployment.

### Docker Configuration

The Dockerfile uses:

- Maven with Eclipse Temurin JDK 21 for building.
- Eclipse Temurin JRE 21 for running the application.
- H2 profile by default.
- Port 10000.

### Build Docker Image

```bash
docker build -t medipulse-hms .
```

### Run Docker Container

```bash
docker run -p 10000:10000 medipulse-hms
```

### Live Application

**Live Website:** https://spring-boot-hospital-management-system-production.up.railway.app

---

## 16. Screenshots

Add screenshots of your actual application here to demonstrate the interface and functionality.

Suggested screenshots:

- Dashboard Home Page
- Patient Registration Form
- Patient Details Table
- Update Patient Interface
- Delete Confirmation
- Admission Date Report
- Ailment Report
- Doctor Report
- Doctor Statistics

Example:

```markdown
![Dashboard](screenshots/dashboard.png)

![Patient Registration](screenshots/patient-registration.png)

![Patient Records](screenshots/patient-records.png)
```

---

## 17. Validation and Exception Handling

The system includes validation to maintain correct patient information.

### Patient Validation

- Patient name is required.
- Age must be between 0 and 120.
- Gender is required.
- Admission date is required.
- Ailment cannot be empty.
- Assigned doctor cannot be empty.

### Exception Handling

The application handles:

- Invalid patient information.
- Patient not found.
- Missing request parameters.
- Incorrect date formats.
- Unsupported HTTP methods.
- Unexpected server errors.

The GlobalExceptionHandler returns structured JSON error responses.

---

## 18. Future Enhancements

The following features can be added in future versions:

- User login and authentication.
- Admin and doctor roles.
- Appointment scheduling.
- Doctor management module.
- Patient medical history.
- Billing and payment management.
- Prescription management.
- Email and SMS notifications.
- Advanced analytics and reporting.

---

## 19. Troubleshooting

| Problem | Solution |
|---|---|
| Java not recognized | Install JDK and configure JAVA_HOME |
| Port 8080 already in use | Change the server port |
| MySQL connection failed | Check MySQL service and credentials |
| Website not loading | Ensure the Spring Boot application is running |
| Bootstrap not loading | Check your internet connection |
| Maven dependencies failing | Check internet connectivity and Maven configuration |
| Old website appearing after deployment | Verify the latest GitHub commit was deployed and clear browser cache |

---

## 20. Author

**Namita Upadhye**

Computer Science and Engineering Student

Alva's Institute of Engineering and Technology

### Connect With Me

- GitHub: [NamitaUpadhye](https://github.com/NamitaUpadhye)
- Project Repository: [MediPulse Hospital Management System](https://github.com/NamitaUpadhye/SPRING-BOOT-Hospital-management-system)

---

## Conclusion

MediPulse Hospital Management System provides a simple and efficient way to manage patient records and hospital information.

This project demonstrates the practical implementation of Java, Spring Boot, RESTful web services, database connectivity, frontend development and software deployment.

<img width="1475" height="912" alt="Screenshot 2026-11-29 223232" src="https://github.com/user-attachments/assets/c65c9842-0cf9-45e3-9efe-77f1b6eb53bc" />

<img width="1622" height="672" alt="Screenshot 2026-11-29 214141" src="https://github.com/user-attachments/assets/ab355af8-abc4-4007-b1fd-97b9e857a092" />

<img width="796" height="657" alt="Screenshot 2026-11-29 223640" src="https://github.com/user-attachments/assets/57b17748-7cc8-47ce-9832-3ce20bdf1854" />

<img width="792" height="651" alt="Screenshot 2026-11-29 223516" src="https://github.com/user-attachments/assets/73ae0399-96bf-4145-9fe8-8d33e5b6f595" />





