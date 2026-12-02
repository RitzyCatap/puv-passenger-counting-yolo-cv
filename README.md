# SakaySense

## PUV Passenger Counting Using YOLO-Based Computer Vision

SakaySense is a web-based passenger-counting system for Public Utility Vehicles (PUVs). It combines a Flutter Web interface, a FastAPI backend, PostgreSQL storage, and a YOLO-based computer-vision worker to estimate passenger counts from uploaded vehicle images.

> **Project status:** The team reported that the deployed website, backend health check, database health check, passenger-counting workflow, and Android release build were working during final verification on December 2, 2026. See [`docs/TESTING_EVIDENCE.md`](docs/TESTING_EVIDENCE.md) for the checks reported by the team.

## 1. Main users

- **Admin** – manages PUV records, creates and views Operator accounts, and has access to system-wide counting information.
- **Operator** – views registered PUVs, submits passenger-counting images, and views their own counting history.

The backend enforces Admin-only permissions for PUV creation, updating, and deletion, and for Operator-account management.

## 2. Main capabilities

- Secure login using email and password.
- Role-based access for Admin and Operator accounts.
- Admin PUV registration, viewing, editing, and deletion.
- Operator read-only access to PUV records.
- Passenger image upload and YOLO-based passenger detection.
- Display of passenger count and detection bounding boxes.
- Storage of counting records and individual detection coordinates in PostgreSQL.
- Counting history with pagination and role-based record visibility.
- Dashboard and reporting screens in the Flutter interface.

## 3. System architecture

```mermaid
flowchart TD
    A[Flutter Web / Android client] -->|HTTPS REST requests| B[FastAPI application]
    B --> C[Authentication and authorization]
    B --> D[PUV and counting API routes]
    D --> E[PostgreSQL database]
    D --> F[Passenger worker process]
    F --> G[YOLO detection model]
    F --> H[Normalized image and detection result]
    H --> D
    D --> E
    B --> I[Health endpoints]
```

The Flutter client communicates with FastAPI through REST endpoints. FastAPI authenticates requests, checks the user's role, validates input, invokes the separate passenger-detection worker when a counting request is received, and stores counting results in PostgreSQL.

## 4. Technology stack

| Layer | Technology evidenced in the project |
|---|---|
| Web and mobile UI | Flutter / Dart |
| Backend API | FastAPI / Python |
| Database | PostgreSQL |
| PostgreSQL driver | Psycopg 3 |
| Authentication | JWT using PyJWT |
| Password hashing | Argon2id using `argon2-cffi` |
| Detection | Ultralytics YOLO in a separate AI Python environment |
| Image processing | Pillow in the AI worker environment |
| Web hosting | Cloudflare Pages |
| Public backend access | Tailscale Funnel (current deployment arrangement reported by the team) |
| Source control | Git and GitHub |

The backend dependency file pins FastAPI 0.162.0, Uvicorn 0.54.0, Psycopg 3.3.6, Pydantic 2.14.1, PyJWT 2.15.1, and `argon2-cffi` 25.1.0. The Flutter package declares the Dart SDK constraint `^3.14.0`; use the Flutter/Dart toolchain installed and verified by the project team.

## 5. Repository structure

```text
.
├── backend/
│   ├── app/
│   │   ├── api/routes/       # Authentication, PUV, and counting endpoints
│   │   ├── core/             # Authorization, rate limit, password and token security
│   │   └── services/         # Passenger detection worker
│   ├── tests/                # Backend tests
│   ├── main.py               # FastAPI application
│   ├── public_main.py        # Public deployment wrapper
│   ├── db.py                 # PostgreSQL connection configuration
│   ├── create_admin.py       # Initial Admin creation utility
│   └── requirements.txt
├── database/
│   ├── 01_create_database.sql
│   ├── 02_create_schema.sql
│   └── 03_add_token_revocation.sql
├── frontend/
│   ├── lib/                  # Flutter screens, models, routes, services and widgets
│   └── pubspec.yaml
├── docs/
│   ├── SYSTEM_DOCUMENTATION.md
│   ├── USER_MANUAL.md
│   ├── DEVELOPMENT_METHODOLOGY.md
│   ├── TESTING_EVIDENCE.md
│   └── FINAL_REVIEW_NOTES.md
└── README.md
```

