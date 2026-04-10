part of 'notes_bloc.dart';

class NotesState extends Equatable {
  const NotesState({
    required this.notes,
    required this.online,
    required this.syncSuccessCount,
    required this.syncFailCount,
    required this.pendingQueueSize,
    required this.message,
  });

  const NotesState.initial()
    : notes = const <Note>[],
      online = true,
      syncSuccessCount = 0,
      syncFailCount = 0,
      pendingQueueSize = 0,
      message = 'Ready';

  final List<Note> notes;
  final bool online;
  final int syncSuccessCount;
  final int syncFailCount;
  final int pendingQueueSize;
  final String message;

  NotesState copyWith({
    List<Note>? notes,
    bool? online,
    int? syncSuccessCount,
    int? syncFailCount,
    int? pendingQueueSize,
    String? message,
  }) {
    return NotesState(
      notes: notes ?? this.notes,
      online: online ?? this.online,
      syncSuccessCount: syncSuccessCount ?? this.syncSuccessCount,
      syncFailCount: syncFailCount ?? this.syncFailCount,
      pendingQueueSize: pendingQueueSize ?? this.pendingQueueSize,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    notes,
    online,
    syncSuccessCount,
    syncFailCount,
    pendingQueueSize,
    message,
  ];
}
