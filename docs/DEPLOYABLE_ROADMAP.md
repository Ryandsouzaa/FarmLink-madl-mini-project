# FarmLink Deployable Roadmap

Last updated: 2026-04-15

## Goal
Ship a production-ready FarmLink app with active backend logic, reactive stateful UX, verified Figma parity, phone-tested stability, and release artifacts.

## Phase 0 - Device and Environment Readiness (Now)
Status: In progress

Deliverables:
- Android licenses accepted.
- Physical Android phone connected and recognized by Flutter.
- Debug, profile, and release builds run locally.
- Environment files strategy finalized (dev, staging, prod).

Actions:
1. Run flutter doctor --android-licenses and accept all prompts.
2. Enable Developer Options + USB Debugging on phone.
3. Verify device via flutter devices.
4. Run app on phone with flutter run -d <deviceId>.
5. Validate critical flows on physical device (auth, navigation, farmer tabs, customer tabs).

Definition of done:
- At least one physical device run is green with no crash in critical path.

## Phase 1 - Backend Foundation and Architecture
Status: Planned

Deliverables:
- Service contracts for auth, inventory, orders, cart, wallet, and payments.
- Remote-capable API layer with clean error mapping.
- Centralized app configuration for base URL, environment, and timeouts.

Actions:
1. Introduce service/repository interfaces and decouple controllers from mock classes.
2. Add HTTP client layer and standardized ApiException model.
3. Keep mock implementations for fallback and local testing.
4. Wire dependency injection through Provider tree.

Definition of done:
- App compiles with interface-based services and can switch mock vs real implementation.

## Phase 2 - Core Business Logic Activation
Status: Planned

Deliverables:
- Real auth integration with session persistence.
- Inventory CRUD with backend sync.
- Farmer orders actions (accept/reject/process) backed by API.
- Wallet summary and transaction list from backend.

Actions:
1. Implement AuthRepository with remote endpoints.
2. Persist token/session with secure/local storage.
3. Replace in-screen hardcoded data sources with repositories.
4. Implement optimistic updates with rollback on API failure where needed.

Definition of done:
- Auth + farmer inventory + orders + wallet are fully API-driven.

## Phase 3 - Customer Flows and Payments
Status: Planned

Deliverables:
- Customer home listing feed from backend.
- Cart operations (add/update/remove) with backend sync.
- Order placement and payment flow integration.
- Delivery status updates.

Actions:
1. Create customer product feed and cart repositories.
2. Connect checkout and payment APIs.
3. Add order history and live delivery status mapping.

Definition of done:
- Customer end-to-end buy flow works on phone against backend.

## Phase 4 - Reactive UX and Reliability
Status: Planned

Deliverables:
- Loading, empty, error, retry states across all data surfaces.
- Connectivity-aware behavior and graceful offline messaging.
- Form and action validation with user-friendly feedback.

Actions:
1. Standardize async state models in controllers.
2. Add retry controls and idempotent action protections.
3. Add confirmation dialogs for destructive actions.

Definition of done:
- No silent failure paths; all async states are visible and recoverable.

## Phase 5 - Figma UI Parity Verification
Status: Planned

Deliverables:
- Screen-by-screen parity checklist with pass/fail and notes.
- Pixel and spacing alignment fixes.
- Typography, colors, and component behavior parity.

Actions:
1. Collect all Figma frame screenshots in a versioned folder.
2. Perform frame audits against each implemented screen.
3. Log deviations and patch in prioritized batches.

Definition of done:
- All priority frames marked pass or documented with approved intentional differences.

## Phase 6 - Test Expansion and Quality Gates
Status: Planned

Deliverables:
- Unit tests for controllers and repositories.
- Widget tests for core user journeys.
- Integration smoke tests for auth and checkout paths.

Actions:
1. Add repository contract tests with mock HTTP responses.
2. Add widget tests for critical screens and state transitions.
3. Add CI checks for flutter analyze and flutter test.

Definition of done:
- Quality gates block regressions before release.

## Phase 7 - Release and Deployment Readiness
Status: Planned

Deliverables:
- Versioning, app icons/splash, and metadata finalized.
- Signed Android release build and artifact validation.
- Release checklist and rollback plan.

Actions:
1. Configure Android signing and secure key handling.
2. Run release builds and sanity tests on device.
3. Prepare release notes and deployment checklist.

Definition of done:
- Release artifact is installable, stable, and approved for deployment.

## Immediate Sprint (Start Today)
1. Complete Phase 0 environment/device setup.
2. Begin Phase 1 by converting auth and key modules to interface-based services.
3. Replace first hardcoded module (farmer inventory) with repository-backed data source.
4. Start Figma parity log using the checklist template.
