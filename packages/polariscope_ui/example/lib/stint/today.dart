import 'package:polariscope_ui/polariscope_ui.dart';

/// Stint's Today screen: a phone column under 720 wide, a desktop page with
/// a side bar over it.
class StintToday extends StatefulWidget {
  const StintToday({super.key});

  @override
  State<StintToday> createState() => _StintTodayState();
}

class _StintTodayState extends State<StintToday> {
  int _nav = 0;
  final Set<int> _done = {};

  static const _destinations = [
    PolariscopeDestination(
      icon: PolariscopeIcon(PolariscopeIcons.home),
      label: 'Today',
    ),
    PolariscopeDestination(
      icon: PolariscopeIcon(PolariscopeIcons.list),
      label: 'Tasks',
    ),
    PolariscopeDestination(
      icon: PolariscopeIcon(PolariscopeIcons.clock),
      label: 'Time',
    ),
    PolariscopeDestination(
      icon: PolariscopeIcon(PolariscopeIcons.settings),
      label: 'Settings',
    ),
  ];

  Widget _greeting(BuildContext context) {
    final t = PolariscopeTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'FRI · NOV 20',
          style: t.textTheme.caption.copyWith(letterSpacing: 1.2),
        ),
        const SizedBox(height: 4),
        Text('Good morning, Maya', style: t.textTheme.display),
      ],
    );
  }

  Widget _timer(BuildContext context) {
    final t = PolariscopeTheme.of(context);
    return PolariscopeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RUNNING TIMER',
            style: t.textTheme.caption.copyWith(letterSpacing: 1.2),
          ),
          const SizedBox(height: 6),
          Text('Proof the studio map', style: t.textTheme.heading),
          const SizedBox(height: 2),
          Text('Open studio · Since 08:18', style: t.textTheme.small),
          const SizedBox(height: 6),
          // The clock keeps to one line; at large text it shrinks to the
          // card rather than break.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              '01:42:09',
              style: t.textTheme.display.copyWith(
                fontSize: 42,
                height: 1.1,
                letterSpacing: -1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actions(BuildContext context) {
    final stop = PolariscopeButton.primary(
      icon: const PolariscopeIcon(PolariscopeIcons.stop),
      onPressed: () {},
      child: const Text('Stop'),
    );
    final change = PolariscopeButton(
      icon: const PolariscopeIcon(PolariscopeIcons.repeat),
      onPressed: () {},
      child: const Text('Switch task'),
    );
    // Side by side; one over the other when large text would cut a label.
    if (MediaQuery.textScalerOf(context).scale(10) > 15) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [stop, const SizedBox(height: 10), change],
      );
    }
    return Row(
      children: [
        Expanded(child: stop),
        const SizedBox(width: 10),
        Expanded(child: change),
      ],
    );
  }

  Widget _stats(BuildContext context) => const Row(
    children: [
      Expanded(
        child: _Stat(
          label: 'Open tasks',
          value: '30',
          delta: '4 due today',
          up: false,
        ),
      ),
      SizedBox(width: 10),
      Expanded(
        child: _Stat(
          label: 'Hours this week',
          value: '15h 45m',
          delta: '+2h',
          up: true,
        ),
      ),
    ],
  );

  Widget _plan(BuildContext context) {
    final t = PolariscopeTheme.of(context);
    const tasks = [
      ('Proof the studio map', 'Open studio · Running timer'),
      ('Edit the walking route', 'Field guide'),
      ('Send the April invoice', 'Northwind'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "TODAY'S PLAN",
          style: t.textTheme.caption.copyWith(letterSpacing: 1.2),
        ),
        const SizedBox(height: 8),
        PolariscopeCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (final (i, task) in tasks.indexed) ...[
                if (i > 0) const PolariscopeDivider(indent: 62, endIndent: 16),
                PolariscopeListTile(
                  leading: PolariscopeCheckbox(
                    value: _done.contains(i),
                    semanticLabel: task.$1,
                    onChanged: (v) => setState(
                      () => v == true ? _done.add(i) : _done.remove(i),
                    ),
                  ),
                  title: Text(task.$1),
                  subtitle: Text(task.$2),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _appBar(BuildContext context) {
    final t = PolariscopeTheme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
      child: Row(
        children: [
          Expanded(child: Text('Today', style: t.textTheme.title)),
          PolariscopeIconButton(
            icon: const PolariscopeIcon(PolariscopeIcons.search),
            semanticLabel: 'Search',
            flat: true,
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 720) return _phone(context);
      return _desktop(context);
    },
  );

  // The page runs on under the navigation bar, which floats over it.
  Widget _phone(BuildContext context) => SafeArea(
    bottom: false,
    child: Column(
      children: [
        _appBar(context),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(child: _phoneList(context)),
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 0,
                child: PolariscopeNavigationBar(
                  destinations: _destinations,
                  selectedIndex: _nav,
                  onDestinationSelected: (i) => setState(() => _nav = i),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _phoneList(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      20,
      4,
      20,
      MediaQuery.paddingOf(context).bottom + 120,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _greeting(context),
        const SizedBox(height: 18),
        _timer(context),
        const SizedBox(height: 12),
        _actions(context),
        const SizedBox(height: 12),
        _stats(context),
        const SizedBox(height: 12),
        const _Week(),
        const SizedBox(height: 18),
        _plan(context),
      ],
    ),
  );

  Widget _desktop(BuildContext context) {
    final t = PolariscopeTheme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 240,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 0, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // As tall as the page's own bar, so the two titles line up.
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      heightFactor: 1,
                      child: Text('Stint', style: t.textTheme.title),
                    ),
                  ),
                ),
                PolariscopeCard(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    children: [
                      for (final (i, d) in _destinations.indexed)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: PolariscopeListTile(
                            leading: d.icon,
                            title: Text(d.label),
                            selected: _nav == i,
                            onTap: () => setState(() => _nav = i),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              _appBar(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 28, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _greeting(context),
                      const SizedBox(height: 20),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _timer(context),
                                const SizedBox(height: 12),
                                _actions(context),
                                const SizedBox(height: 20),
                                _plan(context),
                              ],
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _stats(context),
                                const SizedBox(height: 12),
                                const _Week(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.delta,
    required this.up,
  });

  final String label;
  final String value;
  final String delta;
  final bool up;

  @override
  Widget build(BuildContext context) {
    final t = PolariscopeTheme.of(context);
    final tone = up ? t.colors.success : t.colors.warning;
    return PolariscopeCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: t.textTheme.small),
          const SizedBox(height: 2),
          Text(
            value,
            style: t.textTheme.title.copyWith(fontSize: 24, height: 1.2),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              PolariscopeIcon(
                up ? PolariscopeIcons.arrowUp : PolariscopeIcons.arrowDown,
                size: 14,
                color: tone,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  delta,
                  style: t.textTheme.caption.copyWith(color: tone),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Hours a day this week: bars printed in the key ink on a plate.
class _Week extends StatelessWidget {
  const _Week();

  static const _hours = [3.2, 3.8, 4.1, 4.4, 2.6, 0.0, 0.0];
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final t = PolariscopeTheme.of(context);
    return PolariscopeCard(
      child: Semantics(
        label:
            'Hours this week: ${[for (final (i, h) in _hours.indexed) '${_days[i]} $h'].join(', ')}',
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('This week', style: t.textTheme.heading),
              const SizedBox(height: 14),
              // The bars keep their height; the day labels under them grow
              // with the text and shrink only to their column's width.
              SizedBox(
                height: 90,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final h in _hours)
                      Expanded(
                        // Each bar stands on the base line.
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: 14,
                            height: h <= 0 ? 3 : 90 * h / 4.4,
                            decoration: BoxDecoration(
                              color: h <= 0 ? t.colors.rule : t.colors.key,
                              borderRadius: BorderRadius.circular(7),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final (i, day) in _days.indexed)
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          day,
                          style: t.textTheme.caption.copyWith(
                            color: i == 4 ? t.colors.ink : t.colors.inkSoft,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
