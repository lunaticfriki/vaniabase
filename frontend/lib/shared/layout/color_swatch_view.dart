import 'package:flutter/material.dart';
import 'package:pixelarticons/pixel.dart';

class ColorSwatchView extends StatelessWidget {
  const ColorSwatchView({
    required this.color,
    this.size = 18,
    this.selected = false,
    this.onTap,
    this.tooltip,
    super.key,
  });

  final Color? color;
  final double size;
  final bool selected;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fill = color;
    final swatch = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill ?? scheme.surface,
        shape: BoxShape.circle,
        border: selected
            ? Border.all(color: scheme.onSurface, width: 2)
            : fill == null
            ? Border.all(color: scheme.outline)
            : null,
      ),
      child: fill == null
          ? Icon(Pixel.close, size: size * 0.6, color: scheme.onSurfaceVariant)
          : null,
    );
    final tappable = onTap == null
        ? swatch
        : InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Padding(padding: const EdgeInsets.all(4), child: swatch),
          );
    final label = tooltip;
    return label == null ? tappable : Tooltip(message: label, child: tappable);
  }
}
