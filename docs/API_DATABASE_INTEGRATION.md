# API and Database Integration Documentation

## 1. Overview

This document describes the integration between the SakaySense FastAPI backend and its PostgreSQL database.

The integration enables the backend to authenticate users, retrieve PUV information, and access passenger-counting records.

## 2. Technology Stack

| Component | Technology |
|---|---|
| Backend Framework | FastAPI |
| Database | PostgreSQL 18 |
| Database Driver | Psycopg 3 |
| Authentication | JWT Bearer Token |
| Data Format | JSON |
| API Documentation | OpenAPI / Swagger UI |

## 3. API Router Integration

The main FastAPI application registers three routers:

- PUV Management
- Authentication
- Counting Records

The registered API operations include:

| Endpoint | Method | Function |
|---|---|---|
| /puvs/ | GET | Retrieve PUV records |
| /puvs/ | POST | Create PUV |
| /puvs/{puv_id} | GET | Retrieve individual PUV |
| /puvs/{puv_id} | PUT | Update PUV |
| /puvs/{puv_id} | DELETE | Delete PUV |
| /api/auth/login | POST | Authenticate user |
| /api/auth/me | GET | Retrieve current account |
| /api/auth/logout | POST | Secure logout |
| /api/auth/operators | GET | Retrieve operators |
| /api/auth/operators | POST | Create operator |
| /api/counting-records | GET | Retrieve counting records |
| /api/counting-records | POST | Submit counting record |
| /health | GET | Check API health |
| /db-health | GET | Check database connection |

## 4. Database Connectivity

The backend uses a centralized database connection function in `backend/db.py`.

Database connection parameters are loaded through environment variables.

The Psycopg driver establishes the PostgreSQL connection, allowing FastAPI endpoints to execute SQL queries and retrieve database records.

The database health endpoint executes:

```sql
SELECT 1;
```

The successful response confirms that the backend can communicate with PostgreSQL.

## 5. Authentication and API Communication

The authentication endpoint accepts user credentials through a JSON request.

Upon successful authentication, the API returns a JWT access token.

Protected endpoints use the Bearer authentication scheme to validate requests.

The current-account endpoint retrieves the authenticated user's account information.

## 6. Integration Verification

The integration was verified using FastAPI TestClient.

### Test Results

| Test | Expected Result | Actual Result | Status |
|---|---|---|---|
| Admin login | HTTP 200 | HTTP 200 | Passed |
| Current account | HTTP 200 | HTTP 200 | Passed |
| PUV retrieval | HTTP 200 | HTTP 200 | Passed |
| Counting-record retrieval | HTTP 200 | HTTP 200 | Passed |
| API health | HTTP 200 | HTTP 200 | Passed |
| PostgreSQL health | HTTP 200 | HTTP 200 | Passed |

### Retrieved Database Records

| Data | Retrieved Records |
|---|---:|
| PUV records | 5 |
| Passenger-counting records | 31 |

The API returned the expected JSON responses and successfully retrieved records from the configured PostgreSQL database.

## 7. Conclusion

The SakaySense backend successfully integrates FastAPI with PostgreSQL.

The verification demonstrated successful authentication, protected API access, PUV record retrieval, passenger-counting record retrieval, and database connectivity.

The successful integration tests demonstrate that the backend can communicate with the database and provide application data through its API endpoints.