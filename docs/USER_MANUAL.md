# SakaySense User Manual

## 1. Purpose

This guide explains the main tasks available to SakaySense Admin and Operator users. The exact labels may vary slightly with the current interface version.

## 2. User roles

### Admin

An Admin can:
- Sign in to the system.
- View the Admin Dashboard.
- View registered PUV records.
- Register, edit, and delete PUV records.
- Create and view Operator accounts through the user-management functions.
- Access system-wide counting information and reports.

### Operator

An Operator can:
- Sign in to the system.
- View registered PUV records.
- Submit images for passenger counting.
- View their own counting history and related results.

An Operator cannot register, edit, or delete PUV records. These permissions are enforced by the backend.

## 3. Signing in and signing out

1. Open the SakaySense website or installed application.
2. Enter the email address and password assigned to your account.
3. Select the login/sign-in control.
4. The system opens the dashboard appropriate to your role.
5. To end the session, use the application's Logout control.

Access tokens expire after 30 minutes. Logging out revokes the current token. If a session is no longer valid, sign in again.

## 4. Admin: managing PUV records

1. Sign in using an Admin account.
2. Open **PUV Management**.
3. To register a PUV, select the Add/Register PUV control.
4. Enter the PUV type and a positive passenger capacity.
5. Save the record and check for the success confirmation.
6. To edit a record, select its Edit action, update the fields, and save.
7. To delete a record, select Delete and confirm the action if prompted.

PUV type is limited to 1–50 characters after trimming whitespace. Capacity must be greater than zero. A counting record is retained if its PUV is deleted; the database sets that historical record's `puv_id` to NULL.

## 5. Operator: viewing PUV records

1. Sign in using an Operator account.
2. Open **PUV Management** or the PUV list available in the interface.
3. View the registered PUV information.

The Operator interface is read-only for PUV management. Register, Edit, and Delete actions are unavailable to Operators, and direct API requests for Admin-only operations are rejected by the backend.

## 6. Passenger counting

1. Sign in as Admin or Operator.
2. Open **Passenger Counting**.
3. Select the applicable registered PUV.
4. Choose a supported passenger image (JPEG or PNG).
5. Set the confidence threshold if the interface provides that control. The backend request default is 0.25 and the accepted range is 0–1.
6. Start the counting process.
7. Wait for processing to finish. Avoid submitting another image while the current inference is running.
8. Review the passenger count and displayed bounding boxes.
9. Check that the counting result appears in Counting History.

### Image requirements

- JPEG or PNG only.
- Maximum decoded image size: 10 MiB.
- The worker rejects images over 25 million pixels and multi-frame files.
- The backend normalizes accepted images before storage and inference.

A bounding box represents a detected passenger. If a box appears to overlap another box or a passenger is missed, record the image and result as a test observation. Do not manually alter a result and describe it as a model output.

## 7. Counting History

1. Open **Counting History**.
2. Review the available records and their PUV, passenger count, operator, timestamp, and status information.
3. Use the available search or filter controls if present.
4. Admin users can access all counting records. Operators receive only their own records from the history API.

The API supports pagination using `limit` and `offset`. The default page size is 100 and the maximum is 200.

## 8. Dashboard and Reports

- Open the Dashboard to review the summary information available to your role.
- Open Reports to review the reporting views provided by the current application.
- Confirm that displayed totals correspond to the saved counting records before using them in a presentation or report.

This manual does not claim export or filtering functions unless they are visible in the deployed interface.

## 9. Common errors and recommended actions

| Message or behavior | Recommended action |
|---|---|
| Invalid email or password | Recheck the account credentials. Repeated login attempts may be rate-limited. |
| Session invalid or expired | Sign in again. |
| Access denied / 403 | Confirm that the requested action is allowed for your role. Ask an Admin if the action requires Admin permission. |
| Unsupported image | Use a JPEG or PNG image. |
| Image exceeds size limit | Use an image smaller than the 10 MiB upload limit. |
| Another image is being processed | Wait for the current inference to finish, then retry. |
| Passenger detection unavailable | Notify the system administrator; the model or AI runtime may be unavailable on the backend host. |
| Counting history unavailable | Notify the system administrator; the database connection may be unavailable. |
| Unable to connect to server | Check that the network is available and the backend host/Funnel is running. Do not start another backend process without checking the existing process first. |

## 10. Responsible use

- Use images that the project team is authorized to process.
- Avoid sharing images containing identifiable passengers outside the authorized project/testing context.
- Do not share passwords, access tokens, or database credentials.
- Report suspicious counts, repeated failures, or unexpected access to the system administrator.
