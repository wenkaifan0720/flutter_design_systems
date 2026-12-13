import 'package:polariscope_ui/polariscope_ui.dart';

/// The page to show in a test, where the URL has none.
@visibleForTesting
String? debugGateM2Page;

/// The navigation, overlay, feedback and chart parts at fixed places for the
/// first-touch gate, one phone screen a page (`#/gate-m2?p=nav`, `overlays`,
/// `feedback`): each run is a cold load and its first action the part's
/// first touch.
class GateM2Sheet extends StatefulWidget {
  const GateM2Sheet({super.key});

  @override
  State<GateM2Sheet> createState() => _GateM2SheetState();
}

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
];

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

final _hours = PolariscopeChartSeries(
  label: 'Focus',
  points: [
    for (final (i, y) in [3.0, 4.5, 2.0, 5.0, 3.5].indexed)
      PolariscopeChartPoint(i.toDouble(), y),
  ],
);

class _GateM2SheetState extends State<GateM2Sheet> {
  String get _page {
    if (debugGateM2Page case final page?) return page;
    final f = Uri.base.fragment;
    final q = f.indexOf('?');
    if (q < 0) return 'nav';
    for (final kv in f.substring(q + 1).split('&')) {
      if (kv.startsWith('p=')) return kv.substring(2);
    }
    return 'nav';
  }

  int _page2 = 0;
  int _rail = 0;
  bool _banner = true;
  final _field = TextEditingController(text: 'Proof the studio map');

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  Widget _column(List<Widget> children) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: children,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => switch (_page) {
    'overlays' => _overlays(context),
    'feedback' => _feedback(context),
    _ => _nav(context),
  };

  Widget _nav(BuildContext context) => _column([
    PolariscopeBreadcrumb(
      crumbs: [
        PolariscopeCrumb(label: 'Projects', onPressed: () {}),
        PolariscopeCrumb(label: 'Studio', onPressed: () {}),
        const PolariscopeCrumb(label: 'Field guide'),
      ],
    ),
    PolariscopePagination(
      page: _page2,
      count: 6,
      onChanged: (p) => setState(() => _page2 = p),
    ),
    PolariscopeMenuBar(
      menus: [
        PolariscopeMenuEntry(
          label: 'File',
          children: [
            PolariscopeMenuEntry(label: 'New task', onPressed: () {}),
            PolariscopeMenuEntry(label: 'Export', onPressed: () {}),
          ],
        ),
        PolariscopeMenuEntry(
          label: 'View',
          children: [PolariscopeMenuEntry(label: 'Week', onPressed: () {})],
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
            icon: PolariscopeIcon(icon),
            semanticLabel: label,
            onPressed: () {},
          ),
      ],
    ),
    SizedBox(
      height: 260,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PolariscopeNavigationRail(
            destinations: _places,
            selectedIndex: _rail,
            onDestinationSelected: (i) => setState(() => _rail = i),
          ),
          const Expanded(child: SizedBox()),
          Align(
            alignment: AlignmentDirectional.bottomEnd,
            child: PolariscopeFloatingActionButton(
              icon: const PolariscopeIcon(PolariscopeIcons.plus),
              semanticLabel: 'New task',
              onPressed: () {},
            ),
          ),
        ],
      ),
    ),
  ]);

  Widget _overlays(BuildContext context) => _column([
    Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        PolariscopeMenu(
          entries: [
            PolariscopeMenuEntry(label: 'Rename', onPressed: () {}),
            const PolariscopeMenuEntry.divider(),
            PolariscopeMenuEntry(
              label: 'Delete',
              isDestructiveAction: true,
              onPressed: () {},
            ),
          ],
          builder: (context, anchor) => PolariscopeButton(
            onPressed: anchor.toggle,
            child: const Text('Menu'),
          ),
        ),
        PolariscopePopover(
          semanticLabel: 'Filters',
          builder: (context, anchor) => PolariscopeButton(
            onPressed: anchor.toggle,
            child: const Text('Popover'),
          ),
          content: (context, close) => const Text('Only open tasks'),
        ),
        PolariscopeButton(
          onPressed: () => showPolariscopeBottomSheet<void>(
            context: context,
            title: const Text('Session'),
            builder: (context) => const Text('Deep work, 50 minutes.'),
          ),
          child: const Text('Bottom sheet'),
        ),
        PolariscopeButton(
          onPressed: () => showPolariscopeSideSheet<void>(
            context: context,
            title: const Text('Filters'),
            builder: (context) => const Text('Only open tasks'),
          ),
          child: const Text('Side sheet'),
        ),
        PolariscopeButton(
          onPressed: () => showPolariscopeActionSheet(
            context: context,
            title: const Text('Field guide'),
            actions: [
              PolariscopeSheetAction('Duplicate', onPressed: () {}),
              PolariscopeSheetAction('Archive', onPressed: () {}),
            ],
          ),
          child: const Text('Action sheet'),
        ),
        PolariscopeButton(
          onPressed: () => showPolariscopeCommandPalette(
            context,
            commands: [
              PolariscopeCommand(label: 'Start timer', onPressed: () {}),
              PolariscopeCommand(label: 'New task', onPressed: () {}),
            ],
          ),
          child: const Text('Commands'),
        ),
      ],
    ),
    const PolariscopeTooltip(
      message: 'Saved files',
      child: Text('Hold for a tip'),
    ),
    PolariscopeContextMenu(
      entries: [PolariscopeMenuEntry(label: 'Copy', onPressed: () {})],
      child: const Text('Hold for actions'),
    ),
  ]);

  Widget _feedback(BuildContext context) => _column([
    if (_banner)
      PolariscopeBanner(
        tone: PolariscopeTone.warning,
        title: const Text('Offline'),
        message: const Text('Changes save when you reconnect.'),
        onDismiss: () => setState(() => _banner = false),
      ),
    PolariscopeTextField(label: 'Task', controller: _field),
    PolariscopeCard(
      child: PolariscopeBarChart(
        semanticLabel: 'Hours by day',
        categories: _days,
        series: [_hours],
        height: 160,
      ),
    ),
    SizedBox(
      height: 160,
      child: PolariscopeRefreshIndicator(
        onRefresh: () => Future<void>.delayed(const Duration(seconds: 1)),
        child: ListView(
          children: [
            for (final t in ['Brand refresh', 'Annual report', 'Onboarding'])
              PolariscopeListTile(title: Text(t)),
          ],
        ),
      ),
    ),
  ]);
}
