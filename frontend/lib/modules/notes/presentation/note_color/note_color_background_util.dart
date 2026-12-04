import 'package:core/modules/notes/domain/value_objects/note_color.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/notes/presentation/note_color/note_color_seed_util.dart';

Color? noteColorBackgroundUtil(NoteColor color, ThemeData theme) {
  final seed = noteColorSeedUtil(color);
  if (seed == null) return null;
  final strength = theme.brightness == Brightness.dark ? 0.3 : 0.25;
  return Color.alphaBlend(
    seed.withValues(alpha: strength),
    theme.colorScheme.surface,
  );
}
