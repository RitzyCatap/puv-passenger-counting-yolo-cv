# SakaySense

## PUV Passenger Counting Using YOLO-Based Computer Vision

SakaySense is a web-based passenger-counting system for Public Utility Vehicles (PUVs). It combines a Flutter Web interface, a FastAPI backend, PostgreSQL storage, and a YOLO-based computer-vision worker to estimate passenger counts from uploaded vehicle images.

> **Project status:** The team reported that the deployed website, backend health check, database health check, passenger-counting workflow, and Android release build were working during final verification. See [Testing Evidence](docs/TESTING_EVIDENCE.md) for the checks reported by the team.

---

## 1. Project Overview

SakaySense aims to assist passenger counting in public utility vehicles through computer vision. Instead of relying entirely on manual counting, authorized users can upload images of PUV interiors and allow the system to detect visible passengers.

The system also provides centralized PUV information management, user authentication, passenger-counting records, and historical data retrieval.

### Project Objectives

- Develop a system that detects and counts visible passengers from uploaded PUV images.
- Provide an interface for managing PUV information.
- Store and retrieve passenger-counting records.
- Implement secure authentication and role-based access.
- Integrate Flutter, FastAPI, PostgreSQL, and YOLO-based passenger detection.

## 2. Main Users and Roles

| User Role | Responsibilities |
|---|---|
| **Admin** | Manages PUV records, creates and views Operator accounts, and accesses system-wide counting information. |
| **Operator** | Views registered PUVs, submits passenger-counting images, and views their own counting history. |

The backend enforces Admin-only permissions for PUV creation, updating, deletion, and Operator-account management.

## 3. Features and Functionalities

- Secure login using email and password.
- Role-based access for Admin and Operator accounts.
- Admin PUV registration, viewing, editing, and deletion.
- Operator read-only access to PUV records.
- Passenger image upload and YOLO-based passenger detection.
- Display of passenger counts and detection bounding boxes.
- Storage of counting records and individual detection coordinates in PostgreSQL.
- Counting history with pagination and role-based record visibility.
- Dashboard and reporting screens.
- Authentication token revocation and login rate limiting.
- Database-backed record management.

## 4. System Architecture

SakaySense follows a client-server architecture with a separate passenger-detection worker.

```mermaid
flowchart TD
    A[Flutter Web / Android Client] -->|HTTPS REST Requests| B[FastAPI Backend]
    B --> C[Authentication and Authorization]
    B --> D[PUV and Counting API Routes]
    D --> E[PostgreSQL Database]
    D --> F[Passenger Detection Worker]
    F --> G[YOLO Detection Model]
    F --> H[Normalized Image and Detection Results]
    H --> D
    D --> E
    B --> I[Health Endpoints]
```

### System Workflow

1. The user logs in through the Flutter application.
2. Flutter communicates with FastAPI through REST API requests.
3. FastAPI authenticates the user and checks their role.
4. The authenticated user submits a PUV interior image.
5. The backend validates the request and invokes the passenger-detection worker.
6. The YOLO model processes the image and identifies visible passengers.
7. The detection results are returned to the backend.
8. Counting records and detection information are stored in PostgreSQL.
9. The frontend displays the passenger count and detection results.

## 5. Technology Stack

| Layer | Technology |
|---|---|
| Web and mobile interface | Flutter / Dart |
| Backend API | FastAPI / Python |
| Database | PostgreSQL |
| PostgreSQL driver | Psycopg 3 |
| Authentication | JWT using PyJWT |
| Password hashing | Argon2id using `argon2-cffi` |
| Object detection | Ultralytics YOLO |
| Image processing | Pillow |
| Web hosting | Cloudflare Pages |
| Public backend access | Tailscale Funnel |
| Source control | Git and GitHub |

The backend dependency file pins FastAPI 0.162.0, Uvicorn 0.54.0, Psycopg 3.3.6, Pydantic 2.14.1, PyJWT 2.15.1, and `argon2-cffi` 25.1.0.

## 6. Repository Structure

```text
puv-passenger-counting-yolo-cv/
├── .github/
├── backend/
│   ├── app/
│   │   ├── api/
│   │   │   └── routes/
│   │   │       ├── auth.py
│   │   │       ├── counting_records.py
│   │   │       └── puvs.py
│   │   ├── core/
│   │   └── services/
│   ├── tests/
│   ├── main.py
│   ├── public_main.py
│   ├── db.py
│   ├── create_admin.py
│   └── requirements.txt
├── database/
│   ├── 01_create_database.sql
│   ├── 02_create_schema.sql
│   ├── 03_add_token_revocation.sql
│   ├── 04_advanced_database_features.sql
│   ├── 05_data_integrity_transactions.sql
│   └── 06_query_optimization.sql
├── frontend/
│   ├── android/
│   ├── assets/
│   ├── lib/
│   │   ├── constants/
│   │   ├── models/
│   │   ├── routes/
│   │   ├── screens/
│   │   ├── services/
│   │   ├── theme/
│   │   ├── utils/
│   │   └── widgets/
│   ├── test/
│   ├── web/
│   ├── pubspec.yaml
│   └── README.md
├── docs/
│   ├── API_DATABASE_INTEGRATION.md
│   ├── BACKUP_AND_RECOVERY.md
│   ├── DATABASE_SECURITY.md
│   ├── DEVELOPMENT_METHODOLOGY.md
│   ├── FINAL_REVIEW_NOTES.md
│   ├── QUERY_OPTIMIZATION.md
│   ├── SAKAYSENSE_DATABASE_DESIGN.md
│   ├── SakaySense_Methodology_Matrix_IT110.docx
│   ├── SYSTEM_DOCUMENTATION.md
│   ├── TESTING_EVIDENCE.md
│   ├── TRANSACTION_MANAGEMENT.md
│   └── USER_MANUAL.md
├── README.md
└── .gitignore
```

