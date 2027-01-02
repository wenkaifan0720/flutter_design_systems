import 'package:polariscope_ui/polariscope_ui.dart';

import 'common.dart';

const _places = [
  PolariscopeDestination(
    icon: PolariscopeIcon(PolariscopeIcons.home),
    label: 'Today',
  ),
  PolariscopeDestination(
    icon: PolariscopeIcon(PolariscopeIcons.list),
    label: 'Tasks',
  ),
  PolariscopeDestination(
    icon: PolariscopeIcon(PolariscopeIcons.timer),
    label: 'Time',
  ),
  PolariscopeDestination(
    icon: PolariscopeIcon(PolariscopeIcons.settings),
    label: 'Settings',
  ),
];

/// App bars, rails, breadcrumbs, pagination, steps, menus, toolbars and the
/// floating key (`#/navigation`).
class NavigationSheet extends StatefulWidget {
  const NavigationSheet({super.key});

  @override
  State<NavigationSheet> createState() => _NavigationSheetState();
}

class _NavigationSheetState extends State<NavigationSheet> {
  int _rail = 1;
  int _side = 0;
  int _page = 4;

  @override
  Widget build(BuildContext context) => SheetPage(
    groups: [
      SheetGroup(
        title: 'App bar',
        width: 380,
        children: [
          PolariscopeAppBar(
            title: const Text('Today'),
            actions: [
              PolariscopeIconButton(
                flat: true,
                icon: const PolariscopeIcon(PolariscopeIcons.search),
                semanticLabel: 'Search',
                onPressed: () {},
              ),
              PolariscopeIconButton(
                flat: true,
                icon: const PolariscopeIcon(PolariscopeIcons.more),
                semanticLabel: 'More',
                onPressed: () {},
              ),
            ],
          ),
          PolariscopeAppBar(
            leading: PolariscopeIconButton(
              flat: true,
              icon: const PolariscopeIcon(PolariscopeIcons.back),
              semanticLabel: 'Back',
              onPressed: () {},
            ),
            title: const Text('Field guide'),
            actions: [
              PolariscopeButton.primary(
                small: true,
                onPressed: () {},
                child: const Text('Save'),
              ),
            ],
          ),
          PolariscopeBreadcrumb(
            crumbs: [
              PolariscopeCrumb(label: 'Projects', onPressed: () {}),
              PolariscopeCrumb(label: 'Studio', onPressed: () {}),
              const PolariscopeCrumb(label: 'Field guide'),
            ],
          ),
          PolariscopePagination(
            page: _page,
            count: 12,
            onChanged: (p) => setState(() => _page = p),
          ),
          const PolariscopeStepProgress(
            steps: ['Details', 'Team', 'Review'],
            current: 1,
          ),
        ],
      ),
      const SheetGroup(
        title: 'On this page',
        width: 720,
        children: [_Contents()],
      ),
      SheetGroup(
        title: 'Rail and sidebar',
        width: 380,
        children: [
          SizedBox(
            height: 380,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PolariscopeNavigationRail(
                  destinations: _places,
                  selectedIndex: _rail,
                  onDestinationSelected: (i) => setState(() => _rail = i),
                  action: PolariscopeIconButton(
                    icon: const PolariscopeIcon(PolariscopeIcons.plus),
                    semanticLabel: 'New task',
                    onPressed: () {},
                  ),
                ),
                Expanded(
                  child: PolariscopeNavigationRail(
                    extended: true,
                    header: const Text('Stint'),
                    destinations: _places,
                    selectedIndex: _side,
                    onDestinationSelected: (i) => setState(() => _side = i),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      SheetGroup(
        title: 'Menu bar, toolbar, floating key',
        width: 380,
        children: [
          PolariscopeMenuBar(
            menus: [
              PolariscopeMenuEntry(
                label: 'File',
                children: [
                  PolariscopeMenuEntry(
                    label: 'New task',
                    shortcut: 'Ctrl+N',
                    onPressed: () {},
                  ),
                  PolariscopeMenuEntry(label: 'Open…', onPressed: () {}),
                  const PolariscopeMenuEntry.divider(),
                  PolariscopeMenuEntry(
                    label: 'Delete',
                    isDestructiveAction: true,
                    onPressed: () {},
                  ),
                ],
              ),
              PolariscopeMenuEntry(
                label: 'Edit',
                children: [
                  PolariscopeMenuEntry(
                    label: 'Undo',
                    shortcut: 'Ctrl+Z',
                    onPressed: () {},
                  ),
                ],
              ),
              PolariscopeMenuEntry(
                label: 'View',
                children: [
                  PolariscopeMenuEntry(label: 'Night', onPressed: () {}),
                ],
              ),
            ],
          ),
          PolariscopeToolbar(
            semanticLabel: 'Formatting',
            children: [
              for (final (icon, label) in [
                (PolariscopeIcons.edit, 'Edit'),
                (PolariscopeIcons.copy, 'Copy'),
                (PolariscopeIcons.bookmark, 'Bookmark'),
              ])
                PolariscopeIconButton(
                  flat: true,
                  icon: PolariscopeIcon(icon),
                  semanticLabel: label,
                  onPressed: () {},
                ),
              const PolariscopeToolbarDivider(),
              PolariscopeIconButton(
                flat: true,
                icon: const PolariscopeIcon(PolariscopeIcons.trash),
                semanticLabel: 'Delete',
                onPressed: () {},
              ),
            ],
          ),
          Row(
            children: [
              PolariscopeFloatingActionButton(
                icon: const PolariscopeIcon(PolariscopeIcons.plus),
                semanticLabel: 'New task',
                onPressed: () {},
              ),
              const SizedBox(width: 16),
              PolariscopeFloatingActionButton(
                icon: const PolariscopeIcon(PolariscopeIcons.play),
                label: const Text('Start'),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

const _guide = [
  (
    'Set up the instrument',
    'On a table that does not shake, away from the window.',
  ),
  (
    'Load the sample',
    'Hold it at its edges. A finger on its face shows as colour.',
  ),
  (
    'Turn the plate',
    'Slowly, until the bands stand still. Count them from the free end.',
  ),
  ('Write it down', 'The order, the load and the day. One line for each step.'),
];

/// The headings of a long page, and which of them is read.
class _Contents extends StatelessWidget {
  const _Contents();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 300,
    child: PolariscopeContents(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            for (final (title, text) in _guide) ...[
              PolariscopeSectionHeader(title),
              Text(text),
              const SizedBox(height: 40),
            ],
          ],
        ),
      ),
    ),
  );
}