## 6. Current deployment addresses

- **Frontend:** https://puv-passenger-counting-yolo-cv.pages.dev
- **Backend API base URL:** https://alhaitam.tail660e8e.ts.net

These are the addresses reported and checked by the team on December 2, 2026. The backend is reached through the team's Tailscale Funnel arrangement. The backend host, FastAPI process, and Funnel must remain available for the hosted frontend to communicate with the API. A Cloudflare Pages deployment alone does not keep the backend running.

## 7. Local development setup

### Backend

1. Install a compatible Python version and PostgreSQL.
2. Create the project database and schema using the SQL scripts in `database/` in the correct order.
3. Configure the backend environment file. The exact PostgreSQL variable names are defined in `backend/db.py` and must be read from that file; do not guess them.
4. Set `JWT_SECRET_KEY` to a securely generated secret of at least 32 UTF-8 bytes. Never commit this secret.
5. Install the pinned backend packages from `backend/requirements.txt` in the backend virtual environment.
6. Configure the separate AI Python environment, Pillow, Ultralytics, and the trained model file. The worker does not use the backend virtual environment by default.
7. Create the initial Admin account using the project's `backend/create_admin.py` utility and its supported options.

For local development, the FastAPI application is defined in `backend/main.py`. The public deployment wrapper is defined separately in `backend/public_main.py`. Confirm which ASGI entry point and port are intended for the environment before starting a server; do not start a second backend if one is already running.

### Frontend

From the `frontend/` directory:

```powershell
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

The local debug fallback in `frontend/lib/constants/api_config.dart` uses `http://127.0.0.1:8000` for desktop/web and `http://10.0.2.2:8000` for Android emulator access. Set `API_BASE_URL` explicitly when the backend is hosted elsewhere.

### Release builds

The production build requires an explicit API base URL. The team used this command for the Android release build:

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://alhaitam.tail660e8e.ts.net
```

The Flutter configuration deliberately throws an error in release mode if `API_BASE_URL` is not configured.

## 8. Important configuration

The counting backend reads these optional environment overrides:

- `SAKAYSENSE_AI_PYTHON` – path to the Python executable for the separate AI environment.
- `SAKAYSENSE_MODEL_PATH` – path to the trained YOLO model file.
- `SAKAYSENSE_IMAGE_STORAGE` – directory where normalized counting images are stored.

The code's defaults are Windows-oriented paths under `%LOCALAPPDATA%\SakaySense`. Configure these paths for the actual host machine. The model weights and AI environment are runtime assets and are not created by the backend requirements installation.

The JWT module reads `JWT_SECRET_KEY`. Database connection settings are handled in `backend/db.py`.

## 9. API overview

| Method | Endpoint | Access |
|---|---|---|
| GET | `/health` | Public health check |
| GET | `/db-health` | Defined in `main.py`; verify public routing before relying on it |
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

See [`docs/SYSTEM_DOCUMENTATION.md`](docs/SYSTEM_DOCUMENTATION.md) for request constraints, response behavior, and the data model.

## 10. Security and privacy reminders

- Passwords are stored as Argon2id hashes, not plaintext.
- JWT access tokens are signed using HS256 and expire after 30 minutes.
- Token identifiers are checked against the PostgreSQL revocation table.
- Protected endpoints validate the token and current database role.
- Admin-only operations are enforced in the backend, not only hidden in the UI.
- Counting images are stored on the backend host; the database stores the image path and detection metadata.
- Never commit `.env`, database passwords, JWT secrets, access tokens, private test data, or personal records.

## 11. Supporting documentation

- [System Documentation](docs/SYSTEM_DOCUMENTATION.md)
- [User Manual](docs/USER_MANUAL.md)
- [Development Methodology](docs/DEVELOPMENT_METHODOLOGY.md)
- [Testing Evidence](docs/TESTING_EVIDENCE.md)
- [Final Review Notes](docs/FINAL_REVIEW_NOTES.md)
