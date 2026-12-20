# Part G – Conceptual API-to-PostgreSQL Mapping

**Project:** PUV Passenger Counting Using YOLO-Based Computer Vision
**System Name:** SakaySense
**Database:** puv_passenger_counting_dev
**Schema:** passenger_counting

## API-to-PostgreSQL Mapping

| Endpoint | Service / Business Operation | Data Action | IT108 Data Domain / Entity | Returned Result |
|---|---|---|---|---|
| EP-01 – POST /api/auth/login | Authenticate user credentials and generate an access token. | Read user account information and verify the stored password hash. | users_tbl | Access token, token type, expiration, and authenticated user information. |
| EP-02 – GET /api/auth/me | Retrieve the currently authenticated user's account information. | Read the authenticated user's account record. | users_tbl | User ID, full name, email, and role. |
| EP-03 – POST /api/auth/logout | Log out the authenticated user and revoke the access token. | Insert the revoked token record and perform applicable expired-token cleanup. | revoked_tokens_tbl | Logout confirmation. |
| EP-04 – GET /puvs/ | Retrieve the list of registered Public Utility Vehicles. | Read registered PUV records. | puvs_tbl | List of available PUV information. |
| EP-05 – POST /puvs/ | Register a new Public Utility Vehicle. | Insert a new PUV record. | puvs_tbl | Newly registered PUV information. |
| EP-06 – GET /puvs/{puv_id} | Retrieve the details of a specific PUV. | Read the PUV record matching the supplied PUV ID. | puvs_tbl | Details of the selected PUV. |
| EP-07 – POST /api/counting-records | Process an uploaded PUV image using YOLO and save the passenger-counting result. | Read the selected PUV; insert the counting record and its corresponding detection details. | puvs_tbl, counting_records_tbl, detection_tbl | Passenger count, detection results, counting record ID, PUV ID, processing status, timestamp, and annotated image data. |
| EP-08 – GET /api/counting-records | Retrieve saved passenger-counting records. | Read counting records and retrieve related user and PUV information through database joins. | counting_records_tbl, users_tbl, puvs_tbl | Counting history containing operator, PUV, passenger count, confidence threshold, timestamp, and status. |

## Mapping Notes

1. The API handlers and backend services manage communication between the Flutter application and PostgreSQL.
2. Authentication operations use the existing user account data domain.
3. PUV management operations access the existing PUV data domain.
4. Passenger counting reads the selected PUV record and stores the counting result and detection details in their corresponding data domains.
5. Counting history retrieves related information from existing data domains through database queries and joins.
6. The mapping references the existing IT108 database design. It does not introduce a new ERD, normalization process, database keys, constraints, or physical schema.
7. PostgreSQL access remains on the backend. The Flutter client communicates with the REST API instead of directly accessing database tables.
