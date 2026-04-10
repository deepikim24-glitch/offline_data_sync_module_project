import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:offline_data_sync_module_project/app/app_theme.dart';
import 'package:offline_data_sync_module_project/core/observability/sync_metrics.dart';
import 'package:offline_data_sync_module_project/features/notes/data/remote/note_remote_api.dart';
import 'package:offline_data_sync_module_project/features/notes/data/repository/note_repository.dart';
import 'package:offline_data_sync_module_project/features/notes/presentation/bloc/notes_bloc.dart';
import 'package:offline_data_sync_module_project/features/notes/presentation/view/notes_page.dart';
import 'package:offline_data_sync_module_project/features/notes/sync/sync_engine.dart';

class AppRoot extends StatelessWidget {
  const AppRoot({
    super.key,
    required this.repository,
    required this.syncEngine,
    required this.metrics,
    required this.remoteApi,
  });

  final NoteRepository repository;
  final SyncEngine syncEngine;
  final SyncMetrics metrics;
  final NoteRemoteApi remoteApi;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline Notes Sync Demo',
      theme: AppTheme.light(),
      home: BlocProvider<NotesBloc>(
        create: (_) => NotesBloc(
          repository: repository,
          syncEngine: syncEngine,
          metrics: metrics,
          remoteApi: remoteApi,
        )..add(const NotesStarted()),
        child: const NotesPage(),
      ),
    );
  }
}
