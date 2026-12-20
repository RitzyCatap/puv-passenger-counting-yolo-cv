# Part F – Server-Side Validation and Error Matrix

**Project:** PUV Passenger Counting Using YOLO-Based Computer Vision
**System Name:** SakaySense
**Selected Operation:** EP-07 – Passenger Counting
**HTTP Method:** POST
**Route:** /api/counting-records

## Server-Side Validation and Error Matrix

| Field / Rule | Client-Side Check | Server-Side Check | Business / Security Reason | Error Status | Safe Error Message / Code |
|---|---|---|---|---|---|
| Authentication token | Flutter checks whether an access token is available before sending the request. | FastAPI verifies the Bearer access token through authentication dependency. | Prevents unauthorized access to passenger-counting operations. | 401 Unauthorized | Invalid or missing authentication token. |
| User role | Flutter displays functions according to the user's assigned role. | Backend allows only admin and operator roles. | Ensures that only authorized users can perform passenger counting. | 403 Forbidden | Access denied. |
| image_base64 | Flutter checks that an image is selected and converted to Base64 before submission. | Pydantic checks the string length; backend validates Base64 encoding and rejects empty image data. | Prevents invalid or empty image uploads from reaching the detection worker. | 400 Bad Request / 422 Unprocessable Entity | Invalid image encoding or unsupported image content. |
| Image file size | Flutter checks that the selected image does not exceed 10 MB. | Backend checks the decoded image size against the 10 MB maximum. | Prevents oversized uploads and excessive processing resource usage. | 413 Payload Too Large | Image exceeds 10 MB. |
| Image format | Flutter accepts supported image formats such as JPEG and PNG. | Backend checks the image signature and the worker validates the actual image content. | Ensures that only supported image files are processed. | 400 Bad Request / 422 Unprocessable Entity | Only JPEG and PNG images are supported, or image is invalid. |
| confidence_threshold | Flutter provides a numeric confidence threshold with a default value of 0.25 and range of 0 to 1. | Pydantic validates the value as a finite number between 0 and 1. | Ensures valid YOLO detection settings and prevents invalid threshold values. | 422 Unprocessable Entity | Invalid confidence threshold. |
| puv_id | Flutter requires the user to select a registered PUV. | Pydantic checks that the PUV ID is a positive integer; backend verifies that the selected PUV exists in PostgreSQL. | Prevents counting records from being associated with a nonexistent PUV. | 422 Unprocessable Entity / 404 Not Found | Invalid PUV ID or selected PUV was not found. |
| Concurrent image processing | Flutter displays a processing state while an image is being counted. | Backend uses a bounded semaphore to prevent another image from being processed simultaneously. | Prevents overlapping inference operations and excessive resource usage. | 429 Too Many Requests | Another image is being processed. |
| Detection timeout | Flutter displays a loading state while waiting for the result. | Backend enforces a 90-second timeout for the YOLO worker. | Prevents requests from waiting indefinitely during image processing. | 504 Gateway Timeout | Passenger detection timed out. |
| Database operation | Flutter displays an error if the counting request cannot be completed. | Backend checks database operations and handles database exceptions without exposing internal SQL details. | Protects database integrity and avoids exposing sensitive implementation information. | 503 Service Unavailable | Unable to save counting record. |

## Validation Notes

1. Client-side validation improves usability but does not replace server-side validation.
2. The backend is responsible for enforcing authentication, authorization, image validation, and business rules.
3. Error responses provide safe messages without exposing passwords, raw SQL, internal file paths, or stack traces.
4. Passenger-counting records and detection details are saved only after successful processing and database operations.
5. The selected PUV must exist before the counting record can be stored.
