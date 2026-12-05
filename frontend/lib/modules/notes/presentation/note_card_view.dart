import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/shared/format_note_date_util.dart';
import 'package:frontend/modules/notes/presentation/note_color/note_color_background_util.dart';
import 'package:frontend/modules/notes/presentation/note_color/note_color_seed_util.dart';
import 'package:frontend/modules/notes/presentation/note_importance/note_importance_picker_view.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_plain_text_util.dart';
import 'package:pixelarticons/pixel.dart';

const noteCardGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 280,
  mainAxisExtent: 220,
  mainAxisSpacing: 12,
  crossAxisSpacing: 12,
);

class NoteCardView extends StatelessWidget {
  const NoteCardView({
    required this.note,
    required this.onTap,
    this.onTogglePin,
    this.onImportanceChanged,
    this.leading,
    this.highlighted = false,
    super.key,
  });

  static const previewMaxLines = 6;
  static const _shadowOffset = 6.0;
  static const _shadowInset = 12.0;

  final NoteReadModel note;
  final VoidCallback onTap;
  final VoidCallback? onTogglePin;
  final ValueChanged<NoteImportance>? onImportanceChanged;
  final Widget? leading;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final excerpt = richTextPlainTextUtil(note.body).trim();
    final card = Card(
      color: noteColorBackgroundUtil(note.color, theme),
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: highlighted
          ? RoundedRectangleBorder(
              side: BorderSide(color: theme.colorScheme.primary, width: 2),
            )
          : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (leading case final leading?) ...[
                    leading,
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      formatNoteDateUtil(note.updatedAt),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  if (note.locked)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Icon(
                        Pixel.lock,
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  if (onImportanceChanged case final onImportanceChanged?)
                    NoteImportancePickerView(
                      key: ValueKey('importance-${note.id}'),
                      selected: note.importance,
                      onSelected: onImportanceChanged,
                      compact: true,
                    )
                  else if (note.importance != NoteImportance.low)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Icon(
                        NoteImportancePickerView.iconOf(note.importance),
                        size: 16,
                        color: NoteImportancePickerView.colorOf(
                          note.importance,
                          theme.colorScheme,
                        ),
                      ),
                    ),
                  if (onTogglePin != null)
                    IconButton(
                      key: ValueKey('pin-${note.id}'),
                      onPressed: onTogglePin,
                      isSelected: note.pinned,
                      visualDensity: VisualDensity.compact,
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
                    )
                  else if (note.pinned)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 12, 12, 12),
                      child: Icon(
                        Pixel.pin,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(
                  note.title.isEmpty ? 'Untitled' : note.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (excerpt.isNotEmpty) ...[
                const SizedBox(height: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Text(
                      excerpt,
                      maxLines: previewMaxLines,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return Stack(
      children: [
        Positioned(
          left: _shadowInset,
          top: _shadowInset,
          right: 0,
          bottom: 0,
          child: Container(
            color: noteColorSeedUtil(note.color) ?? theme.colorScheme.primary,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(
            right: _shadowOffset,
            bottom: _shadowOffset,
          ),
          child: card,
        ),
      ],
    );
  }
}
