# SakaySense System Documentation

## 1. System overview

SakaySense is a web-based PUV passenger-counting system. It accepts a passenger image from an authenticated user, invokes a YOLO detection worker, displays the detected passenger count and bounding boxes, and stores the counting record and individual detections in PostgreSQL.

The system has two roles: **Admin** and **Operator**. The backend enforces role permissions on protected endpoints.

## 2. Architecture and component responsibilities

### 2.1 Flutter client

The Flutter application contains authentication, dashboards, PUV Management, Passenger Counting, Counting History, Live Records, Reports, and reusable UI components. API configuration is centralized in `frontend/lib/constants/api_config.dart`.

The release build requires `API_BASE_URL` to be supplied with `--dart-define`. The local debug fallback is `http://127.0.0.1:8000` for web/desktop and `http://10.0.2.2:8000` for the Android emulator.

### 2.2 FastAPI backend

`backend/main.py` creates the FastAPI application, configures CORS, includes the PUV, authentication, and counting routers, and defines `/health` and `/db-health`.

CORS origins in the inspected source are:

- `http://localhost:8080`
- `http://127.0.0.1:8080`
- `https://puv-passenger-counting-yolo-cv.pages.dev`

Allowed methods include GET, POST, PUT, PATCH, DELETE, and OPTIONS. Allowed request headers include Accept, Content-Type, and Authorization. Credentialed CORS is disabled.

### 2.3 Passenger worker

The counting API invokes `backend/app/services/passenger_worker.py` as a separate process using the configured AI Python executable and model path. This isolates model inference from the main API process.

### 2.4 PostgreSQL

PostgreSQL stores users, PUV records, counting records, individual detections, counting status audit rows, and revoked token identifiers.

## 3. Main data flow

1. The user signs in through the Flutter interface.
2. The backend verifies the email and password and issues a signed access token.
3. The Flutter client sends the token in the Authorization Bearer header for protected requests.
4. For passenger counting, the client sends a PUV ID, a confidence threshold, and a base64-encoded JPEG or PNG image.
5. The backend validates the request and image signature, checks that the worker and model files exist, and acquires a single-inference lock.
6. The worker validates and normalizes the image, performs YOLO detection, and returns a JSON result with the passenger count and bounding-box coordinates.
7. The backend stores the normalized image on the host and inserts the counting record and each detection in a PostgreSQL transaction.
8. The backend returns the count, detection information, and normalized image data to the client.
9. The history endpoint retrieves records according to the authenticated user's role.

## 4. Database design

Database name: `puv_passenger_counting_db`
Schema: `passenger_counting`

| Table | Purpose / key fields |
|---|---|
| `users_tbl` | User identity, full name, email, password hash, role, and creation timestamp. Role constraint permits `admin` and `operator`. |
| `puvs_tbl` | PUV ID, PUV type, capacity, and creation timestamp. Capacity must be greater than zero. |
| `counting_records_tbl` | User, optional PUV, image path, passenger count, confidence threshold, processing timestamp, and status. |
| `detection_tbl` | Individual detected passenger class, confidence, bounding-box coordinates, and associated counting record. |
| `counting_status_audit_tbl` | Counting record ID, old status, new status, and change timestamp. |
| `revoked_tokens_tbl` | Revoked JWT ID (`token_id`), user ID, token expiry, and revocation timestamp. Added by `03_add_token_revocation.sql`. |

### Relationships and constraints

- Each counting record references a user. Deleting a referenced user is restricted by the foreign key.
- A counting record's PUV reference uses `ON DELETE SET NULL`, so deleting a PUV does not delete the historical counting record.
- Individual detection rows reference a counting record with `ON DELETE CASCADE`.
- Passenger count cannot be negative.
- Confidence threshold and detection confidence must be between 0 and 1.
- Counting status is constrained to `pending`, `processing`, `completed`, or `failed`.
- PUV capacity must be greater than zero.

The SQL scripts are located in `database/` and should be applied in this order: `01_create_database.sql`, `02_create_schema.sql`, then `03_add_token_revocation.sql`.

## 5. API endpoints and authorization

