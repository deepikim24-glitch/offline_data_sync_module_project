import 'package:flutter_test/flutter_test.dart';
import 'package:offline_data_sync_module_project/features/notes/domain/models/sync_action.dart';
import 'package:offline_data_sync_module_project/features/notes/sync/idempotency_key.dart';

void main() {
  test('idempotency key is deterministic for same input', () {
    final Map<String, dynamic> payload = <String, dynamic>{
      'id': 'note-1',
      'text': 'hello',
      'isSaved': false,
      'isLiked': true,
    };

    final String first = buildIdempotencyKey(
      type: SyncActionType.toggleLiked,
      entityId: 'note-1',
      payload: payload,
    );
    final String second = buildIdempotencyKey(
      type: SyncActionType.toggleLiked,
      entityId: 'note-1',
      payload: payload,
    );

    expect(first, second);
  });
}
