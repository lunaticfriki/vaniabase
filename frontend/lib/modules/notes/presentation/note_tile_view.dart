import 'package:flutter/material.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/shared/format_note_date_util.dart';
import 'package:pixelarticons/pixel.dart';

class NoteTileView extends StatelessWidget {
  const NoteTileView({
    required this.note,
    required this.onTap,
    this.onTogglePin,
    this.leading,
    super.key,
  });

  final NoteReadModel note;
  final VoidCallback onTap;

  /// When given, the pin is a button (pin/unpin) shown on every note;
  /// otherwise it's only an indicator on pinned notes.
  final VoidCallback? onTogglePin;

  /// Before the title, e.g. a drag handle.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preview = note.preview;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              if (leading case final leading?) ...[
                leading,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.title.isEmpty ? 'Untitled' : note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: formatNoteDateUtil(note.updatedAt),
                            style: TextStyle(color: theme.colorScheme.primary),
                          ),
                          if (preview.isNotEmpty) TextSpan(text: '  $preview'),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTogglePin != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  key: ValueKey('pin-${note.id}'),
                  onPressed: onTogglePin,
                  isSelected: note.pinned,
                  icon: Icon(
                    Pixel.pin,
                    size: 18,
                    color: note.pinned
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.5,
                          ),
                  ),
                  tooltip: note.pinned ? 'Unpin' : 'Pin',
                ),
              ] else if (note.pinned) ...[
                const SizedBox(width: 12),
                Icon(Pixel.pin, size: 18, color: theme.colorScheme.primary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
