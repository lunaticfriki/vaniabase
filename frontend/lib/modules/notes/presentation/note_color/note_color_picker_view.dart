import 'package:core/modules/notes/domain/value_objects/note_color.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/notes/presentation/note_color/note_color_seed_util.dart';
import 'package:frontend/shared/layout/color_swatch_view.dart';
import 'package:pixelarticons/pixel.dart';

class NoteColorPickerView extends StatelessWidget {
  const NoteColorPickerView({
    required this.selected,
    required this.onSelected,
    this.enabled = true,
    super.key,
  });

  final NoteColor selected;
  final ValueChanged<NoteColor> onSelected;
  final bool enabled;

  static String labelOf(NoteColor color) => color == NoteColor.none
      ? 'No color'
      : '${color.name[0].toUpperCase()}${color.name.substring(1)}';

  @override
  Widget build(BuildContext context) {
    final seed = noteColorSeedUtil(selected);
    return PopupMenuButton<NoteColor>(
      enabled: enabled,
      tooltip: 'Note color',
      onSelected: onSelected,
      icon: Icon(Pixel.colorsswatch, color: seed),
      itemBuilder: (context) => [
        PopupMenuItem<NoteColor>(
          enabled: false,
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              for (final color in NoteColor.values)
                ColorSwatchView(
                  key: ValueKey('note-color-${color.name}'),
                  color: noteColorSeedUtil(color),
                  size: 24,
                  selected: color == selected,
                  tooltip: labelOf(color),
                  onTap: () => Navigator.of(context).pop(color),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