| Method | Endpoint | Permission | Purpose |
|---|---|---|---|
| GET | `/health` | Public | API health response. |
| GET | `/db-health` | Public in `main.py` | Executes a simple PostgreSQL query. Public wrapper access must be confirmed separately. |
| POST | `/api/auth/login` | Public, rate-limited | Verify credentials and issue JWT. |
| GET | `/api/auth/me` | Authenticated | Return the current user's account details. |
| POST | `/api/auth/logout` | Authenticated | Add the current token ID to the revocation table. |
| GET | `/api/auth/operators` | Admin | List Operator accounts. |
| POST | `/api/auth/operators` | Admin | Create an Operator account. |
| GET | `/puvs/` | Admin or Operator | List registered PUVs. |
| GET | `/puvs/{puv_id}` | Admin or Operator | Retrieve one PUV. |
| POST | `/puvs/` | Admin | Register a PUV. |
| PUT | `/puvs/{puv_id}` | Admin | Update a PUV. |
| DELETE | `/puvs/{puv_id}` | Admin | Delete a PUV. |
| POST | `/api/counting-records` | Authenticated Admin or Operator | Process a passenger image and save the result. |
| GET | `/api/counting-records` | Authenticated | Retrieve counting history. Admin sees all records; Operator sees their own records. |

### Important request rules

**Login**
- Email length: 1–150 characters.
- Password length: 1–128 characters.
- Email is trimmed and converted to lowercase before lookup.
- Invalid email/password responses use a common message. A dummy password hash is verified when an account lookup does not produce exactly one result, reducing account-enumeration timing differences.
- Login requests pass through a rate-limit dependency; the exact configured rate limit should be read from `backend/app/core/rate_limit.py` before stating a numeric limit.

**Operator account creation**
- Full name: 1–100 characters, then trimmed and checked for non-empty content.
- Email: 1–150 characters and checked against a basic email pattern.
- Password: 8–128 characters and passed through the password hasher.
- Duplicate email returns HTTP 409.

**PUV create/update**
- `puv_type`: 1–50 characters; whitespace is trimmed and whitespace-only values are rejected.
- `capacity`: integer greater than zero.
- Invalid Pydantic request data is rejected by FastAPI validation.

**Passenger counting**
- `image_base64`: required base64 string with a maximum length derived from a 10 MiB raw-image limit.
- `confidence_threshold`: default 0.25; allowed range 0–1.
- `puv_id`: positive 32-bit integer.
- Only JPEG and PNG signatures are accepted.
- The image must be non-empty and no larger than 10 MiB after decoding.
- Only one inference runs at a time in the current process; a concurrent request can receive HTTP 429.
- Counting history supports `limit` (default 100, range 1–200) and `offset` (default 0, minimum 0).

## 6. Authentication and security controls

### Password storage

The backend uses Argon2id through `argon2-cffi`. The configured parameters in `security.py` are time cost 3, memory cost 65,536 KiB, parallelism 4, hash length 32 bytes, and salt length 16 bytes. Password validation permits 8–128 characters and rejects whitespace-only passwords.

### JWT access tokens

- Algorithm: HS256.
- Issuer: `sakaysense-api`.
- Audience: `sakaysense-client`.
- Lifetime: 30 minutes.
- Required claims include subject, role, issued-at, not-before, expiry, JWT ID, issuer, audience, and token type.
- Only `admin` and `operator` roles are accepted.
- The signing secret is read from `JWT_SECRET_KEY` and must be at least 32 UTF-8 bytes.

### Token revocation

Logout stores the JWT ID in `passenger_counting.revoked_tokens_tbl`. Protected requests check that the token ID has not been revoked and that the user's current database role matches the token role. Expired revocation entries are cleaned during logout.

### Role enforcement

The backend's `require_admin` dependency returns HTTP 403 for non-Admin users attempting Admin-only operations. The frontend's hidden or disabled controls are not the security boundary; backend authorization is.

### Public request wrapper

`backend/public_main.py` wraps the FastAPI application with:

- A maximum request-body size of 15 MiB.
- An allowlist of public paths.
- HTTP 404 for paths not in the allowlist.
- HTTP 413 for invalid or excessive request sizes.

