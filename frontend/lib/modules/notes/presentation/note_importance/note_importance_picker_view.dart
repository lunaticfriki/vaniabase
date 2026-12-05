import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter/material.dart';
import 'package:pixelarticons/pixel.dart';

class NoteImportancePickerView extends StatelessWidget {
  const NoteImportancePickerView({
    required this.selected,
    required this.onSelected,
    this.enabled = true,
    this.compact = false,
    super.key,
  });

  final NoteImportance selected;
  final ValueChanged<NoteImportance> onSelected;
  final bool enabled;
  final bool compact;

  static String labelOf(NoteImportance importance) => switch (importance) {
    NoteImportance.low => 'Low',
    NoteImportance.mid => 'Mid',
    NoteImportance.high => 'High',
  };

  static IconData iconOf(NoteImportance importance) => switch (importance) {
    NoteImportance.low => Pixel.cellularsignal1,
    NoteImportance.mid => Pixel.cellularsignal2,
    NoteImportance.high => Pixel.cellularsignal3,
  };

  static Color colorOf(NoteImportance importance, ColorScheme colors) =>
      switch (importance) {
        NoteImportance.low => colors.onSurfaceVariant,
        NoteImportance.mid => colors.tertiary,
        NoteImportance.high => colors.error,
      };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopupMenuButton<NoteImportance>(
      enabled: enabled,
      tooltip: 'Importance: ${labelOf(selected)}',
      initialValue: selected,
      onSelected: onSelected,
      iconSize: compact ? 18 : null,
      style: compact
          ? IconButton.styleFrom(visualDensity: VisualDensity.compact)
          : null,
      icon: Icon(iconOf(selected), color: colorOf(selected, colors)),
      itemBuilder: (context) => [
        for (final importance in NoteImportance.values)
          PopupMenuItem<NoteImportance>(
            key: ValueKey('note-importance-${importance.name}'),
            value: importance,
            child: Row(
              children: [
                Icon(
                  iconOf(importance),
                  size: 18,
                  color: colorOf(importance, colors),
                ),
                const SizedBox(width: 12),
                Text(labelOf(importance)),
              ],
            ),
          ),
      ],
    );
  }
}
