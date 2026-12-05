import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter/material.dart';
import 'package:pixelarticons/pixel.dart';

class TaskImportancePickerView extends StatelessWidget {
  const TaskImportancePickerView({
    required this.selected,
    required this.onSelected,
    this.enabled = true,
    this.compact = false,
    super.key,
  });

  final TaskImportance selected;
  final ValueChanged<TaskImportance> onSelected;
  final bool enabled;
  final bool compact;

  static String labelOf(TaskImportance importance) => switch (importance) {
    TaskImportance.low => 'Low',
    TaskImportance.mid => 'Mid',
    TaskImportance.high => 'High',
  };

  static IconData iconOf(TaskImportance importance) => switch (importance) {
    TaskImportance.low => Pixel.cellularsignal1,
    TaskImportance.mid => Pixel.cellularsignal2,
    TaskImportance.high => Pixel.cellularsignal3,
  };

  static Color colorOf(TaskImportance importance, ColorScheme colors) =>
      switch (importance) {
        TaskImportance.low => colors.onSurfaceVariant,
        TaskImportance.mid => colors.tertiary,
        TaskImportance.high => colors.error,
      };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopupMenuButton<TaskImportance>(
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
        for (final importance in TaskImportance.values)
          PopupMenuItem<TaskImportance>(
            key: ValueKey('task-importance-${importance.name}'),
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
