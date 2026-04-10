import 'package:hive/hive.dart';
import 'package:offline_data_sync_module_project/features/notes/domain/models/note.dart';

class NoteLocalStore {
  NoteLocalStore(this._notesBox, this._metaBox);

  final Box<Map> _notesBox;
  final Box<Map> _metaBox;

  static const String lastFetchAtKey = 'lastFetchAt';

  List<Note> getAll() {
    return _notesBox.values
        .map(
          (Map<dynamic, dynamic> raw) =>
              Note.fromMap(Map<String, dynamic>.from(raw)),
        )
        .toList()
      ..sort((Note a, Note b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> upsert(Note note) => _notesBox.put(note.id, note.toMap());

  Future<void> upsertMany(List<Note> notes) async {
    final Map<String, Map<String, dynamic>> data =
        <String, Map<String, dynamic>>{
          for (final Note note in notes) note.id: note.toMap(),
        };
    await _notesBox.putAll(data);
  }

  Future<void> setLastFetchAt(DateTime value) {
    return _metaBox.put(lastFetchAtKey, <String, dynamic>{
      'value': value.toIso8601String(),
    });
  }

  DateTime? getLastFetchAt() {
    final Map<dynamic, dynamic>? raw = _metaBox.get(lastFetchAtKey);
    if (raw == null) return null;
    final String? value = raw['value'] as String?;
    if (value == null) return null;
    return DateTime.tryParse(value);
  }
}
