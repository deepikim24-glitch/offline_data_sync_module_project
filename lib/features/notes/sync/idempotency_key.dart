import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:offline_data_sync_module_project/features/notes/domain/models/sync_action.dart';

String buildIdempotencyKey({
  required SyncActionType type,
  required String entityId,
  required Map<String, dynamic> payload,
}) {
  final String payloadJson = jsonEncode(payload);
  final String source = '${type.name}|$entityId|$payloadJson';
  return sha256.convert(utf8.encode(source)).toString();
}
