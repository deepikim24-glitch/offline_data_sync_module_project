import 'dart:async';

import 'package:offline_data_sync_module_project/core/observability/logger.dart';
import 'package:offline_data_sync_module_project/core/observability/sync_metrics.dart';
import 'package:offline_data_sync_module_project/features/notes/data/local/sync_queue_store.dart';
import 'package:offline_data_sync_module_project/features/notes/data/remote/note_remote_api.dart';
import 'package:offline_data_sync_module_project/features/notes/domain/models/sync_action.dart';

class SyncEngine {
  SyncEngine({
    required SyncQueueStore queueStore,
    required NoteRemoteApi remoteApi,
    required SyncMetrics metrics,
  }) : _queueStore = queueStore,
       _remoteApi = remoteApi,
       _metrics = metrics;

  final SyncQueueStore _queueStore;
  final NoteRemoteApi _remoteApi;
  final SyncMetrics _metrics;

  bool _running = false;

  Future<void> processQueue() async {
    if (_running) return;
    _running = true;
    try {
      final List<SyncAction> actions = _queueStore.pendingActions();
      _metrics.setPendingQueueSize(actions.length);
      for (final SyncAction action in actions) {
        await _processAction(action);
      }
    } finally {
      _metrics.setPendingQueueSize(_queueStore.pendingSize());
      _running = false;
    }
  }

  Future<void> _processAction(SyncAction action) async {
    AppLogger.info(
      'Sync start action=${action.actionId} type=${action.type.name} queue=${_queueStore.pendingSize()}',
    );
    try {
      await _remoteApi.applyAction(
        action.copyWith(status: SyncActionStatus.inFlight),
      );
      await _queueStore.remove(action.actionId);
      _metrics.onSuccess();
      AppLogger.info(
        'Sync success action=${action.actionId} queue=${_queueStore.pendingSize()}',
      );
    } on TransientSyncException {
      if (action.retryCount < 1) {
        AppLogger.warn('Transient fail action=${action.actionId}; retry in 2s');
        await Future<void>.delayed(const Duration(seconds: 2));
        try {
          final SyncAction retried = action.copyWith(
            retryCount: 1,
            status: SyncActionStatus.inFlight,
          );
          await _remoteApi.applyAction(retried);
          await _queueStore.remove(action.actionId);
          _metrics.onSuccess();
          AppLogger.info(
            'Retry success action=${action.actionId} queue=${_queueStore.pendingSize()}',
          );
        } catch (_) {
          await _queueStore.update(
            action.copyWith(retryCount: 1, status: SyncActionStatus.failed),
          );
          _metrics.onFail();
          AppLogger.error(
            'Retry fail action=${action.actionId} queue=${_queueStore.pendingSize()}',
          );
        }
      } else {
        await _queueStore.update(
          action.copyWith(status: SyncActionStatus.failed),
        );
        _metrics.onFail();
        AppLogger.error('Sync failed permanently action=${action.actionId}');
      }
    } on OfflineSyncException {
      await _queueStore.update(
        action.copyWith(status: SyncActionStatus.failed),
      );
      _metrics.onFail();
      AppLogger.warn(
        'Sync skipped offline action=${action.actionId} queue=${_queueStore.pendingSize()}',
      );
    } catch (_) {
      await _queueStore.update(
        action.copyWith(status: SyncActionStatus.failed),
      );
      _metrics.onFail();
      AppLogger.error('Unexpected sync failure action=${action.actionId}');
    }
  }
}
