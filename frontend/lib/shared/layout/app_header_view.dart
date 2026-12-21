import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/shared/session/session_state_service.dart';
import 'package:frontend/shared/layout/color_swatch_view.dart';
import 'package:frontend/shared/theme/accent_color_state_service.dart';
import 'package:frontend/shared/theme/app_theme.dart';
import 'package:frontend/shared/theme/theme_state_service.dart';
import 'package:pixelarticons/pixel.dart';

const navWideBreakpoint = 1280.0;
const databaseSectionLabel = 'Database';
const notesSectionLabel = 'Notes';
const tasksSectionLabel = 'Tasks';
const kakeboSectionLabel = 'Kakebo';

const navSubItemIndent = 32.0;

Future<void> _showResponsiveMenu(
  BuildContext context, {
  required List<_NavModule> modules,
  required String? greetingName,
  required ThemeMode themeMode,
  required ValueChanged<ThemeMode> onThemeChanged,
  required AppAccentColor accentColor,
  required ValueChanged<AppAccentColor> onAccentChanged,
  required VoidCallback onDownloadAll,
  required bool isAuthenticated,
  required VoidCallback onLogout,
}) async {
  final width = MediaQuery.sizeOf(context).width;
  final top = MediaQuery.paddingOf(context).top + kToolbarHeight;
  final onTap = await showMenu<VoidCallback>(
    context: context,
    position: RelativeRect.fromLTRB(0, top, 0, 0),
    constraints: BoxConstraints(minWidth: width, maxWidth: width),
    items: [
      if (greetingName != null) ...[
        PopupMenuItem<VoidCallback>(
          enabled: false,
          child: Text(
            'Hi, $greetingName!',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        const PopupMenuDivider(),
      ],
      _CollapsibleModulesEntry(modules: modules),
      const PopupMenuDivider(),
      PopupMenuItem<VoidCallback>(
        value: onDownloadAll,
        child: const Row(
          children: [
            Icon(Pixel.download, size: 20),
            SizedBox(width: 12),
            Expanded(child: Text(downloadAllDataLabel)),
          ],
        ),
      ),
      const PopupMenuDivider(),
      for (final mode in ThemeMode.values)
        PopupMenuItem<VoidCallback>(
          value: () => onThemeChanged(mode),
          child: Row(
            children: [
              Icon(_themeModeIcon(mode), size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text(_themeModeLabel(mode))),
              if (mode == themeMode) const Icon(Pixel.check, size: 18),
            ],
          ),
        ),
      const PopupMenuDivider(),
      PopupMenuItem<VoidCallback>(
        enabled: false,
        child: Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            for (final color in AppAccentColor.values)
              ColorSwatchView(
                color: color.seed,
                size: 24,
                selected: color == accentColor,
                onTap: () => Navigator.of(
                  context,
                ).pop<VoidCallback>(() => onAccentChanged(color)),
              ),
          ],
        ),
      ),
      if (isAuthenticated) ...[
        const PopupMenuDivider(),
        PopupMenuItem<VoidCallback>(
          value: onLogout,
          child: Row(
            children: [
              const Icon(Pixel.logout, size: 20),
              const SizedBox(width: 12),
              Text(
                'Log out',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ),
        ),
      ],
    ],
  );
  onTap?.call();
}

PopupMenuItem<VoidCallback> _navMenuItem(_NavItem item) {
  return PopupMenuItem<VoidCallback>(
    value: item.onTap,
    child: Row(
      children: [
        Icon(item.icon, size: 20),
        const SizedBox(width: 12),
        Flexible(child: Text(item.label, overflow: TextOverflow.ellipsis)),
      ],
    ),
  );
}

class _CollapsibleModulesEntry extends PopupMenuEntry<VoidCallback> {
  const _CollapsibleModulesEntry({required this.modules});

  final List<_NavModule> modules;

  @override
  double get height => kMinInteractiveDimension * modules.length;

  @override
  bool represents(VoidCallback? value) => false;

  @override
  State<_CollapsibleModulesEntry> createState() =>
      _CollapsibleModulesEntryState();
}

class _CollapsibleModulesEntryState extends State<_CollapsibleModulesEntry> {
  static const _rowPadding = EdgeInsets.symmetric(horizontal: 12);
  static const _rowConstraints = BoxConstraints(
    minHeight: kMinInteractiveDimension,
  );

  int? _expanded;

  void _toggle(int index) =>
      setState(() => _expanded = _expanded == index ? null : index);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, module) in widget.modules.indexed) ...[
          if (index > 0) const Divider(height: 16),
          InkWell(
            key: ValueKey('nav-module-${module.home.label}'),
            onTap: () => _toggle(index),
            child: Container(
              constraints: _rowConstraints,
              padding: _rowPadding,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Expanded(child: _ModuleLabel(module.home)),
                  Icon(
                    _expanded == index ? Pixel.chevronup : Pixel.chevrondown,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 150),
            alignment: Alignment.topCenter,
            child: _expanded == index
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final item in module.items) _itemRow(theme, item),
                    ],
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ],
    );
  }

  Widget _itemRow(ThemeData theme, _NavItem item) {
    return InkWell(
      onTap: () => Navigator.of(context).pop<VoidCallback>(item.onTap),
      child: Container(
        constraints: _rowConstraints,
        padding: _rowPadding,
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(left: navSubItemIndent),
          child: Row(
            children: [
              Icon(item.icon, size: 20),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  item.label,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleLabel extends StatelessWidget {
  const _ModuleLabel(this.item);

  final _NavItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(item.icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            item.label,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _ModuleMenuButton extends StatelessWidget {
  const _ModuleMenuButton({required this.module});

  final _NavModule module;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<VoidCallback>(
      tooltip: module.home.label,
      onSelected: (onTap) => onTap(),
      itemBuilder: (context) => [
        for (final item in module.items) _navMenuItem(item),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(module.home.icon),
            const SizedBox(width: 6),
            Text(
              module.home.label,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const Icon(Pixel.chevrondown, size: 18),
          ],
        ),
      ),
    );
  }
}

IconData _themeModeIcon(ThemeMode mode) => switch (mode) {
  ThemeMode.light => Pixel.sun,
  ThemeMode.dark => Pixel.moon,
  ThemeMode.system => Pixel.monitor,
};

String _themeModeLabel(ThemeMode mode) => switch (mode) {
  ThemeMode.light => 'Light',
  ThemeMode.dark => 'Dark',
  ThemeMode.system => 'System',
};

PopupMenuItem<ThemeMode> _themeModeMenuItem(
  ThemeMode mode,
  ThemeMode selected,
) {
  return PopupMenuItem<ThemeMode>(
    value: mode,
    child: Row(
      children: [
        Icon(_themeModeIcon(mode), size: 20),
        const SizedBox(width: 12),
        Expanded(child: Text(_themeModeLabel(mode))),
        if (mode == selected) const Icon(Pixel.check, size: 18),
      ],
    ),
  );
}

const downloadDataLabel = 'Download data';
const downloadAllDataLabel = 'Download all data';

_NavItem _downloadItem(VoidCallback onTap) =>
    _NavItem(label: downloadDataLabel, icon: Pixel.download, onTap: onTap);

class _NavModule {
  const _NavModule({required this.home, required this.items});

  final _NavItem home;
  final List<_NavItem> items;
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

class AppHeaderView extends StatelessWidget implements PreferredSizeWidget {
  const AppHeaderView({
    required this.onNavigateHome,
    required this.onNavigateItems,
    required this.onNavigateCompleted,
    required this.onNavigateCategories,
    required this.onNavigateFormats,
    required this.onNavigateTags,
    required this.onNavigateTopics,
    required this.onNavigateAuthors,
    required this.onNavigateLanguages,
    required this.onNavigatePublishers,
    required this.onNavigateSearch,
    required this.onNavigateAddItem,
    required this.onNavigateImport,
    required this.onNavigateNotes,
    required this.onNavigateNoteFolders,
    required this.onNavigatePinnedNotes,
    required this.onNavigateTasks,
    required this.onNavigateNewTask,
    required this.onNavigateCompletedTasks,
    required this.onNavigateKakebo,
    required this.onNavigateKakeboAccounts,
    required this.onNavigateKakeboCategories,
    required this.onNavigateNewMovement,
    required this.onDownloadDatabase,
    required this.onDownloadNotes,
    required this.onDownloadTasks,
    required this.onDownloadKakebo,
    required this.onDownloadAll,
    required this.onLogout,
    super.key,
  });

  final VoidCallback onNavigateHome;
  final VoidCallback onNavigateItems;
  final VoidCallback onNavigateCompleted;
  final VoidCallback onNavigateCategories;
  final VoidCallback onNavigateFormats;
  final VoidCallback onNavigateTags;
  final VoidCallback onNavigateTopics;
  final VoidCallback onNavigateAuthors;
  final VoidCallback onNavigateLanguages;
  final VoidCallback onNavigatePublishers;
  final VoidCallback onNavigateSearch;
  final VoidCallback onNavigateAddItem;
  final VoidCallback onNavigateImport;
  final VoidCallback onNavigateNotes;
  final VoidCallback onNavigateNoteFolders;
  final VoidCallback onNavigatePinnedNotes;
  final VoidCallback onNavigateTasks;
  final VoidCallback onNavigateNewTask;
  final VoidCallback onNavigateCompletedTasks;
  final VoidCallback onNavigateKakebo;
  final VoidCallback onNavigateKakeboAccounts;
  final VoidCallback onNavigateKakeboCategories;
  final VoidCallback onNavigateNewMovement;
  final VoidCallback onDownloadDatabase;
  final VoidCallback onDownloadNotes;
  final VoidCallback onDownloadTasks;
  final VoidCallback onDownloadKakebo;
  final VoidCallback onDownloadAll;
  final VoidCallback onLogout;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = context.select(
      (SessionStateService service) => service.state is SessionAuthenticated,
    );
    final greetingName = context.select((SessionStateService service) {
      final state = service.state;
      if (state is! SessionAuthenticated) return null;
      final displayName = state.displayName?.trim();
      if (displayName != null && displayName.isNotEmpty) return displayName;
      final email = state.email;
      if (email != null && email.contains('@')) return email.split('@').first;
      return null;
    });
    final themeMode = context.watch<ThemeStateService>().state;
    final accentColor = context.watch<AccentColorStateService>().state;
    final isWide = MediaQuery.sizeOf(context).width >= navWideBreakpoint;
    void onThemeChanged(ThemeMode mode) =>
        context.read<ThemeStateService>().setMode(mode);
    void onAccentChanged(AppAccentColor color) =>
        context.read<AccentColorStateService>().setColor(color);

    final databaseItems = [
      _NavItem(
        label: 'Complete collection',
        icon: Pixel.grid,
        onTap: onNavigateItems,
      ),
      _NavItem(
        label: 'Completed',
        icon: Pixel.check,
        onTap: onNavigateCompleted,
      ),
      _NavItem(
        label: 'Categories',
        icon: Pixel.bookmarks,
        onTap: onNavigateCategories,
      ),
      _NavItem(
        label: 'Formats',
        icon: Pixel.cardstack,
        onTap: onNavigateFormats,
      ),
      _NavItem(label: 'Tags', icon: Pixel.label, onTap: onNavigateTags),
      _NavItem(label: 'Topics', icon: Pixel.note, onTap: onNavigateTopics),
      _NavItem(label: 'Authors', icon: Pixel.user, onTap: onNavigateAuthors),
      _NavItem(
        label: 'Languages',
        icon: Pixel.flag,
        onTap: onNavigateLanguages,
      ),
      _NavItem(
        label: 'Publishers',
        icon: Pixel.building,
        onTap: onNavigatePublishers,
      ),
      _NavItem(
        label: 'Add item',
        icon: Pixel.fileplus,
        onTap: onNavigateAddItem,
      ),
      _NavItem(label: 'Import', icon: Pixel.upload, onTap: onNavigateImport),
      _downloadItem(onDownloadDatabase),
    ];
    final modules = [
      _NavModule(
        home: _NavItem(
          label: databaseSectionLabel,
          icon: Pixel.server,
          onTap: onNavigateItems,
        ),
        items: databaseItems,
      ),
      _NavModule(
        home: _NavItem(
          label: notesSectionLabel,
          icon: Pixel.notes,
          onTap: onNavigateNotes,
        ),
        items: [
          _NavItem(
            label: 'All notes',
            icon: Pixel.notes,
            onTap: onNavigateNotes,
          ),
          _NavItem(
            label: 'Folders',
            icon: Pixel.folder,
            onTap: onNavigateNoteFolders,
          ),
          _NavItem(
            label: 'Pinned',
            icon: Pixel.pin,
            onTap: onNavigatePinnedNotes,
          ),
          _downloadItem(onDownloadNotes),
        ],
      ),
      _NavModule(
        home: _NavItem(
          label: tasksSectionLabel,
          icon: Pixel.checklist,
          onTap: onNavigateTasks,
        ),
        items: [
          _NavItem(
            label: 'All tasks',
            icon: Pixel.checklist,
            onTap: onNavigateTasks,
          ),
          _NavItem(
            label: 'Completed',
            icon: Pixel.check,
            onTap: onNavigateCompletedTasks,
          ),
          _NavItem(
            label: 'New task',
            icon: Pixel.plus,
            onTap: onNavigateNewTask,
          ),
          _downloadItem(onDownloadTasks),
        ],
      ),
      _NavModule(
        home: _NavItem(
          label: kakeboSectionLabel,
          icon: Pixel.euro,
          onTap: onNavigateKakebo,
        ),
        items: [
          _NavItem(
            label: 'Calendar',
            icon: Pixel.calendar,
            onTap: onNavigateKakebo,
          ),
          _NavItem(
            label: 'Accounts',
            icon: Pixel.creditcard,
            onTap: onNavigateKakeboAccounts,
          ),
          _NavItem(
            label: 'Categories',
            icon: Pixel.label,
            onTap: onNavigateKakeboCategories,
          ),
          _NavItem(
            label: 'New movement',
            icon: Pixel.plus,
            onTap: onNavigateNewMovement,
          ),
          _downloadItem(onDownloadKakebo),
        ],
      ),
    ];

    return AppBar(
      title: InkWell(
        onTap: onNavigateHome,
        child: Text(
          'VANIABASE',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
      actions: [
        if (greetingName != null && isWide)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: Text(
                'Hi, $greetingName!',
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ),
        IconButton(
          onPressed: onNavigateSearch,
          icon: const Icon(Pixel.search),
          tooltip: 'Search',
        ),
        ...isWide
            ? [
                Flexible(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final module in modules)
                          _ModuleMenuButton(module: module),
                        IconButton(
                          onPressed: onDownloadAll,
                          icon: const Icon(Pixel.download),
                          tooltip: downloadAllDataLabel,
                        ),
                        PopupMenuButton<ThemeMode>(
                          tooltip: 'Theme',
                          icon: Icon(_themeModeIcon(themeMode)),
                          onSelected: onThemeChanged,
                          itemBuilder: (context) => [
                            for (final mode in ThemeMode.values)
                              _themeModeMenuItem(mode, themeMode),
                          ],
                        ),
                        PopupMenuButton<AppAccentColor>(
                          tooltip: 'Accent color',
                          icon: ColorSwatchView(color: accentColor.seed),
                          onSelected: onAccentChanged,
                          itemBuilder: (context) => [
                            PopupMenuItem<AppAccentColor>(
                              enabled: false,
                              child: Wrap(
                                spacing: 12,
                                runSpacing: 8,
                                children: [
                                  for (final color in AppAccentColor.values)
                                    ColorSwatchView(
                                      color: color.seed,
                                      size: 24,
                                      selected: color == accentColor,
                                      onTap: () =>
                                          Navigator.of(context).pop(color),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (isAuthenticated)
                          IconButton(
                            onPressed: onLogout,
                            icon: const Icon(Pixel.logout),
                            tooltip: 'Log out',
                          ),
                      ],
                    ),
                  ),
                ),
              ]
            : [
                Builder(
                  builder: (context) => IconButton(
                    icon: const Icon(Pixel.menu),
                    tooltip: 'Menu',
                    onPressed: () => _showResponsiveMenu(
                      context,
                      modules: modules,
                      greetingName: greetingName,
                      themeMode: themeMode,
                      onThemeChanged: onThemeChanged,
                      accentColor: accentColor,
                      onAccentChanged: onAccentChanged,
                      onDownloadAll: onDownloadAll,
                      isAuthenticated: isAuthenticated,
                      onLogout: onLogout,
                    ),
                  ),
                ),
              ],
      ],
    );
  }
}
