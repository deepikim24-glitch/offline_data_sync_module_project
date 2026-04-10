import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:offline_data_sync_module_project/app/app_root.dart';
import 'package:offline_data_sync_module_project/core/observability/logger.dart';
import 'package:offline_data_sync_module_project/core/observability/sync_metrics.dart';
import 'package:offline_data_sync_module_project/firebase_options.dart';
import 'package:offline_data_sync_module_project/features/notes/data/local/note_local_store.dart';
import 'package:offline_data_sync_module_project/features/notes/data/local/sync_queue_store.dart';
import 'package:offline_data_sync_module_project/features/notes/data/remote/note_remote_api.dart';
import 'package:offline_data_sync_module_project/features/notes/data/repository/note_repository.dart';
import 'package:offline_data_sync_module_project/features/notes/sync/sync_engine.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final Box<Map> notesBox = await Hive.openBox<Map>('notes_box');
  final Box<Map> queueBox = await Hive.openBox<Map>('sync_queue_box');
  final Box<Map> metaBox = await Hive.openBox<Map>('meta_box');

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    AppLogger.warn(
      'Firebase init failed. Add platform Firebase config to enable remote sync: $e',
    );
  }

  final NoteLocalStore noteLocalStore = NoteLocalStore(notesBox, metaBox);
  final SyncQueueStore queueStore = SyncQueueStore(queueBox);
  final NoteRemoteApi remoteApi = NoteRemoteApi(FirebaseFirestore.instance);
  final SyncMetrics metrics = SyncMetrics();
  final NoteRepository repository = NoteRepository(
    noteLocalStore: noteLocalStore,
    syncQueueStore: queueStore,
    remoteApi: remoteApi,
  );
  final SyncEngine syncEngine = SyncEngine(
    queueStore: queueStore,
    remoteApi: remoteApi,
    metrics: metrics,
  );

  runApp(
    AppRoot(
      repository: repository,
      syncEngine: syncEngine,
      metrics: metrics,
      remoteApi: remoteApi,
    ),
  );
}
