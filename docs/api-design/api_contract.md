\# Part E – Initial API Contract



\*\*Project:\*\* PUV Passenger Counting Using YOLO-Based Computer Vision

\*\*System Name:\*\* SakaySense

\*\*Backend:\*\* FastAPI

\*\*Database:\*\* PostgreSQL



\## 1. EP-01 – User Login



| Contract Field | Description |

|---|---|

| Contract ID / Feature | EP-01 – User Login |

| HTTP Method + Route | POST /api/auth/login |

| Purpose / Related Use Case | Authenticates a registered user and provides an access token. |

| Authorized Role(s) | Public – Admin and Operator |

| Required Headers | Content-Type: application/json |

| Path / Query Parameters | None |

| Request JSON Body | email: string, required, 1–150 characters. password: string, required, 1–128 characters. |

| Server-Side Validation | Checks required fields and length limits, normalizes email, verifies password hash, checks allowed user role, and applies login rate limiting. |

| Success Response | 200 OK – access\_token, token\_type, expires\_in, and user object containing user\_id, full\_name, email, and role. |

| Error Responses | 401 Unauthorized – Invalid email or password. 422 Unprocessable Entity – Invalid request fields. 429 Too Many Requests – Login rate limit exceeded. 503 Service Unavailable – Authentication service unavailable. |

| PostgreSQL Data Domain | users\_tbl |



Example Request:



&#x20;   {

&#x20;     "email": "operator@example.com",

&#x20;     "password": "ExamplePass123!"

&#x20;   }



\## 2. EP-07 – Passenger Counting



| Contract Field | Description |

|---|---|

| Contract ID / Feature | EP-07 – Passenger Counting |

| HTTP Method + Route | POST /api/counting-records |

| Purpose / Related Use Case | Uploads a PUV image and performs passenger detection using YOLO. |

| Authorized Role(s) | Admin, Operator |

| Required Headers | Content-Type: application/json; Authorization: Bearer <token> |

| Path / Query Parameters | None |

| Request JSON Body | image\_base64: string, required. confidence\_threshold: float, optional, default 0.25, range 0–1. puv\_id: integer, required, positive value. |

| Server-Side Validation | Verifies authentication and role, validates Base64 image encoding, checks image content and JPEG/PNG format, enforces 10 MB maximum size, validates confidence threshold and PUV ID, and confirms that the selected PUV exists. |

| Success Response | 201 Created – passenger\_count, detections, count\_id, puv\_id, status, processed\_at, and image\_base64. |

| Error Responses | 400 Bad Request – Invalid image encoding, empty image, or unsupported format. 401 Unauthorized – Invalid token. 403 Forbidden – Access denied. 404 Not Found – Selected PUV not found. 413 Payload Too Large – Image exceeds 10 MB. 422 Unprocessable Entity – Invalid request or unsupported image content. 429 Too Many Requests – Another image is being processed. 500 Internal Server Error – Passenger counting failed. 503 Service Unavailable – Detection or database service unavailable. 504 Gateway Timeout – Detection timed out. |

| PostgreSQL Data Domain | puvs\_tbl, counting\_records\_tbl, detection\_tbl, users\_tbl |



Example Request:



&#x20;   {

&#x20;     "image\_base64": "<base64-encoded-image>",

&#x20;     "confidence\_threshold": 0.25,

&#x20;     "puv\_id": 1

&#x20;   }



\## 3. EP-04 – View Registered PUVs



| Contract Field | Description |

|---|---|

| Contract ID / Feature | EP-04 – View Registered PUVs |

| HTTP Method + Route | GET /puvs/ |

| Purpose / Related Use Case | Retrieves registered PUVs for selection during passenger counting. |

| Authorized Role(s) | Admin, Operator |

| Required Headers | Authorization: Bearer <token> |

| Path / Query Parameters | None |

| Request JSON Body | None |

| Server-Side Validation | Verifies access token and user authorization. |

| Success Response | 200 OK – Returns a list of registered PUV records. |

| Error Responses | 401 Unauthorized – Invalid or missing token. 503 Service Unavailable – Database service unavailable. |

| PostgreSQL Data Domain | puvs\_tbl |



\## 4. EP-08 – View Passenger Counting Records



| Contract Field | Description |

|---|---|

| Contract ID / Feature | EP-08 – View Passenger Counting Records |

| HTTP Method + Route | GET /api/counting-records |

| Purpose / Related Use Case | Retrieves saved passenger-counting records and related operator and PUV information. |

| Authorized Role(s) | Admin, Operator |

| Required Headers | Authorization: Bearer <token> |

| Path / Query Parameters | limit: integer, optional, default 100, range 1–200. offset: integer, optional, default 0, minimum 0. |

| Request JSON Body | None |

| Server-Side Validation | Verifies access token, validates pagination values, and restricts operators to their own records. Administrators can retrieve all records. |

| Success Response | 200 OK – Returns count\_id, user\_id, operator\_name, puv\_id, puv\_type, passenger\_count, confidence\_threshold, processed\_at, and status. |

| Error Responses | 401 Unauthorized – Invalid or missing token. 422 Unprocessable Entity – Invalid pagination parameters. 503 Service Unavailable – Counting history unavailable. |

| PostgreSQL Data Domain | counting\_records\_tbl, users\_tbl, puvs\_tbl |



\---



\# 15. HTTP Status Codes and Structured Responses



| Status Code | Meaning in SakaySense |

|---|---|

| 200 OK | Successful retrieval of information. |

| 201 Created | Successfully created a passenger-counting record. |

| 400 Bad Request | Invalid image encoding or unsupported image format. |

| 401 Unauthorized | Missing or invalid authentication. |

| 403 Forbidden | Authenticated user lacks permission. |

| 404 Not Found | Selected PUV does not exist. |

| 409 Conflict | Resource conflict, when applicable. |

| 413 Payload Too Large | Uploaded image exceeds 10 MB. |

| 422 Unprocessable Entity | Request or image validation failed. |

| 429 Too Many Requests | Rate limit exceeded or processing is busy. |

| 500 Internal Server Error | Unexpected server failure. |

| 503 Service Unavailable | Database or detection service unavailable. |

| 504 Gateway Timeout | Passenger detection timed out. |



\# 16. JSON Request / Response and Error Design



\## Example Success Response



HTTP 201 Created



&#x20;   {

&#x20;     "passenger\_count": 5,

&#x20;     "detections": \[],

&#x20;     "count\_id": 125,

&#x20;     "puv\_id": 1,

&#x20;     "status": "completed",

&#x20;     "processed\_at": "2026-12-20T10:30:00",

&#x20;     "image\_base64": "<base64-encoded-annotated-image>"

&#x20;   }



\## Example Error Response



HTTP 404 Not Found



&#x20;   {

&#x20;     "detail": "Selected PUV was not found."

&#x20;   }



The API uses predictable JSON response fields and safe error messages. Passwords, password hashes, raw SQL, and internal stack traces are not returned to the client. Authentication tokens are returned only when login is successful.



\## Contract Quality Checklist



\- \[x] Contracts are understandable without implementation code.

\- \[x] HTTP methods and routes match the documented use cases.

\- \[x] Server-side validation protects data integrity and access.

\- \[x] Passwords, secrets, and internal stack traces are not exposed.

\- \[x] Request and response fields use consistent names and types.

\- \[x] Expected failure cases have documented status codes and safe messages.
