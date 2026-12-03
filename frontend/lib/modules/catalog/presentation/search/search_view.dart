import 'package:flutter/material.dart';
import 'package:frontend/modules/catalog/application/item/item_read_model.dart';
import 'package:frontend/modules/catalog/application/search/search_state_service.dart';
import 'package:frontend/modules/catalog/presentation/item_card_view.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/shared/layout/app_footer_view.dart';
import 'package:frontend/shared/layout/item_view_mode.dart';
import 'package:frontend/shared/layout/item_view_mode_toggle.dart';
import 'package:frontend/shared/layout/responsive_item_grid.dart';
import 'package:pixelarticons/pixel.dart';

class SearchView extends StatelessWidget {
  const SearchView({
    required this.state,
    required this.controller,
    required this.onQueryChanged,
    required this.onItemTap,
    required this.onNoteTap,
    required this.viewMode,
    required this.onViewModeChanged,
    this.onExport,
    super.key,
  });

  final SearchState state;
  final TextEditingController controller;
  final void Function(String query) onQueryChanged;
  final void Function(ItemReadModel item) onItemTap;
  final void Function(NoteReadModel note) onNoteTap;
  final ItemViewMode viewMode;
  final ValueChanged<ItemViewMode> onViewModeChanged;
  final VoidCallback? onExport;

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.sizeOf(context).width >= itemViewModeWideBreakpoint;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  'Search',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              if (onExport != null)
                IconButton(
                  tooltip: 'Export',
                  icon: const Icon(Pixel.download),
                  onPressed: onExport,
                ),
              if (!isWide)
                ItemViewModeToggle(
                  mode: viewMode,
                  onChanged: onViewModeChanged,
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            autofocus: true,
            onChanged: onQueryChanged,
            decoration: const InputDecoration(
              labelText: 'Search items and notes',
              helperText:
                  'Items: title, creator, publisher, topic, reference, year and '
                  'tags. Notes: title and text',
              prefixIcon: Icon(Pixel.search),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _SearchResults(
              state: state,
              onItemTap: onItemTap,
              onNoteTap: onNoteTap,
              viewMode: viewMode,
              isWide: isWide,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({
    required this.state,
    required this.onItemTap,
    required this.onNoteTap,
    required this.viewMode,
    required this.isWide,
  });

  final SearchState state;
  final void Function(ItemReadModel item) onItemTap;
  final void Function(NoteReadModel note) onNoteTap;
  final ItemViewMode viewMode;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final effectiveMode = isWide ? ItemViewMode.grid : viewMode;

    return switch (state) {
      SearchIdle() => const Center(
        child: Text('Type to search your items and notes.'),
      ),
      SearchInProgress() => const Center(child: CircularProgressIndicator()),
      SearchError(:final message) => Center(child: Text(message)),
      SearchLoaded(:final query, :final items, :final notes) =>
        SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (items.isEmpty && notes.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: Text('No results for "$query".')),
                ),
              if (notes.isNotEmpty) ...[
                _SectionTitle('Notes (${notes.length})'),
                for (final note in notes)
                  _NoteResultTile(note: note, onTap: () => onNoteTap(note)),
                const SizedBox(height: 16),
                if (items.isNotEmpty) _SectionTitle('Items (${items.length})'),
              ],
              if (items.isNotEmpty)
                ResponsiveItemGrid<ItemReadModel>(
                  items: items,
                  keyBuilder: (item) => ValueKey(item.id),
                  targetColumns: effectiveMode.targetColumns(isWide),
                  minItemWidth: effectiveMode.minItemWidth(isWide),
                  maxItemWidth: effectiveMode.maxItemWidth(isWide),
                  itemBuilder: (context, item) => ItemCardView(
                    item: item,
                    onTap: () => onItemTap(item),
                    showDetails: effectiveMode.showDetails(isWide),
                  ),
                ),
              const SizedBox(height: 24),
              const AppFooterView(),
            ],
          ),
        ),
    };
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class _NoteResultTile extends StatelessWidget {
  const _NoteResultTile({required this.note, required this.onTap});

  final NoteReadModel note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final preview = note.preview;
    return Card(
      key: ValueKey('search-note-${note.id}'),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const Icon(Pixel.notes),
        title: Text(
          note.title.isEmpty ? 'Untitled' : note.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: preview.isEmpty
            ? null
            : Text(preview, maxLines: 1, overflow: TextOverflow.ellipsis),
        onTap: onTap,
      ),
    );
  }
}
