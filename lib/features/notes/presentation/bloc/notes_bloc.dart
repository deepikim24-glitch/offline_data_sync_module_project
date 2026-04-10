import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:offline_data_sync_module_project/core/observability/logger.dart';
import 'package:offline_data_sync_module_project/core/observability/sync_metrics.dart';
import 'package:offline_data_sync_module_project/features/notes/data/remote/note_remote_api.dart';
import 'package:offline_data_sync_module_project/features/notes/data/repository/note_repository.dart';
import 'package:offline_data_sync_module_project/features/notes/domain/models/note.dart';
import 'package:offline_data_sync_module_project/features/notes/sync/sync_engine.dart';

part 'notes_event.dart';
part 'notes_state.dart';

class NotesBloc extends Bloc<NotesEvent, NotesState> {
  NotesBloc({
    required NoteRepository repository,
    required SyncEngine syncEngine,
    required SyncMetrics metrics,
    required NoteRemoteApi remoteApi,
  }) : _repository = repository,
       _syncEngine = syncEngine,
       _metrics = metrics,
       _remoteApi = remoteApi,
       super(const NotesState.initial()) {
    on<NotesStarted>(_onStarted);
    on<NotesRefreshed>(_onRefresh);
    on<NoteAdded>(_onAdd);
    on<NoteSavedToggled>(_onSaveToggle);
    on<NoteLikedToggled>(_onLikeToggle);
    on<SyncTriggered>(_onSyncTriggered);
    on<NetworkToggled>(_onNetworkToggled);
    on<FailureSimulationRequested>(_onFailureSimulation);
  }

  final NoteRepository _repository;
  final SyncEngine _syncEngine;
  final SyncMetrics _metrics;
  final NoteRemoteApi _remoteApi;

  Future<void> _onStarted(NotesStarted event, Emitter<NotesState> emit) async {
    emit(
      state.copyWith(
        notes: _repository.getCachedNotes(),
        message: 'Loaded cached notes instantly',
      ),
    );
    if (_repository.shouldRefreshByTtl()) {
      add(const NotesRefreshed());
    }
    add(const SyncTriggered());
  }

  Future<void> _onRefresh(
    NotesRefreshed event,
    Emitter<NotesState> emit,
  ) async {
    try {
      await _repository.refreshNotesInBackground();
      emit(
        state.copyWith(
          notes: _repository.getCachedNotes(),
          message: 'Background refresh complete (LWW)',
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          message: 'Background refresh skipped (offline or setup)',
        ),
      );
    }
  }

  Future<void> _onAdd(NoteAdded event, Emitter<NotesState> emit) async {
    await _repository.addNote(event.text);
    emit(
      state.copyWith(
        notes: _repository.getCachedNotes(),
        message: 'Note added locally and queued',
      ),
    );
    _metrics.setPendingQueueSize(_metrics.pendingQueueSize + 1);
  }

  Future<void> _onSaveToggle(
    NoteSavedToggled event,
    Emitter<NotesState> emit,
  ) async {
    await _repository.toggleSaved(event.note);
    emit(
      state.copyWith(
        notes: _repository.getCachedNotes(),
        message: 'Save toggled locally and queued',
      ),
    );
    _metrics.setPendingQueueSize(_metrics.pendingQueueSize + 1);
  }

  Future<void> _onLikeToggle(
    NoteLikedToggled event,
    Emitter<NotesState> emit,
  ) async {
    await _repository.toggleLiked(event.note);
    emit(
      state.copyWith(
        notes: _repository.getCachedNotes(),
        message: 'Like toggled locally and queued',
      ),
    );
    _metrics.setPendingQueueSize(_metrics.pendingQueueSize + 1);
  }

  Future<void> _onSyncTriggered(
    SyncTriggered event,
    Emitter<NotesState> emit,
  ) async {
    await _syncEngine.processQueue();
    emit(
      state.copyWith(
        notes: _repository.getCachedNotes(),
        pendingQueueSize: _metrics.pendingQueueSize,
        syncSuccessCount: _metrics.syncSuccessCount,
        syncFailCount: _metrics.syncFailCount,
        message: 'Sync run complete',
      ),
    );
  }

  Future<void> _onNetworkToggled(
    NetworkToggled event,
    Emitter<NotesState> emit,
  ) async {
    _remoteApi.isOnline = event.online;
    AppLogger.info('Network toggled online=${event.online}');
    emit(
      state.copyWith(
        online: event.online,
        message: event.online ? 'Back online' : 'Offline mode enabled',
      ),
    );
  }

  Future<void> _onFailureSimulation(
    FailureSimulationRequested event,
    Emitter<NotesState> emit,
  ) async {
    _remoteApi.simulateNextFailureOnce();
    emit(
      state.copyWith(
        message: 'Next sync action will fail once (for retry demo)',
      ),
    );
  }
}
