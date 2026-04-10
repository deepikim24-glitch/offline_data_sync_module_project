import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:offline_data_sync_module_project/features/notes/domain/models/note.dart';
import 'package:offline_data_sync_module_project/features/notes/domain/models/sync_action.dart';

class TransientSyncException implements Exception {
  const TransientSyncException(this.message);
  final String message;
}

class OfflineSyncException implements Exception {
  const OfflineSyncException(this.message);
  final String message;
}

class NoteRemoteApi {
  NoteRemoteApi(this._firestore);

  final FirebaseFirestore _firestore;

  bool isOnline = true;
  bool _failNextAction = false;

  void simulateNextFailureOnce() {
    _failNextAction = true;
  }

  Future<List<Note>> fetchNotes() async {
    if (!isOnline) {
      throw const OfflineSyncException('Remote fetch skipped: offline');
    }
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection('notes')
        .orderBy('updatedAt', descending: true)
        .get();
    return snapshot.docs.map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
      final Map<String, dynamic> data = doc.data();
      return Note.fromMap(<String, dynamic>{...data, 'id': doc.id});
    }).toList();
  }

  Future<void> applyAction(SyncAction action) async {
    if (!isOnline) {
      throw const OfflineSyncException('Sync skipped: currently offline');
    }
    if (_failNextAction) {
      _failNextAction = false;
      throw const TransientSyncException('Simulated transient failure');
    }

    final DocumentReference<Map<String, dynamic>> processedRef = _firestore
        .collection('processed_actions')
        .doc(action.idempotencyKey);
    final DocumentReference<Map<String, dynamic>> noteRef = _firestore
        .collection('notes')
        .doc(action.entityId);

    await _firestore.runTransaction((Transaction tx) async {
      final DocumentSnapshot<Map<String, dynamic>> processedDoc = await tx.get(
        processedRef,
      );
      if (processedDoc.exists) {
        return;
      }

      switch (action.type) {
        case SyncActionType.addNote:
          tx.set(noteRef, action.payload, SetOptions(merge: true));
          break;
        case SyncActionType.toggleSaved:
        case SyncActionType.toggleLiked:
          tx.set(noteRef, action.payload, SetOptions(merge: true));
          break;
      }

      tx.set(processedRef, <String, dynamic>{
        'idempotencyKey': action.idempotencyKey,
        'actionId': action.actionId,
        'createdAt': action.createdAt.toIso8601String(),
        'type': action.type.name,
      });
    });
  }
}
