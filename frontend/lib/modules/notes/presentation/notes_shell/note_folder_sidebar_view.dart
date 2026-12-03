import 'package:flutter/material.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';
import 'package:pixelarticons/pixel.dart';

const noteFolderSidebarWidth = 240.0;

/// Desktop folder list, shared by every notes page (see NotesShellContainer).
class NoteFolderSidebarView extends StatelessWidget {
  const NoteFolderSidebarView({
    required this.folders,
    required this.selectedFolderId,
    required this.onFolderSelected,
    required this.onNewFolder,
    super.key,
  });

  final List<NoteFolderReadModel> folders;
  final String? selectedFolderId;
  final ValueChanged<String> onFolderSelected;
  final VoidCallback onNewFolder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Its own Material: row highlights and ink splashes are painted here,
    // not on the app shell's Material outside the page's layers.
    return Material(
      type: MaterialType.transparency,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 0, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Folders',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('new-folder'),
                  onPressed: onNewFolder,
                  icon: const Icon(Pixel.folderplus, size: 20),
                  tooltip: 'New folder',
                ),
              ],
            ),
          ),
          for (final folder in folders)
            _FolderRow(
              key: ValueKey('folder-${folder.id}'),
              name: folder.name,
              selected: folder.id == selectedFolderId,
              onTap: () => onFolderSelected(folder.id),
            ),
        ],
      ),
    );
  }
}

class _FolderRow extends StatelessWidget {
  const _FolderRow({
    required this.name,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = selected ? colors.onPrimaryContainer : colors.onSurface;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? colors.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(Pixel.folder, size: 20, color: foreground),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.bold : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
