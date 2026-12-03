import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/catalog/application/item/item_read_service.dart';
import 'package:frontend/modules/catalog/application/search/search_state_service.dart';
import 'package:frontend/modules/catalog/presentation/bulk_export_feedback.dart';
import 'package:frontend/modules/catalog/presentation/search/search_view.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/shared/layout/item_view_mode.dart';
import 'package:frontend/shared/layout/item_view_mode_state_service.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchContainer extends StatefulWidget {
  const SearchContainer({
    required this.noteResultsBuilder,
    this.initialQuery,
    super.key,
  });

  final String? initialQuery;
  final NoteResultsBuilder noteResultsBuilder;

  @override
  State<SearchContainer> createState() => _SearchContainerState();
}

class _SearchContainerState extends State<SearchContainer> {
  late final SearchStateService _stateService;
  late final ItemViewModeStateService _viewModeService;
  late final _controller = TextEditingController(text: widget.initialQuery);

  @override
  void initState() {
    super.initState();
    _stateService = SearchStateService(
      getIt<ItemReadService>(),
      getIt<NoteReadService>(),
      initialQuery: widget.initialQuery,
    );
    _viewModeService = ItemViewModeStateService(
      getIt<SharedPreferences>(),
      'item_list_view_mode',
    );
  }

  @override
  void dispose() {
    _stateService.close();
    _viewModeService.close();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _stateService),
        BlocProvider.value(value: _viewModeService),
      ],
      child: BlocBuilder<SearchStateService, SearchState>(
        builder: (context, state) {
          final loaded = state is SearchLoaded ? state : null;
          return BlocBuilder<ItemViewModeStateService, ItemViewMode>(
            builder: (context, viewMode) => SearchView(
              state: state,
              controller: _controller,
              onQueryChanged: (query) =>
                  context.read<SearchStateService>().onQueryChanged(query),
              onItemTap: (item) => context.push('/items/${item.id}'),
              onNoteTap: (note) => context.push('/notes/${note.id}'),
              noteResultsBuilder: widget.noteResultsBuilder,
              viewMode: viewMode,
              onViewModeChanged: (mode) =>
                  context.read<ItemViewModeStateService>().setMode(mode),
              onExport: loaded == null
                  ? null
                  : () => exportItemsWithFeedback(
                      context,
                      loaded.items,
                      'search-${loaded.query}',
                    ),
            ),
          );
        },
      ),
    );
  }
}
