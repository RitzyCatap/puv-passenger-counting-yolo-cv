# SakaySense Frontend

This directory contains the Flutter client for SakaySense: PUV Passenger Counting Using YOLO-Based Computer Vision.

## Responsibilities

- Login and role-aware navigation for Admin and Operator users.
- Dashboard, PUV Management, Passenger Counting, Counting History, Live Records, and Reports screens.
- REST communication with the FastAPI backend.
- Display of passenger counts, detection results, and bounding boxes.

## Requirements

- Flutter SDK with a Dart SDK satisfying the constraint in `pubspec.yaml` (`^3.14.0`).
- A running and reachable SakaySense FastAPI backend.

## Install dependencies

```powershell
flutter pub get
```

## Run locally

The debug fallback in `lib/constants/api_config.dart` uses `http://127.0.0.1:8000` for web/desktop and `http://10.0.2.2:8000` for the Android emulator. To override it:

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

Replace the URL if the backend is running on a different host or port.

## Production build

Always supply the production API URL when building a release:

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://alhaitam.tail660e8e.ts.net
```

The application intentionally requires `API_BASE_URL` in release mode. Do not build a production APK without the correct backend URL.

## Main source folders

- `lib/constants/` – API and UI constants.
- `lib/models/` – data models.
- `lib/routes/` – application navigation.
- `lib/screens/` – application pages.
- `lib/services/` – API, authentication, counting, PUV, and session services.
- `lib/widgets/` – reusable UI components.

For the complete system architecture and user instructions, see the repository root `README.md` and `docs/`.