**Deployment configuration must be checked:** the inspected `public_main.py` allowlist contains `/health`, PUV paths, the listed authentication paths, and `/api/counting-records`. It does **not** include `/db-health`, `/docs`, or `/openapi.json`, although `/db-health` is defined in `main.py`. The team reported that the deployed `/db-health` check worked. Confirm the actual production ASGI entry point and deployed wrapper before documenting `/db-health` or Swagger as publicly accessible.

## 7. YOLO passenger-detection pipeline

The inspected worker:

1. Opens the input image with Pillow.
2. Accepts JPEG or PNG only.
3. Rejects images over 25,000,000 pixels and multi-frame images.
4. Applies EXIF orientation and converts the image to RGB.
5. Resizes the image so its dimensions fit within 1920 × 1920 while preserving aspect ratio.
6. Saves a normalized JPEG at quality 90.
7. Loads the configured Ultralytics model and verifies that it is a detection model with exactly one class named `passenger`.
8. Runs prediction with image size 640, IoU 0.45, maximum 300 detections, CPU device, and the request's confidence threshold.
9. Filters non-finite coordinates and invalid boxes, clamps coordinates to the image boundaries, and returns passenger detections.

The passenger count is the number of accepted detection boxes. The worker returns image dimensions, passenger count, confidence threshold, and each detection's class, confidence, and coordinates (`x1`, `y1`, `x2`, `y2`).

### Runtime assets

The counting route uses a separate AI Python executable and model file. Optional environment overrides are:

- `SAKAYSENSE_AI_PYTHON`
- `SAKAYSENSE_MODEL_PATH`
- `SAKAYSENSE_IMAGE_STORAGE`

The code defaults to Windows paths under `%LOCALAPPDATA%\SakaySense`. The backend's `requirements.txt` does not include the YOLO/Pillow runtime dependencies shown in the worker; those belong in the separate AI environment.

## 8. Error handling

| Condition | HTTP response observed in source |
|---|---:|
| Missing, invalid, expired, or revoked authentication | 401 |
| Authenticated user lacks Admin permission | 403 |
| Invalid image encoding, empty image, or unsupported image signature | 400 |
| Image exceeds the 10 MiB raw-image limit | 413 |
| Worker rejects an unsupported or invalid image | 422 |
| Another inference is already running | 429 |
| Counting worker times out | 504 |
| Worker/model/database service unavailable | 503 |
| Unexpected counting failure | 500 |
| PUV or account not found | 404 or the route-specific response |
| Duplicate Operator email | 409 |
| Pydantic request validation failure | 422 |

## 9. Deployment arrangement

The team reported these current addresses on December 2, 2026:

- Cloudflare Pages frontend: `https://puv-passenger-counting-yolo-cv.pages.dev`
- Backend API: `https://alhaitam.tail660e8e.ts.net`

The frontend's release configuration must point to the backend using `API_BASE_URL`. The team reported that the public backend health and database health checks worked. The backend is reached through the team's Tailscale Funnel setup; availability therefore depends on the backend host and Funnel remaining active.

## 10. Team-reported verification summary

The team reported successful checks for Admin and Operator permissions, logout/token revocation, invalid PUV input validation, HTTPS requests, desktop/mobile UI layout, form validation, success/loading/empty/error states, passenger image upload, YOLO passenger detection, bounding-box display, correct count on the test image, counting-history persistence, invalid text-file rejection without an application crash or saved record, and backend/database health checks.

Detailed evidence and qualifications are in `TESTING_EVIDENCE.md`.

## 11. Known limits and review points

- Detection accepts JPEG and PNG only.
- Raw uploaded image size is limited to 10 MiB; the public wrapper has a 15 MiB request-body limit.
- Worker rejects images over 25 million pixels and multi-frame images.
- The model is configured for one class: `passenger`.
- Inference uses CPU and allows up to 300 detections.
- Only one inference is processed at a time by the current process lock.
- The team observed one overlapping bounding box in its sample-image test. This should be recorded as a minor observation, not hidden or described as perfect detection.
- Counting images are stored on the backend host. Ensure that host storage is backed up and access-controlled.
- Confirm the actual production ASGI entry point because the public wrapper's allowlist and the reported public database-health check do not currently match.
