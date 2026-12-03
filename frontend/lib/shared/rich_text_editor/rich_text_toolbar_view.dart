import 'package:flutter/material.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_document.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_editor.dart';
import 'package:pixelarticons/pixel.dart';

class RichTextToolbarView extends StatelessWidget {
  const RichTextToolbarView({
    required this.controller,
    this.enabled = true,
    super.key,
  });

  static const textStyles = {
    RichTextBlockStyle.paragraph: 'Normal',
    RichTextBlockStyle.heading1: 'Heading 1',
    RichTextBlockStyle.heading2: 'Heading 2',
    RichTextBlockStyle.heading3: 'Heading 3',
  };

  static const _inlineButtons = [
    (RichTextInlineStyle.bold, Icons.format_bold, 'Bold'),
    (RichTextInlineStyle.italic, Icons.format_italic, 'Italic'),
    (RichTextInlineStyle.underline, Icons.format_underlined, 'Underline'),
    (
      RichTextInlineStyle.strikethrough,
      Icons.format_strikethrough,
      'Strikethrough',
    ),
    (RichTextInlineStyle.code, Icons.code, 'Inline code'),
  ];

  static const _blockButtons = [
    (RichTextBlockStyle.bulletList, Pixel.bulletlist, 'Bulleted list'),
    (
      RichTextBlockStyle.numberedList,
      Icons.format_list_numbered,
      'Numbered list',
    ),
    (RichTextBlockStyle.checklist, Pixel.checklist, 'Checklist'),
    (RichTextBlockStyle.quote, Icons.format_quote, 'Quote'),
    (RichTextBlockStyle.codeBlock, Pixel.code, 'Code block'),
  ];

  final RichTextEditorController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final inline = controller.activeInlineStyles;
        final block = controller.activeBlockStyle;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _TextStyleMenu(
                value: block,
                enabled: enabled,
                onSelected: controller.toggleBlockStyle,
              ),
              const _Separator(),
              for (final (style, icon, label) in _inlineButtons)
                _ToggleButton(
                  key: ValueKey('rich-text-toolbar-${style.name}'),
                  icon: icon,
                  tooltip: label,
                  selected: inline.contains(style),
                  onPressed: enabled
                      ? () => controller.toggleInlineStyle(style)
                      : null,
                ),
              const _Separator(),
              for (final (style, icon, label) in _blockButtons)
                _ToggleButton(
                  key: ValueKey('rich-text-toolbar-${style.name}'),
                  icon: icon,
                  tooltip: label,
                  selected: block == style,
                  onPressed: enabled
                      ? () => controller.toggleBlockStyle(style)
                      : null,
                ),
              _ToggleButton(
                key: const ValueKey('rich-text-toolbar-outdent'),
                icon: Icons.format_indent_decrease,
                tooltip: 'Decrease indent',
                onPressed: enabled && block.isList ? controller.outdent : null,
              ),
              _ToggleButton(
                key: const ValueKey('rich-text-toolbar-indent'),
                icon: Icons.format_indent_increase,
                tooltip: 'Increase indent',
                onPressed: enabled && block.isList ? controller.indent : null,
              ),
              const _Separator(),
              _ToggleButton(
                key: const ValueKey('rich-text-toolbar-undo'),
                icon: Pixel.undo,
                tooltip: 'Undo',
                onPressed: enabled && controller.canUndo
                    ? controller.undo
                    : null,
              ),
              _ToggleButton(
                key: const ValueKey('rich-text-toolbar-redo'),
                icon: Pixel.redo,
                tooltip: 'Redo',
                onPressed: enabled && controller.canRedo
                    ? controller.redo
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TextStyleMenu extends StatelessWidget {
  const _TextStyleMenu({
    required this.value,
    required this.enabled,
    required this.onSelected,
  });

  final RichTextBlockStyle value;
  final bool enabled;
  final ValueChanged<RichTextBlockStyle> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = RichTextToolbarView.textStyles[value] ?? 'Normal';
    return PopupMenuButton<RichTextBlockStyle>(
      key: const ValueKey('rich-text-toolbar-text-style'),
      enabled: enabled,
      tooltip: 'Text style',
      initialValue: value,
      onSelected: (style) {
        if (style != value) onSelected(style);
      },
      itemBuilder: (context) => [
        for (final MapEntry(key: style, value: name)
            in RichTextToolbarView.textStyles.entries)
          PopupMenuItem(
            value: style,
            child: Text(name, style: _menuStyle(theme, style)),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: enabled ? null : theme.disabledColor,
              ),
            ),
            Icon(
              Pixel.chevrondown,
              size: 18,
              color: enabled ? null : theme.disabledColor,
            ),
          ],
        ),
      ),
    );
  }

  static TextStyle? _menuStyle(ThemeData theme, RichTextBlockStyle style) =>
      switch (style) {
        RichTextBlockStyle.heading1 => theme.textTheme.headlineSmall,
        RichTextBlockStyle.heading2 => theme.textTheme.titleLarge,
        RichTextBlockStyle.heading3 => theme.textTheme.titleMedium,
        _ => theme.textTheme.bodyLarge,
      };
}

class _ToggleButton extends StatelessWidget {
  const _ToggleButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      onPressed: onPressed,
      isSelected: selected,
      icon: Icon(icon, size: 20),
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      color: selected ? colors.primary : null,
      style: selected
          ? IconButton.styleFrom(backgroundColor: colors.primaryContainer)
          : null,
    );
  }
}

class _Separator extends StatelessWidget {
  const _Separator();

  @override
  Widget build(BuildContext context) =>
      const SizedBox(height: 24, child: VerticalDivider(width: 16));
}
