import 'package:uuid/uuid.dart';
import 'package:offline_data_sync_module_project/features/notes/data/local/note_local_store.dart';
import 'package:offline_data_sync_module_project/features/notes/data/local/sync_queue_store.dart';
import 'package:offline_data_sync_module_project/features/notes/data/remote/note_remote_api.dart';
import 'package:offline_data_sync_module_project/features/notes/domain/models/note.dart';
import 'package:offline_data_sync_module_project/features/notes/domain/models/sync_action.dart';
import 'package:offline_data_sync_module_project/features/notes/sync/idempotency_key.dart';

class NoteRepository {
  NoteRepository({
    required NoteLocalStore noteLocalStore,
    required SyncQueueStore syncQueueStore,
    required NoteRemoteApi remoteApi,
    Uuid? uuid,
  }) : _noteLocalStore = noteLocalStore,
       _syncQueueStore = syncQueueStore,
       _remoteApi = remoteApi,
       _uuid = uuid ?? const Uuid();

  final NoteLocalStore _noteLocalStore;
  final SyncQueueStore _syncQueueStore;
  final NoteRemoteApi _remoteApi;
  final Uuid _uuid;

  static const Duration cacheTtl = Duration(seconds: 60);

  List<Note> getCachedNotes() => _noteLocalStore.getAll();

  bool shouldRefreshByTtl() {
    final DateTime? last = _noteLocalStore.getLastFetchAt();
    if (last == null) return true;
    return DateTime.now().difference(last) > cacheTtl;
  }

  Future<void> refreshNotesInBackground() async {
    final List<Note> remoteNotes = await _remoteApi.fetchNotes();
    final Map<String, Note> merged = <String, Note>{
      for (final Note n in _noteLocalStore.getAll()) n.id: n,
    };
    for (final Note remote in remoteNotes) {
      final Note? local = merged[remote.id];
      if (local == null || remote.updatedAt.isAfter(local.updatedAt)) {
        merged[remote.id] = remote;
      }
    }
    await _noteLocalStore.upsertMany(merged.values.toList());
    await _noteLocalStore.setLastFetchAt(DateTime.now());
  }

  Future<SyncAction> addNote(String text) async {
    final DateTime now = DateTime.now();
    final String noteId = _uuid.v4();
    final Note note = Note(
      id: noteId,
      text: text,
      isSaved: false,
      isLiked: false,
      createdAt: now,
      updatedAt: now,
    );
    await _noteLocalStore.upsert(note);
    return _enqueue(
      entityId: note.id,
      type: SyncActionType.addNote,
      payload: note.toMap(),
    );
  }

  Future<SyncAction> toggleSaved(Note note) async {
    final Note updated = note.copyWith(
      isSaved: !note.isSaved,
      updatedAt: DateTime.now(),
    );
    await _noteLocalStore.upsert(updated);
    return _enqueue(
      entityId: updated.id,
      type: SyncActionType.toggleSaved,
      payload: updated.toMap(),
    );
  }

  Future<SyncAction> toggleLiked(Note note) async {
    final Note updated = note.copyWith(
      isLiked: !note.isLiked,
      updatedAt: DateTime.now(),
    );
    await _noteLocalStore.upsert(updated);
    return _enqueue(
      entityId: updated.id,
      type: SyncActionType.toggleLiked,
      payload: updated.toMap(),
    );
  }

  Future<SyncAction> _enqueue({
    required String entityId,
    required SyncActionType type,
    required Map<String, dynamic> payload,
  }) async {
    final DateTime now = DateTime.now();
    final String idempotencyKey = buildIdempotencyKey(
      type: type,
      entityId: entityId,
      payload: payload,
    );
    final SyncAction action = SyncAction(
      actionId: _uuid.v4(),
      entityId: entityId,
      type: type,
      payload: payload,
      createdAt: now,
      retryCount: 0,
      status: SyncActionStatus.pending,
      idempotencyKey: idempotencyKey,
    );
    await _dispatchOrQueue(action);
    return action;
  }

  Future<void> _dispatchOrQueue(SyncAction action) async {
    if (_remoteApi.isOnline) {
      try {
        await _remoteApi.applyAction(action);
        return;
      } catch (_) {
        // Fall back to durable queue on any remote failure.
      }
    }
    await _syncQueueStore.enqueue(action);
  }
}
