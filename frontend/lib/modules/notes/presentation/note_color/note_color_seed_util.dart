import 'dart:ui';

import 'package:core/modules/notes/domain/value_objects/note_color.dart';
import 'package:frontend/shared/theme/app_theme.dart';

Color? noteColorSeedUtil(NoteColor color) => AppAccentColor.values
    .where((accent) => accent.name == color.name)
    .firstOrNull
    ?.seed;
