# Verification Evidence

Submission evidence collected from local runs and Firebase console screenshots.

## Environment

- Device: `V2111 (Android 12)`
- Build: debug
- Backend: Firebase Firestore project `offline-notes-sync-demo`

## Scenario A - Offline add note

Steps:

1. Set app offline (`Go Offline`).
2. Add note locally.
3. Re-enable network (`Go Online`) and tap `Sync Now`.

Expected:

- Note visible immediately before network restore.
- Pending queue increases offline, then decreases on sync.

Evidence:

- Screenshot: `assets/evidence/firestore-data-view.png` (note document visible after sync)
- Logs:
  - Capture command used: `flutter run | findstr /I "Sync start Sync success queue INFO WARN ERROR"`
  - `I/flutter (13179): [INFO] Network toggled online=false`
  - `I/flutter (13179): [INFO] Sync start action=6ab5c17b-abe5-4195-87e2-4fbd0cbcd7f4 type=addNote queue=1`
  - `I/flutter (13179): [WARN] Sync skipped offline action=6ab5c17b-abe5-4195-87e2-4fbd0cbcd7f4 queue=1`
  - `I/flutter (13179): [INFO] Network toggled online=true`
  - `I/flutter (13179): [INFO] Sync success action=6ab5c17b-abe5-4195-87e2-4fbd0cbcd7f4 queue=0`

## Scenario B - Offline like/save + restart persistence

Steps:

1. Go offline.
2. Toggle like or save.
3. Restart app.
4. Go online and sync.

Expected:

- Toggle applies instantly offline.
- Queue persists after restart.
- Queue drains on successful sync.

Evidence:

- Screenshot before/after restart proof: `assets/evidence/firestore-data-view.png` (queued action effect visible after resume + sync)
- Logs:
  - `I/flutter (19070): [INFO] Sync start action=4256240c-f78e-45c9-9707-4899c64320c9 type=toggleLiked queue=4`
  - `I/flutter (19070): [INFO] Sync success action=4256240c-f78e-45c9-9707-4899c64320c9 queue=3`
  - `I/flutter (19070): [INFO] Sync start action=03bcd749-0e00-42ea-ac74-24f186185da1 type=toggleLiked queue=1`
  - `I/flutter (19070): [INFO] Sync success action=03bcd749-0e00-42ea-ac74-24f186185da1 queue=0`

## Scenario C - Retry once + idempotency

Steps:

1. Tap `Fail Next Sync Once`.
2. Trigger queued action.
3. Tap `Sync Now`.

Expected:

- First attempt fails.
- One retry after backoff.
- No duplicate effects due to idempotency key guard.

Evidence:

- Logs:
  - Latest run excerpt (queue change + sync outcome):
    - `I/flutter ( 7639): [INFO] Sync start action=d695107d-6b95-4cc3-b20d-6a3de4cce834 type=addNote queue=1`
    - `I/flutter ( 7639): [INFO] Sync success action=d695107d-6b95-4cc3-b20d-6a3de4cce834 queue=0`
  - Retry run with `Fail Next Sync Once`:
    - `I/flutter (13414): [INFO] Sync start action=f4e46396-bdc8-4c46-87cf-57e3aa68092f type=addNote queue=1`
    - `I/flutter (13414): [WARN] Transient fail action=f4e46396-bdc8-4c46-87cf-57e3aa68092f; retry in 2s`
    - `I/flutter (13414): [INFO] Retry success action=f4e46396-bdc8-4c46-87cf-57e3aa68092f queue=0`
- Firestore evidence:
  - `processed_actions/{idempotencyKey}` exists
  - single note mutation effect only
- Screenshot: `assets/evidence/firestore-data-view.png` (contains `processed_actions` collection)

## Observability Counters

Capture app UI showing:

- `Success count`
- `Fail count`
- `Pending queue size`

Screenshot:

- Add app UI capture showing counters (success/fail/pending) from the status card on `NotesPage` and save at:
  - `assets/evidence/counters-ui.png`

## Firestore Data Proof

Collections to show:

- `notes`
- `processed_actions`

Screenshots:

- Firestore Data View (`notes` + `processed_actions` visible):
  - ![Firestore Data View](assets/evidence/firestore-data-view.png)
- Firestore Setup Screen (database creation flow evidence):
  - ![Firestore Create Database Screen](assets/evidence/firestore-create-db.png)

## Static Validation

Commands run:

- `flutter analyze` -> passed
- `flutter test` -> passed

Paste output snippets:

- `flutter analyze`

```text
Resolving dependencies...
Got dependencies!
Analyzing offline_data_sync_module_project...
No issues found! (ran in 2.9s)
```

- `flutter test`

```text
Resolving dependencies...
Got dependencies!
00:00 +0: loading .../idempotency_key_test.dart
00:00 +1: ... idempotency key is deterministic for same input
00:00 +2: All tests passed!
```

## Edge Cases Covered

- Offline write durability across app restart
- Retry once with backoff
- Idempotent replay protection
- LWW conflict behavior