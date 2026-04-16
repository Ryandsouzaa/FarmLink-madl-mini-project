# Release Quality Gates

Last updated: 2026-04-15

Use this as the minimum bar before declaring deployable readiness.

## Gate 1: Build and Static Checks
- flutter analyze passes with zero issues.
- flutter test passes.
- Android debug build and release build complete.

## Gate 2: Backend Contract Confidence
- Every integrated endpoint has request/response contract documented.
- Repository layer has unit tests for success and failure mapping.
- Authentication token/session handling is validated.

## Gate 3: Screen Behavior Confidence
- Each screen passes the traceability checklist in docs/SCREEN_API_TRACEABILITY.md.
- Critical flows are covered with widget/integration tests:
  - Login/Register/Guest
  - Farmer inventory CRUD
  - Farmer order actions
  - Customer cart and checkout
  - Payment success/failure

## Gate 4: Physical Device Validation
- Full smoke tests on at least one physical Android device.
- No crashes on startup, tab switching, and primary write actions.
- App recovers gracefully from no-network and server errors.

## Gate 5: Figma Parity
- Frame-by-frame pass using docs/FIGMA_UI_QA_CHECKLIST.md.
- No open critical UI mismatches on primary user journeys.

## Gate 6: Release Readiness
- Version name/code updated.
- App signing configured and validated.
- Release notes and rollback checklist prepared.
