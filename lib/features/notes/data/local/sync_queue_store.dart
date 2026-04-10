import 'package:hive/hive.dart';
import 'package:offline_data_sync_module_project/features/notes/domain/models/sync_action.dart';

class SyncQueueStore {
  SyncQueueStore(this._queueBox);

  final Box<Map> _queueBox;

  Future<void> enqueue(SyncAction action) =>
      _queueBox.put(action.actionId, action.toMap());

  Future<void> update(SyncAction action) =>
      _queueBox.put(action.actionId, action.toMap());

  Future<void> remove(String actionId) => _queueBox.delete(actionId);

  List<SyncAction> pendingActions() {
    final List<SyncAction> actions =
        _queueBox.values
            .map(
              (Map<dynamic, dynamic> raw) =>
                  SyncAction.fromMap(Map<String, dynamic>.from(raw)),
            )
            .where(
              (SyncAction a) =>
                  a.status == SyncActionStatus.pending ||
                  a.status == SyncActionStatus.failed,
            )
            .toList()
          ..sort(
            (SyncAction a, SyncAction b) => a.createdAt.compareTo(b.createdAt),
          );
    return actions;
  }

  int pendingSize() => pendingActions().length;
}
