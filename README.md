# Offline-first Sync Queue (Flutter)

This project implements a mini offline-first notes feature with:

- Local-first reads from cache with background refresh
- Offline writes (`add`, `like`, `save`) queued and persisted
- One-retry sync with backoff
- Idempotent remote apply using Firestore transaction guards
- Last-write-wins conflict handling
- Observability via logs and counters

## Stack

- Flutter
- Bloc (state management)
- Hive (local persistence for notes + sync queue)
- Firebase Firestore (backend)

## Project Structure

- `lib/features/notes/domain/models/` - note and sync action models
- `lib/features/notes/data/local/` - Hive stores (notes + queue)
- `lib/features/notes/data/remote/` - Firestore API
- `lib/features/notes/data/repository/` - local-first + enqueue logic
- `lib/features/notes/sync/` - idempotency key + sync engine
- `lib/features/notes/presentation/bloc/` - app events/state orchestration
- `lib/features/notes/presentation/view/` - demo UI
- `lib/core/observability/` - logs + sync counters

## Run Instructions

### 1) Prerequisites

- Flutter SDK installed
- Android device/emulator connected
- Firebase project created
- Firestore database created in test mode

### 2) Firebase setup

1. Download Firebase Android config file.
2. Place file at `android/app/google-services.json`.
3. Run:
  - `firebase login`
  - `flutterfire configure`
4. Ensure `lib/firebase_options.dart` is generated.
5.Confirm Firestore is enabled in Firebase Console:
  - Open **Build > Firestore Database**
  - Create database (for demo you can use test mode)
  - Select a region and finish setup
6. Re-run app after config:
  - `flutter clean`
  - `flutter pub get`
  - `flutter run`

### Firebase config checklist (quick verify)

- `android/app/google-services.json` exists and matches this app package name.
- `lib/firebase_options.dart` exists and is up to date after `flutterfire configure`.
- Firestore Database is created in the same Firebase project.
- Device/emulator has internet for first Firebase initialization.
- No typo in package/application id between Firebase console and app config.

### Prompt to solve Firebase DB config issues

Use this prompt with an AI assistant when Firebase setup fails:

```text
I am setting up Firebase + Firestore in a Flutter app on Windows.
Project root: <your project path>

Please diagnose Firebase configuration issues step by step.
Check and guide me through:
1) android/app/google-services.json placement and package name match
2) flutterfire configure output and firebase_options.dart generation
3) Android Gradle plugin setup for Google services
4) Firestore Database creation/status/region in Firebase Console
5) Common runtime errors during Firebase.initializeApp and Firestore usage
6) Exact commands I should run next to verify setup

If possible, provide a short fix plan for each detected issue.
```

### Common Firebase setup issues and fixes

- `Firebase init failed` at app start:
  - Usually missing/incorrect `google-services.json` or missing generated `firebase_options.dart`.
- Firestore read/write fails immediately:
  - Firestore database may not be created yet in Firebase Console.
- Works on one machine but not another:
  - Re-run `flutterfire configure` and verify local Firebase CLI login/project selection.
- Build succeeds but sync does not work:
  - Verify app is online and Firestore rules allow reads/writes for demo testing.

### 3) Install and run

From project root:

- `flutter clean`
- `flutter pub get`
- `flutter run`

## Feature Behavior

### Local-first reads

- App loads notes from Hive instantly on startup.
- Background refresh pulls remote notes and merges by LWW (`updatedAt`).
- TTL checks freshness (`cacheTtl = 60 seconds`) before refresh.

### Offline writes

- User action updates local note immediately (optimistic UX).
- Action persisted in queue (`sync_queue_box`) so restart does not lose it.
- Supported actions:
  - add note
  - toggle saved
  - toggle liked

### Sync and retry

- Sync engine processes pending queue in order.
- Transient failure triggers one retry after ~2 seconds.
- Failures are observable via logs and counters.

### Idempotency

- Deterministic idempotency key generated from action type + entity + payload.
- Firestore transaction checks `processed_actions/{idempotencyKey}`:
  - key exists => no-op (duplicate prevented)
  - key missing => apply mutation, then write processed marker

### Conflict strategy

- Last-write-wins using `updatedAt`.
- Rationale: deterministic, simple, and suitable for assignment scope.

## Verification Scenarios

### Scenario 1: Offline add note

1. Tap `Go Offline`.
2. Add note.
3. Confirm immediate UI update and queue increase.
4. Tap `Go Online` -> `Sync Now`.
5. Confirm sync success and queue decrease.

### Scenario 2: Offline like/save + restart

1. Tap `Go Offline`.
2. Toggle like/save.
3. Restart app.
4. Confirm queued action still pending.
5. Tap `Go Online` -> `Sync Now`.
6. Confirm queue drains.

### Scenario 3: Retry + idempotency

1. Tap `Fail Next Sync Once`.
2. Trigger action and tap `Sync Now`.
3. Confirm first attempt fails, retry runs, then succeeds.
4. Confirm no duplicate effect due to processed idempotency key.

## Observability

- Logs include:
  - sync start
  - retry attempt
  - sync success/failure
  - queue-size-related progress
- UI counters:
  - success count
  - fail count
  - pending queue size

## Tests and Static Checks

- `flutter analyze` - no issues
- `flutter test` - includes idempotency key determinism test

## Tradeoffs

- LWW may overwrite concurrent field-level edits.
- Single retry is intentionally simple for this assignment.
- Queue processing is manual/trigger-based from UI events (not background service).

## Limitations

- Uses test-mode Firestore rules for demo convenience.
- No advanced retry policy (exponential backoff, jitter, dead-letter handling).
- No authenticated user isolation in this demo build.

## Next Steps

- Add exponential backoff + jitter.
- Add dead-letter queue with surfaced recovery actions.
- Add integration tests for offline/online transitions.
- Add per-user data partitioning and secure Firestore rules.

## Additional Submission Files

- AI prompt log: `AI_PROMPT_LOG.md`
- Verification evidence log: `VERIFICATION_EVIDENCE.md`