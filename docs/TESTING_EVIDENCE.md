# SakaySense Testing and Verification Evidence

## 1. Purpose and evidence status

This record summarizes manual checks reported by the SakaySense team during final verification on December 2, 2026. The results below are **team-reported observations from the conversation and test session**, not an independently executed automated test report. Add screenshots, test data identifiers, tester names, and exact timestamps from the group's own evidence folder before formal submission if the instructor requires them.

## 2. Authentication and authorization checks

| Test | Expected result | Team-reported result |
|---|---|---|
| Operator can view PUV records | Request allowed | Passed |
| Operator attempts PUV registration | Not permitted | Passed |
| Operator attempts PUV editing | Not permitted | Passed |
| Operator attempts PUV deletion | Not permitted | Passed |
| Operator direct DELETE request | HTTP 403 Forbidden | Passed; received 403 |
| Logout request | HTTP 200 success | Passed; received 200 |
| Reuse old token after logout on `/api/auth/me` | HTTP 401 Unauthorized | Passed; received 401 |
| Invalid PUV payload | Validation rejection | Passed; received HTTP 422 |
| HTTPS request URL | HTTPS scheme | Passed; team confirmed HTTPS URL |

The backend source confirms that PUV creation, updating, and deletion depend on the Admin authorization dependency. The Operator role is not permitted to perform those operations.

## 3. User-interface checks

| Test | Team-reported result |
|---|---|
| Desktop pages inspected | Passed; team reported all inspected pages were working |
| Mobile responsive layout | Passed; team reported no overlapping elements |
| Empty required PUV form | Passed; red validation messages appeared and the record was not submitted |
| Successful PUV registration | Passed; success confirmation appeared |
| Loading, success, empty, and error states | Team reported the remaining four UI states were working |
| Temporary PUV cleanup | Team reported the test record was removed |

## 4. Passenger detection and history checks

| Test | Expected result | Team-reported result |
|---|---|---|
| Upload supported image | Upload accepted | Passed |
| Passenger detection | Passenger detections returned | Passed |
| Bounding boxes | Boxes displayed around detections | Passed; one box overlap was observed |
| Passenger count on supplied test image | Match the known test count of 6 | Passed; team reported count of 6 |
| Save counting record | New record stored | Passed |
| Counting History | New record visible | Passed |
| Invalid `.txt` upload | Rejected without crash or saved counting record | Passed; team reported no crash and no new history record |

**Qualification:** The six-passenger test used a supplied test image and demonstrates a functional end-to-end workflow for that sample. It does not establish general model accuracy across all PUV images. The observed overlapping bounding box should remain documented as a minor visual observation.

## 5. Deployment and integration checks

| Check | Team-reported result |
|---|---|
| Cloudflare Pages website | Working |
| Backend `/health` | Working; returned healthy status |
| Backend `/db-health` | Working; team confirmed successful database health response |
| PostgreSQL connectivity | Working according to `/db-health` check |
| HTTPS backend communication | Working |
| Android release APK | Built successfully; reported output size 51.8 MB |
| Git branch synchronization | `system-integration` matched `origin/system-integration` at the time checked |

Current addresses reported by the team:

- Frontend: `https://puv-passenger-counting-yolo-cv.pages.dev`
- Backend: `https://alhaitam.tail660e8e.ts.net`

## 6. Source-code review observations

The inspected backend source contains the following controls:

- Argon2id password hashing.
- HS256 JWT access tokens with a 30-minute lifetime.
- Token revocation checked against PostgreSQL.
- Role checks against the current database user record.
- Admin-only PUV mutation and Operator-account management.
- Image type, size, and worker validation.
- Single-inference lock and worker timeout handling.
- Database transaction for counting record and detection inserts.

A deployment-entrypoint discrepancy needs confirmation: `main.py` defines `/db-health`, but the inspected `public_main.py` path allowlist does not include `/db-health`. The team reported the public database health URL working. Confirm which ASGI app is actually deployed before final submission; do not modify the production service solely to resolve this documentation discrepancy without testing.

## 7. Evidence still to attach

- Screenshot of Admin PUV create/edit/delete.
- Screenshot or Swagger response showing Operator PUV mutation rejected with 403.
- Screenshot or record of logout 200 followed by old-token `/api/auth/me` 401. Never include the token itself.
- Screenshot of invalid PUV request returning 422.
- Desktop and mobile interface screenshots.
- Passenger-counting result screenshot showing the test image, boxes, and count.
- Counting History screenshot showing the saved result.
- Invalid `.txt` rejection screenshot and history showing no new record.
- Frontend and backend health-check screenshots.
- Actual survey results and evaluation summary, if required by the course.

Never include passwords, JWT access tokens, database credentials, `.env` content, or identifiable passenger data in evidence screenshots.
