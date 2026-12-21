import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/catalog/presentation/download_catalog_backup_util.dart';
import 'package:frontend/modules/catalog/presentation/item_detail/item_detail_view.dart';
import 'package:frontend/modules/kakebo/presentation/download_kakebo_backup_util.dart';
import 'package:frontend/modules/notes/presentation/download_notes_backup_util.dart';
import 'package:frontend/modules/tasks/presentation/download_tasks_backup_util.dart';
import 'package:frontend/shared/layout/add_menu_fab_view.dart';
import 'package:frontend/shared/layout/app_header_view.dart';
import 'package:frontend/shared/layout/download_all_data_util.dart';
import 'package:frontend/shared/session/session_state_service.dart';
import 'package:go_router/go_router.dart';
import 'package:pixelarticons/pixel.dart';

const _addItemFabHiddenRoutes = {
  '/items/:id',
  '/items/:id/edit',
  '/items/new',
  '/items/import',
};

bool _isNotesRoute(String? path) =>
    path == '/notes' || (path?.startsWith('/notes/') ?? false);

bool _isTasksRoute(String? path) =>
    path == '/tasks' || (path?.startsWith('/tasks/') ?? false);

bool _isKakeboRoute(String? path) =>
    path == '/kakebo' || (path?.startsWith('/kakebo/') ?? false);

class AppShellView extends StatelessWidget {
  const AppShellView({required this.state, required this.child, super.key});

  final GoRouterState state;
  final Widget child;

  bool get _isItemDetailPage => state.fullPath == '/items/:id';

  Widget? _floatingButtons(BuildContext context) {
    final path = state.fullPath;
    if (_addItemFabHiddenRoutes.contains(path) ||
        _isNotesRoute(path) ||
        _isTasksRoute(path) ||
        _isKakeboRoute(path)) {
      return null;
    }
    return AddMenuFabView(
      key: ValueKey('add-menu-$path'),
      actions: [
        AddMenuAction(
          id: 'note',
          label: 'New note',
          icon: Pixel.noteplus,
          onTap: () => context.push('/notes/new'),
        ),
        AddMenuAction(
          id: 'task',
          label: 'New task',
          icon: Pixel.checklist,
          onTap: () => context.push('/tasks/new'),
        ),
        AddMenuAction(
          id: 'movement',
          label: 'New movement',
          icon: Pixel.euro,
          onTap: () => context.push('/kakebo/movements/new'),
        ),
        AddMenuAction(
          id: 'item',
          label: 'Add item',
          icon: Pixel.fileplus,
          onTap: () => context.go('/items/new'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= itemDetailWideBreakpoint;
    final hideHeader = _isItemDetailPage && !isWide;

    return Scaffold(
      appBar: hideHeader
          ? null
          : AppHeaderView(
              onNavigateHome: () => context.go('/'),
              onNavigateItems: () => context.go('/items'),
              onNavigateCompleted: () => context.go('/completed'),
              onNavigateCategories: () => context.go('/categories'),
              onNavigateFormats: () => context.go('/formats'),
              onNavigateTags: () => context.go('/tags'),
              onNavigateTopics: () => context.go('/topics'),
              onNavigateAuthors: () => context.go('/authors'),
              onNavigateLanguages: () => context.go('/languages'),
              onNavigatePublishers: () => context.go('/publishers'),
              onNavigateSearch: () => context.go('/search'),
              onNavigateAddItem: () => context.go('/items/new'),
              onNavigateImport: () => context.go('/items/import'),
              onNavigateNotes: () => context.go('/notes/all'),
              onNavigateNoteFolders: () => context.go('/notes'),
              onNavigatePinnedNotes: () => context.go('/notes/pinned'),
              onNavigateTasks: () => context.go('/tasks'),
              onNavigateNewTask: () => context.push('/tasks/new'),
              onNavigateCompletedTasks: () => context.go('/tasks/completed'),
              onNavigateKakebo: () => context.go('/kakebo'),
              onNavigateKakeboAccounts: () => context.go('/kakebo/accounts'),
              onNavigateKakeboCategories: () =>
                  context.go('/kakebo/categories'),
              onNavigateNewMovement: () =>
                  context.push('/kakebo/movements/new'),
              onDownloadDatabase: () => downloadCatalogBackup(context),
              onDownloadNotes: () => downloadNotesBackup(context),
              onDownloadTasks: () => downloadTasksBackup(context),
              onDownloadKakebo: () => downloadKakeboBackup(context),
              onDownloadAll: () => downloadAllData(context),
              onLogout: () async {
                await context.read<SessionStateService>().clear();
                if (context.mounted) context.go('/login');
              },
            ),
      body: child,
      floatingActionButton: _floatingButtons(context),
    );
  }
}
