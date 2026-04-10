part of 'notes_bloc.dart';

sealed class NotesEvent extends Equatable {
  const NotesEvent();

  @override
  List<Object?> get props => <Object?>[];
}

class NotesStarted extends NotesEvent {
  const NotesStarted();
}

class NotesRefreshed extends NotesEvent {
  const NotesRefreshed();
}

class NoteAdded extends NotesEvent {
  const NoteAdded(this.text);
  final String text;

  @override
  List<Object?> get props => <Object?>[text];
}

class NoteSavedToggled extends NotesEvent {
  const NoteSavedToggled(this.note);
  final Note note;

  @override
  List<Object?> get props => <Object?>[note];
}

class NoteLikedToggled extends NotesEvent {
  const NoteLikedToggled(this.note);
  final Note note;

  @override
  List<Object?> get props => <Object?>[note];
}

class SyncTriggered extends NotesEvent {
  const SyncTriggered();
}

class NetworkToggled extends NotesEvent {
  const NetworkToggled(this.online);
  final bool online;

  @override
  List<Object?> get props => <Object?>[online];
}

class FailureSimulationRequested extends NotesEvent {
  const FailureSimulationRequested();
}
