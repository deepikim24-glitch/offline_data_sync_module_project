import 'package:equatable/equatable.dart';

enum SyncActionType { addNote, toggleSaved, toggleLiked }

enum SyncActionStatus { pending, inFlight, failed, done }

class SyncAction extends Equatable {
  const SyncAction({
    required this.actionId,
    required this.entityId,
    required this.type,
    required this.payload,
    required this.createdAt,
    required this.retryCount,
    required this.status,
    required this.idempotencyKey,
  });

  final String actionId;
  final String entityId;
  final SyncActionType type;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final int retryCount;
  final SyncActionStatus status;
  final String idempotencyKey;

  SyncAction copyWith({
    String? actionId,
    String? entityId,
    SyncActionType? type,
    Map<String, dynamic>? payload,
    DateTime? createdAt,
    int? retryCount,
    SyncActionStatus? status,
    String? idempotencyKey,
  }) {
    return SyncAction(
      actionId: actionId ?? this.actionId,
      entityId: entityId ?? this.entityId,
      type: type ?? this.type,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
      status: status ?? this.status,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'actionId': actionId,
      'entityId': entityId,
      'type': type.name,
      'payload': payload,
      'createdAt': createdAt.toIso8601String(),
      'retryCount': retryCount,
      'status': status.name,
      'idempotencyKey': idempotencyKey,
    };
  }

  factory SyncAction.fromMap(Map<String, dynamic> map) {
    return SyncAction(
      actionId: map['actionId'] as String,
      entityId: map['entityId'] as String,
      type: SyncActionType.values.byName(map['type'] as String),
      payload: Map<String, dynamic>.from(map['payload'] as Map),
      createdAt: DateTime.parse(map['createdAt'] as String),
      retryCount: map['retryCount'] as int? ?? 0,
      status: SyncActionStatus.values.byName(
        map['status'] as String? ?? 'pending',
      ),
      idempotencyKey: map['idempotencyKey'] as String,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    actionId,
    entityId,
    type,
    payload,
    createdAt,
    retryCount,
    status,
    idempotencyKey,
  ];
}
