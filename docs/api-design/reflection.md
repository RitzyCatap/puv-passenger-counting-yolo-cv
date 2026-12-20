# Part H – Post-Laboratory Reflection

**Project:** PUV Passenger Counting Using YOLO-Based Computer Vision
**System Name:** SakaySense

### 1. Which endpoint is the most security-sensitive in your project? What authentication and authorization checks must happen before it executes?

The `POST /api/counting-records` endpoint is the most security-sensitive because it accepts an uploaded image and performs passenger detection. Before execution, the backend must verify the user's Bearer access token and check that the authenticated user has an authorized role, either Admin or Operator. This prevents unauthorized users from accessing the passenger-counting operation.

### 2. Give one validation rule that must be enforced on the server even if Flutter already checks it. Why?

The backend must validate the uploaded image's Base64 content, file format, and decoded file size even if Flutter performs client-side checks. Client-side validation can be bypassed, so server-side validation is necessary to prevent invalid or excessively large files from reaching the image-processing service.

### 3. Which API response was difficult to connect to a Flutter UI state? Explain how the interface should respond.

The HTTP 429 response is challenging because it indicates that another image is currently being processed and the counting service is busy. Flutter should stop the loading indicator, display a clear message that the request cannot be processed yet, and allow the operator to retry after a short wait.

### 4. Where should the handler stop and the service begin in your project?

The FastAPI handler, `create_counting_record()`, should handle the incoming request, authentication and authorization dependencies, request validation, and coordination of the operation. The passenger-counting service, implemented through `passenger_worker.py`, should handle the YOLO inference, person detection, passenger count, and annotated image generation. This separation keeps the API handler organized and the computer-vision logic independent.

### 5. Which API contract detail must your group finalize before implementation?

The group must finalize the exact request and response JSON fields, their data types, and the expected HTTP status codes and error responses. In particular, the uploaded image representation, PUV ID, confidence threshold, passenger count, and annotated image response must remain consistent between Flutter and FastAPI.
