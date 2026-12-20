# Part D – Semester-Project Endpoint Inventory

**Project:** PUV Passenger Counting Using YOLO-Based Computer Vision
**System Name:** SakaySense
**Backend:** FastAPI
**Database:** PostgreSQL
**Schema:** passenger_counting

## Endpoint Inventory

| Endpoint ID | Requirement / Use Case | HTTP Method | Route / Path | Authorized Role(s) | Handler / Service | PostgreSQL Data Domain |
|---|---|---|---|---|---|---|
| EP-01 | Authenticate user and obtain access token | POST | /api/auth/login | Public | login() | users_tbl |
| EP-02 | Retrieve the currently authenticated user's account information | GET | /api/auth/me | Admin, Operator | get_my_account() | users_tbl |
| EP-03 | Log out the authenticated user and revoke the access token | POST | /api/auth/logout | Admin, Operator | logout() | revoked_tokens_tbl |
| EP-04 | View the list of registered PUVs | GET | /puvs/ | Admin, Operator | get_puvs() | puvs_tbl |
| EP-05 | Register a new PUV | POST | /puvs/ | Admin | create_puv() | puvs_tbl |
| EP-06 | View the details of a specific registered PUV | GET | /puvs/{puv_id} | Admin, Operator | get_puv() | puvs_tbl |
| EP-07 | Upload a PUV image and perform passenger counting using YOLO | POST | /api/counting-records | Admin, Operator | create_counting_record() / passenger_worker.py | counting_records_tbl, detection_tbl |
| EP-08 | Retrieve saved passenger-counting records | GET | /api/counting-records | Admin, Operator | list_counting_records() | counting_records_tbl, puvs_tbl, users_tbl |

## Notes

1. All protected endpoints require a valid Bearer access token.
2. Only administrators can register new PUVs.
3. Passenger counting accepts an image encoded in Base64, a PUV ID, and a confidence threshold.
4. The passenger-counting endpoint returns HTTP 201 Created when a counting record is successfully created.
5. The local YOLO worker processes the uploaded image and detects visible persons.
6. PostgreSQL stores the counting records and corresponding detection details.
7. The endpoint inventory covers the existing implemented features of SakaySense and does not include proposed future features.
