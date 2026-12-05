import 'package:flutter/material.dart';
import 'package:pixelarticons/pixel.dart';

class AddMenuAction {
  const AddMenuAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String id;
  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

class AddMenuFabView extends StatefulWidget {
  const AddMenuFabView({required this.actions, super.key});

  final List<AddMenuAction> actions;

  @override
  State<AddMenuFabView> createState() => _AddMenuFabViewState();
}

class _AddMenuFabViewState extends State<AddMenuFabView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 150),
  );
  bool _open = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _open = !_open);
    _open ? _controller.forward() : _controller.reverse();
  }

  void _select(AddMenuAction action) {
    setState(() => _open = false);
    _controller.value = 0;
    action.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TapRegion(
      onTapOutside: (_) {
        if (_open) _toggle();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (_open)
            for (final action in widget.actions)
              FadeTransition(
                opacity: _controller,
                child: SizeTransition(
                  sizeFactor: _controller,
                  alignment: Alignment.bottomRight,
                  fixedCrossAxisSizeFactor: 1,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12, right: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Material(
                          color: theme.colorScheme.surfaceContainerHigh,
                          elevation: 2,
                          borderRadius: BorderRadius.circular(8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => _select(action),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: Text(
                                action.label,
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        FloatingActionButton.small(
                          key: ValueKey('add-menu-${action.id}'),
                          heroTag: 'add-menu-${action.id}',
                          onPressed: () => _select(action),
                          tooltip: action.label,
                          child: Icon(action.icon),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          FloatingActionButton(
            key: const ValueKey('add-menu-fab'),
            heroTag: 'add-menu-fab',
            onPressed: _toggle,
            tooltip: _open ? 'Close' : 'Add',
            child: RotationTransition(
              turns: Tween<double>(begin: 0, end: 0.125).animate(_controller),
              child: const Icon(Pixel.plus),
            ),
          ),
        ],
      ),
    );
  }
}