## 7. Deployment Information

### Deployed Frontend

[https://puv-passenger-counting-yolo-cv.pages.dev](https://puv-passenger-counting-yolo-cv.pages.dev)

### Backend API

[https://alhaitam.tail660e8e.ts.net](https://alhaitam.tail660e8e.ts.net)

The frontend is hosted using Cloudflare Pages, while the backend is accessed through the team's Tailscale Funnel arrangement.

> **Deployment requirement:** The backend host, FastAPI process, PostgreSQL service, and Tailscale Funnel must remain available for the hosted frontend to communicate with the API.

A Cloudflare Pages deployment alone does not keep the backend running.

## 8. Local Development Setup

### 8.1 Backend Setup

**Prerequisites:**

- Python
- PostgreSQL
- Git
- Access to the trained YOLO model and its separate AI Python environment

**Steps:**

1. Clone the repository.

   ```powershell
   git clone https://github.com/RitzyCatap/puv-passenger-counting-yolo-cv.git
   cd puv-passenger-counting-yolo-cv
   ```

2. Navigate to the backend directory.

   ```powershell
   cd backend
   ```

3. Create and activate a virtual environment.

   ```powershell
   python -m venv .venv
   .\.venv\Scripts\Activate.ps1
   ```

4. Install the backend dependencies.

   ```powershell
   pip install -r requirements.txt
   ```

5. Create the PostgreSQL database and execute the SQL scripts in the repository's `database/` directory in their intended order.

6. Configure the backend environment file. Check `backend/db.py` for the exact PostgreSQL environment variable names.

7. Set `JWT_SECRET_KEY` to a securely generated secret of at least 32 UTF-8 bytes. Never commit this secret.

8. Configure the separate AI Python environment, Pillow, Ultralytics, and the trained model file. The worker does not use the backend virtual environment by default.

9. Create the initial Admin account using the project's `backend/create_admin.py` utility and its supported options.

10. Start the FastAPI application using the appropriate ASGI entry point for the intended environment. Confirm the intended entry point and port before starting a server.

### 8.2 Frontend Setup

Navigate to the frontend directory:

```powershell
cd frontend
```

Install Flutter dependencies:

```powershell
flutter pub get
```

Run the application locally in Chrome:

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

The local debug fallback uses:

- **Desktop/Web:** `http://127.0.0.1:8000`
- **Android emulator:** `http://10.0.2.2:8000`

Set `API_BASE_URL` explicitly when the backend is hosted elsewhere.

### 8.3 Android Release Build

The production build requires an explicit API base URL.

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://alhaitam.tail660e8e.ts.net
```

The Flutter configuration requires `API_BASE_URL` to be configured for release builds.

## 9. Important Configuration

The passenger-counting backend supports the following environment overrides:

| Variable | Purpose |
|---|---|
| `SAKAYSENSE_AI_PYTHON` | Python executable for the separate AI environment |
| `SAKAYSENSE_MODEL_PATH` | Location of the trained YOLO model |
| `SAKAYSENSE_IMAGE_STORAGE` | Directory for normalized counting images |
| `JWT_SECRET_KEY` | JWT signing secret |
| `DB_HOST` | PostgreSQL host |
| `DB_PORT` | PostgreSQL port |
| `DB_NAME` | PostgreSQL database name |
| `DB_USER` | PostgreSQL username |
| `DB_PASSWORD` | PostgreSQL password |
| `DB_SCHEMA` | PostgreSQL schema |

The AI environment and trained model weights are runtime requirements and are not automatically installed through the backend requirements file.

Database connection settings are handled in `backend/db.py`. Verify the actual environment variable names against that file before deployment.

## 10. API Overview

| Method | Endpoint | Access |
|---|---|---|
| GET | `/health` | Public health check |
| GET | `/db-health` | Database health check |
| POST | `/api/auth/login` | Public login with rate limiting |
| GET | `/api/auth/me` | Authenticated user |
| POST | `/api/auth/logout` | Authenticated user |
| GET | `/api/auth/operators` | Admin only |
| POST | `/api/auth/operators` | Admin only |
| GET | `/puvs/` | Authenticated Admin or Operator |
| GET | `/puvs/{puv_id}` | Authenticated Admin or Operator |
| POST | `/puvs/` | Admin only |
| PUT | `/puvs/{puv_id}` | Admin only |
| DELETE | `/puvs/{puv_id}` | Admin only |
| POST | `/api/counting-records` | Authenticated Admin or Operator |
| GET | `/api/counting-records` | Authenticated; Admin sees all, Operator sees own records |

For additional request details, validation rules, and database relationships, see [System Documentation](docs/SYSTEM_DOCUMENTATION.md) and [API and Database Integration](docs/API_DATABASE_INTEGRATION.md).

## 11. Database Design and Management

SakaySense uses PostgreSQL for persistent storage and structured data management.

The database supports:

- User account management.
- PUV information management.
- Passenger-counting records.
- Individual detection information.
- Counting status audit records.
- Revoked authentication tokens.

The project also includes database improvements covering:

- Data integrity constraints.
- Transaction management and ACID principles.
- Query optimization.
- Database security.
- Backup and recovery procedures.

Refer to the supporting database documentation in the `docs/` directory for implementation details.

## 12. Security and Privacy

SakaySense implements security measures to protect user accounts and application data.

- Passwords are stored using Argon2id hashing, not plaintext.
- JWT access tokens are signed using HS256 and expire after 30 minutes.
- Token identifiers are checked against the PostgreSQL revocation table.
- Protected endpoints validate authentication and the current database role.
- Admin-only operations are enforced in the backend.
- Login rate limiting helps prevent excessive authentication attempts.
- Database credentials and secret keys are maintained in server-side environment configuration.
- Counting images are stored on the backend host, while the database stores image paths and detection metadata.

> **Privacy reminder:** Use only authorized images and appropriate test data. Avoid publicly distributing identifiable passenger images, personal records, or credentials.

## 13. Testing and Verification

The project underwent backend, frontend, API, database, and functional verification.

Recorded verification results include:

| Test / Verification | Result |
|---|---|
| Backend automated tests | 40 tests passed |
| Flutter static analysis | No issues found |
| Backend syntax check | Passed |
| API health check | HTTP 200 |
| Database health check | PostgreSQL connected |
| Authentication | Verified |
| Authorization | Verified |
| PUV management | Verified |
| Counting-record retrieval | Verified |
| Live API integration | Verified |

The team also reported successful testing of passenger image upload, YOLO detection, bounding-box display, passenger-count display, and counting-history retrieval.

For detailed evidence, see [Testing Evidence](docs/TESTING_EVIDENCE.md).

## 14. Supporting Documentation

The repository includes the following technical and project documents:

| Document | Description |
|---|---|
| [System Documentation](docs/SYSTEM_DOCUMENTATION.md) | System architecture, components, and functionality |
| [User Manual](docs/USER_MANUAL.md) | Instructions for using the system |
| [Development Methodology](docs/DEVELOPMENT_METHODOLOGY.md) | Development process and methodology |
| [Methodology Matrix](docs/SakaySense_Methodology_Matrix_IT110.docx) | Project methodology matrix |
| [Database Design](docs/SAKAYSENSE_DATABASE_DESIGN.md) | Database structure and design |
| [API and Database Integration](docs/API_DATABASE_INTEGRATION.md) | Backend and database integration |
| [Database Security](docs/DATABASE_SECURITY.md) | Database security assessment |
| [Backup and Recovery](docs/BACKUP_AND_RECOVERY.md) | Database backup and recovery procedures |
| [Transaction Management](docs/TRANSACTION_MANAGEMENT.md) | Transaction handling and ACID principles |
| [Query Optimization](docs/QUERY_OPTIMIZATION.md) | Database query optimization |
| [Testing Evidence](docs/TESTING_EVIDENCE.md) | Software verification and testing records |
| [Final Review Notes](docs/FINAL_REVIEW_NOTES.md) | Final project review documentation |

## 15. Contributors and Contributions

SakaySense was developed collaboratively, with members contributing to different parts of the project.

| Contributor | Contributions |
|---|---|
| **Jezer Ayuban** | Flutter frontend development and UI/UX implementation, system integration, application testing, deployment configuration, security improvements, and technical documentation. |
| **Ritzy Berna Catap** | Initial FastAPI backend development, initial PUV management CRUD endpoints, initial PostgreSQL database schema, and preparation of the Google Forms evaluation questionnaire. |
| **Lor** | Assistance with passenger image dataset collection and coordination of respondent survey distribution. |

Contributions are described according to the work performed by each member. Additional documentation contributions will be reflected after their completion and verification.

## 16. Version Control

The project uses Git and GitHub for source-code management and collaboration.

**Repository:**

[https://github.com/RitzyCatap/puv-passenger-counting-yolo-cv](https://github.com/RitzyCatap/puv-passenger-counting-yolo-cv)

The `system-integration` branch contains the team's integrated development work. Refer to the latest verified branch when reviewing the completed project.

The repository excludes environment files, secrets, Python virtual environments, and generated cache files through `.gitignore`.

---

**SakaySense — PUV Passenger Counting Using YOLO-Based Computer Vision**

*Developed as an academic project by the SakaySense team.*