import 'package:core/modules/kakebo/domain/value_objects/account_color.dart';
import 'package:flutter/material.dart';
import 'package:frontend/shared/theme/app_theme.dart';

Color accountColorUtil(AccountColor color) => AppAccentColor.values
    .firstWhere(
      (accent) => accent.name == color.name,
      orElse: () => AppAccentColor.purple,
    )
    .seed;

String accountColorLabelUtil(AccountColor color) => AppAccentColor.values
    .firstWhere(
      (accent) => accent.name == color.name,
      orElse: () => AppAccentColor.purple,
    )
    .label;

Color incomeColorUtil(ThemeData theme) => theme.brightness == Brightness.dark
    ? const Color(0xFF5BD38A)
    : const Color(0xFF1E8A4C);

Color expenseColorUtil(ThemeData theme) => theme.colorScheme.error;

Color signedAmountColorUtil(ThemeData theme, int cents) {
  if (cents > 0) return incomeColorUtil(theme);
  if (cents < 0) return expenseColorUtil(theme);
  return theme.colorScheme.onSurfaceVariant;
}
