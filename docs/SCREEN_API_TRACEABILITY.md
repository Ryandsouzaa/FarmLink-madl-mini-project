# Screen API Traceability

Last updated: 2026-04-16

Purpose: Track backend/API/database wiring status for every user-facing screen and define measurable done criteria.

## Done Criteria Per Screen
A screen is marked Connected only when all are true:
- Data is loaded from service/repository, not hardcoded in widget state.
- Loading, empty, and error states are visible and testable.
- All write actions (create/update/delete/submit) call backend successfully.
- Data persists and is visible after app restart or refresh.
- At least one widget/integration test covers the critical path.

## Status Legend
- Not Started: UI only or hardcoded data
- In Progress: Service/controller exists but incomplete flow
- Connected: End-to-end working with backend and tests

## Farmer Side
| Screen | Primary APIs | Data Source | Status | Notes |
|---|---|---|---|---|
| Farmer Home | dashboard summary | backend analytics endpoint | Not Started | currently UI composition |
| Farmer Dashboard Tab | dashboard cards/charts | dashboard repository | Not Started | requires metrics model |
| Farmer Orders Tab | list, accept, reject, detail | orders repository | In Progress | controller + mock service active |
| Farmer Messages View | conversation list/send | messaging API | In Progress | conversation list moved to controller/service |
| Farmer Order Detail | order detail, invoice | orders repository | In Progress | detail opens from controller-backed orders |
| Farmer Inventory Tab | list/create/update/delete/toggle | inventory repository | In Progress | controller + mock service active |
| Add/Edit Product | create/update listing | inventory repository | In Progress | integrated with inventory controller mock path |
| Farmer Wallet Tab | summary/transactions/withdraw | wallet repository | In Progress | controller + mock service active |
| Farmer Profile Tab | profile read/update | profile repository | In Progress | controller + mock service active |
| Farmer Support Screen | tickets/help chat | support repository | In Progress | controller + mock service active |

## Customer Side
| Screen | Primary APIs | Data Source | Status | Notes |
|---|---|---|---|---|
| Customer Home Tab | product feed/search/filter | catalog repository | In Progress | controller + mock service active |
| Orders Screen | order history/details | customer orders repository | In Progress | controller + mock service active |
| Delivery Screen | shipment status timeline | delivery tracking repository | In Progress | controller + mock service active |
| Profile Screen | profile read/update | profile repository | In Progress | controller + mock service active |
| Cart Screen | add/update/remove cart items | cart repository | In Progress | controller + mock service active |
| Payment Screen | payment intent/confirm | payments repository | In Progress | controller + mock service active |

## Shared Auth
| Screen | Primary APIs | Data Source | Status | Notes |
|---|---|---|---|---|
| Splash | session bootstrap | auth/session store | In Progress | restoreSession wired for persisted sessions before route decision |
| Login Home | guest/entry actions | auth controller | In Progress | ready for remote auth path |
| Login | login + OTP + social endpoints | auth repository (remote/firebase) | In Progress | Password/OTP mode UI wired, Google/Apple actions wired, remote contract e2e tests added, live smoke test scaffold added |
| Register | register endpoint + profile persistence | auth repository + Firestore users | In Progress | Firebase register writes profile to Firestore and role metadata; remote contract e2e test coverage retained |
| Reset Password | reset endpoint | auth repository | In Progress | remote + firebase reset paths wired, with error mapping coverage |

## Mandatory Verification Checklist (Per Screen)
- Route opens correctly from all entry points.
- API success path renders expected data.
- API failure path shows recoverable UI and retry.
- Empty response path is user-friendly.
- Action buttons are disabled/guarded during in-flight requests.
- Returned state is consistent after navigation back/forward.

## Suggested Execution Order
1. Auth remote integration and session persistence.
2. Run live-backend auth smoke against API_BASE_URL to confirm production payload parity with contract tests.
3. Profile and support/ticketing data layers.
4. Full regression + Figma parity pass.
