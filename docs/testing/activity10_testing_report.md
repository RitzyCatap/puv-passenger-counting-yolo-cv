\# IT110 – Laboratory Activity 10

\## Testing the FastAPI Backend and Resolving API Errors



\*\*System Name:\*\* SakaySense  

\*\*Project Title:\*\* PUV Passenger Counting Using YOLO-Based Computer Vision  

\*\*Backend:\*\* FastAPI  

\*\*Database:\*\* PostgreSQL  

\*\*GitHub Repository:\*\* https://github.com/RitzyCatap/puv-passenger-counting-yolo-cv  

\*\*Branch:\*\* system-integration  

\*\*Latest Commit:\*\* 5a3349d9870054c007886442deaf9a15454fed1a



\## 1. Objective



The objective of this activity is to test the SakaySense backend, verify database connectivity, test the implemented API endpoints, identify API errors, and document their resolutions.



\## 2. Backend Execution



The backend is started from the project root using:



```powershell

cd .\\backend

python -m uvicorn main:app --reload --host 127.0.0.1 --port 8000

```



\*\*Backend URL:\*\* http://127.0.0.1:8000  

\*\*Swagger UI:\*\* http://127.0.0.1:8000/docs



\## 3. Health and Database Verification



| Test | Endpoint | Result |

|---|---|---|

| Backend health | GET /health | Passed – HTTP 200 |

| Database health | GET /db-health | Passed – connected |

| Swagger UI | /docs | Passed – loaded |



\## 4. API Endpoint Test Results



| Method | Endpoint | Result |

|---|---|---|

| POST | /api/auth/login | Passed – HTTP 200 |

| GET | /api/auth/me | Passed – HTTP 200 |

| POST | /api/auth/logout | Passed – HTTP 200 |

| GET | /api/auth/operators | Passed – HTTP 200 |

| POST | /api/auth/operators | Not tested |

| GET | /puvs/ | Passed – HTTP 200 |

| POST | /puvs/ | Passed – HTTP 201 |

| GET | /puvs/{puv\_id} | Passed – HTTP 200 |

| PUT | /puvs/{puv\_id} | Passed – HTTP 200 |

| DELETE | /puvs/{puv\_id} | Passed – HTTP 200 |

| POST | /api/counting-records | Passed – HTTP 201 |

| GET | /api/counting-records | Passed – HTTP 200 |



The API inventory contains 14 operations, including the two health endpoints.



\## 5. Passenger Counting Test



| Field | Actual Result |

|---|---|

| Endpoint | POST /api/counting-records |

| HTTP Status | 201 Created |

| PUV ID | 2 |

| Confidence Threshold | 0.25 |

| Passenger Count | 8 |

| Processing Status | completed |



An actual JPEG image was converted into Base64 and submitted to the passenger counting endpoint. The resulting counting records were also retrieved successfully.



\## 6. Error Log, Diagnosis, and Resolution



| Error Encountered | Diagnosis | Resolution |

|---|---|---|

| HTTP 401 Unauthorized | Missing, invalid, or expired bearer token | Logged in again and supplied valid authentication |

| HTTP 400 Invalid image encoding | Placeholder text was submitted instead of actual Base64 image data | Converted the JPEG image into Base64 using PowerShell |

| Invalid email or password | Initial PowerShell login credentials did not match | Re-entered the correct credentials |

| HTTP 401 during logout | Request lacked valid authentication | Authorized the request and retested successfully |



The unauthorized responses demonstrated that protected endpoints require authentication. These were not considered backend defects.



\## 7. Screenshot Evidence



All screenshots are stored in `docs/testing/screenshots/`.



1\. S01\_health\_check.png – Backend health check

2\. S02\_swagger\_ui.png – Swagger UI

3\. S03\_database\_health.png – Database connectivity

4\. S04\_login\_success.png – Successful login

5\. S05\_auth\_unauthorized.png – Unauthorized request

6\. S06\_get\_my\_account.png – Authenticated account request

7\. S07\_logout\_success.png – Successful logout

8\. S08\_list\_operators.png – List operators

9\. S09\_get\_puvs.png – List registered PUVs

10\. S10\_get\_specific\_puv.png – Retrieve a specific PUV

11\. S11\_create\_puv.png – Create a PUV

12\. S12\_update\_puv.png – Update a PUV

13\. S13\_delete\_puv.png – Delete a PUV

14\. S14\_list\_counting\_records.png – List counting records

15\. S15\_create\_counting\_record.png – Successful passenger counting



\## 8. Reflection



This activity helped me understand how to test API endpoints, verify database connectivity, and diagnose backend errors using Swagger UI and PowerShell.



One challenge was receiving HTTP 401 Unauthorized responses when accessing protected endpoints. I learned that a valid bearer token is required for authenticated requests. Another challenge was submitting an actual image to the passenger counting endpoint. The initial request failed because the image field contained placeholder text instead of valid Base64 data. I resolved this by converting an actual JPEG image into Base64 using PowerShell.



The successful passenger counting request returned HTTP 201 Created with a completed processing status. I also verified that the resulting records could be retrieved through the API.



This activity improved my understanding of authentication, request validation, error diagnosis, and backend testing. The successful tests provide evidence that the tested backend operations are functioning. Further integration testing with the Flutter frontend is still necessary.



\## 9. Repository Information



\*\*GitHub:\*\* https://github.com/RitzyCatap/puv-passenger-counting-yolo-cv



\*\*Branch:\*\* system-integration



\*\*Latest Commit:\*\* 5a3349d9870054c007886442deaf9a15454fed1a



\*\*Repository Status:\*\* Clean and synchronized before this documentation update.



\---



\*\*End of Activity 10 Report\*\*

