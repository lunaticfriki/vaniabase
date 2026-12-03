import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/catalog/presentation/item_detail/item_detail_view.dart';
import 'package:frontend/shared/layout/app_header_view.dart';
import 'package:frontend/shared/session/session_state_service.dart';
import 'package:go_router/go_router.dart';
import 'package:pixelarticons/pixel.dart';

const _addItemFabHiddenRoutes = {
  '/items/:id',
  '/items/:id/edit',
  '/items/new',
  '/items/import',
};

/// Notes pages have their own floating button (new note), or none.
bool _isNotesRoute(String? path) =>
    path == '/notes' || (path?.startsWith('/notes/') ?? false);

class AppShellView extends StatelessWidget {
  const AppShellView({required this.state, required this.child, super.key});

  final GoRouterState state;
  final Widget child;

  bool get _isItemDetailPage => state.fullPath == '/items/:id';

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
              onNavigateNotes: () => context.go('/notes'),
              onNavigatePinnedNotes: () => context.go('/notes/pinned'),
              onLogout: () async {
                await context.read<SessionStateService>().clear();
                if (context.mounted) context.go('/login');
              },
            ),
      body: child,
      floatingActionButton:
          _addItemFabHiddenRoutes.contains(state.fullPath) ||
              _isNotesRoute(state.fullPath)
          ? null
          : FloatingActionButton(
              onPressed: () => context.go('/items/new'),
              tooltip: 'Add item',
              child: const Icon(Pixel.fileplus),
            ),
    );
  }
}
