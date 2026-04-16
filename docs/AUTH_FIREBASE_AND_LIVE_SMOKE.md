# Auth Enablement: Firebase + Live Backend Smoke

Last updated: 2026-04-16

## What Is Implemented
- Auth backend selection via compile-time flag:
  - `AUTH_PROVIDER=mock` (default)
  - `AUTH_PROVIDER=remote`
  - `AUTH_PROVIDER=firebase`
- Firebase Auth flows:
  - Email/password register + login
  - Phone OTP login (SMS code)
  - Email OTP-style login via Firebase email sign-in link
  - Google sign-in
  - Apple sign-in
- Firestore persistence for user profiles in collection `users`.
- Session restore on splash (`restoreSession`) before route decision.
- Live backend smoke test harness for remote API login contract.

## Firestore User Document Shape
Collection: `users`
Document ID: Firebase Auth `uid`

Required fields written by app:
- `uid`
- `fullName`
- `email`
- `phone`
- `phoneNormalized`
- `location`
- `role` (`consumer` or `farmer`)
- `farmName` (nullable)
- `provider`
- `createdAt`
- `updatedAt`

## Firebase Console Setup (Required)
1. Create/select Firebase project.
2. Enable Authentication providers:
   - Email/Password
   - Phone
   - Google
   - Apple (with Apple developer configuration)
3. Enable Firestore in Native mode.
4. Add Android app with package ID matching build config.
5. Add iOS app with bundle ID matching build config.
6. Download config files:
   - Android: `google-services.json` -> `android/app/google-services.json`
   - iOS: `GoogleService-Info.plist` -> `ios/Runner/GoogleService-Info.plist`
7. For email link sign-in, configure authorized domain + Dynamic Links/Action links as required by Firebase project.

## Startup Fail-Safe Behavior
- When `AUTH_PROVIDER=firebase` is used and Firebase initialization fails, the app now starts with a guarded auth service instead of crashing at launch.
- Login/register/social/OTP actions return a clear setup error message that points to missing Firebase platform files.
- Guest login remains available so non-auth screens can still be exercised.

## Quick Preflight Check (Before Device Run)
PowerShell:

```powershell
Test-Path .\android\app\google-services.json
Test-Path .\ios\Runner\GoogleService-Info.plist
```

Both commands must return `True` for full Firebase auth validation.

## Apple Sign-In Notes
- Apple sign-in requires capability enablement in Apple Developer/Xcode.
- Ensure your iOS bundle identifier and Apple Service ID are correctly configured.

## Run Modes
### Firebase mode
```bash
flutter run \
  --dart-define=AUTH_PROVIDER=firebase \
  --dart-define=USE_MOCK_BACKEND=false \
  --dart-define=FIREBASE_EMAIL_LINK_URL=https://<your-domain>/login \
  --dart-define=ANDROID_PACKAGE_NAME=com.example.mad_mini_project \
  --dart-define=IOS_BUNDLE_ID=com.example.madMiniProject \
  --dart-define=DEFAULT_PHONE_COUNTRY_CODE=+94
```

### Remote API mode
```bash
flutter run \
  --dart-define=AUTH_PROVIDER=remote \
  --dart-define=USE_MOCK_BACKEND=false \
  --dart-define=API_BASE_URL=https://<your-api-host>
```

### Mock mode (default)
```bash
flutter run
```

## Live Backend Smoke Test (Remote)
This test is intentionally gated and only runs when all flags are provided.

```bash
flutter test test/live_auth_backend_smoke_test.dart \
  --dart-define=LIVE_AUTH_SMOKE=true \
  --dart-define=LIVE_AUTH_BASE_URL=https://<your-api-host> \
  --dart-define=LIVE_LOGIN_IDENTIFIER=<seed-user-email-or-phone> \
  --dart-define=LIVE_LOGIN_PASSWORD=<seed-user-password>
```

If any required define is missing, the test is skipped with an explicit reason in test output.

## Current OTP UX Behavior
- Password mode: standard email/phone + password login.
- OTP mode:
  - Phone input: sends SMS OTP and verifies 6-digit code.
  - Email input: sends email sign-in link and expects pasted link for verification.
