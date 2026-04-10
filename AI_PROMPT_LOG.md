# AI Prompt Log

## 1) Prompt

- "Build a mini feature that supports offline reads and offline writes with reliable sync (queue + retries), Firebase backend, Bloc/Hive, idempotency, conflict strategy, logs/counters."

Key response summary:

- Proposed architecture with local store, sync queue, repository, sync engine, Bloc, and observability.

Decision (Accepted/Rejected/Modified):

- Accepted with modifications.

Why:

- Matched assignment requirements and gave a clear implementation sequence.

## 2) Prompt (Iteration)

- "Implement the plan fully and do not stop until all to-dos are complete."

Key response summary:

- Implemented models, stores, Firestore API, queue sync with retry, idempotency key generation, LWW merge, Bloc wiring, and UI controls for testing.

Decision:

- Accepted.

Why:

- Covered all mandatory technical requirements and bonus items (TTL and unit test).

## 3) Prompt (Iteration)

- "Explain setup and test steps, including Firebase project/Firestore setup and log verification."

Key response summary:

- Provided step-by-step Firebase onboarding, Firestore creation, and manual validation flows.

Decision:

- Accepted.

Why:

- Unblocked environment setup and enabled verification on physical device.

## 4) Prompt (Iteration)

- "Monitor real-device logs and diagnose sync failures."

Key response summary:

- Identified Firestore backend errors (`PERMISSION_DENIED` and `NOT_FOUND database default does not exist`) from logs and guided remediation.

Decision:

- Accepted.

Why:

- Converted generic failures into concrete backend action items.

## 5) Prompt (Iteration)

- "Prepare submission-quality documentation (README, prompt log, verification evidence)."

Key response summary:

- Structured deliverable docs with run instructions, approach, tradeoffs, limitations, next steps, and evidence checklist.

Decision:

- Accepted.

Why:

- Aligns output with evaluation rubric and interview expectations.

## 6) Prompt (Issue Resolution - Firebase DB Config)

- "Logs show sync failures (`PERMISSION_DENIED` / `NOT_FOUND database (default) does not exist`). Help me fix Firebase DB configuration for this project."

Key response summary:

- Diagnosed root cause from runtime logs and identified Firestore backend misconfiguration.
- Guided fixes in order:
  - enable Firestore API
  - create Firestore `(default)` database
  - use test mode rules temporarily
  - rerun app and verify sync logs + Firestore collections

Decision:

- Accepted.

Why:

- This directly resolved backend setup blockers and converted repeated sync errors into actionable configuration steps.

## 7) Prompt (Iteration - Runtime Error Triage from Logs)

- "flutterfire configure succeeded, but runtime logs show: `NOT_FOUND database (default) does not exist`, repeated `[ERROR] Unexpected sync failure action=...`, `GoogleApiManager SecurityException`, and `Lost connection to device`. How to solve?"

Key response summary:

- Separated noise vs blocker from logs:
  - Primary blocker: Firestore backend missing (`NOT_FOUND database (default) does not exist`).
  - Secondary noise: GoogleApiManager/Phenotype warnings and occasional device-debug disconnection.
- Prescribed fix order:
  1. Create Firestore `(default)` database in Firebase Console.
  2. Ensure Firestore API is enabled for project.
  3. Use temporary test-mode Firestore rules for demo.
  4. Restart run (`flutter clean`, `flutter pub get`, `flutter run`).
  5. Re-verify with success logs and Firestore collections (`notes`, `processed_actions`).

Decision:

- Accepted.

Why:

- The response gave a precise root-cause from real logs and prevented wasting time on non-blocking warnings.
- It converted repeated sync failures into a concrete, reproducible recovery checklist.

## Rejected / Modified Suggestions

- Rejected adding Firebase Analytics dependency.
  - Reason: not required for assignment scope and adds setup complexity without meaningful scoring gain.
- Modified platform scope for setup.
  - Reason: focused Android-first path to reduce risk and finish core requirements quickly.

