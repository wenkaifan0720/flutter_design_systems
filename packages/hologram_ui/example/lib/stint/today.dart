import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart' show RawButton, RawMenuEntry;

import 'words.dart';

const _weekHours = [6.5, 7.0, 7.5, 5.0, 3.2, 0.0, 0.0];

/// Stint's Today screen in Hologram: a bar of places at the foot on a phone,
/// a rail of them at the start on a desktop.
class TodayScreen extends StatefulWidget {
  /// Today, laid out for a [desktop] or a phone.
  const TodayScreen({super.key, this.desktop = false});

  /// Whether it is laid out for a desktop.
  final bool desktop;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final _done = <int>{2};
  int _nav = 0;

  @override
  Widget build(BuildContext context) {
    final w = StintWords.of(context);
    if (!widget.desktop) {
      return Column(
        children: [
          _TopBar(title: w.today),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _hello(context, w, big: false),
                  const SizedBox(height: 16),
                  _timer(context, w),
                  const SizedBox(height: 16),
                  _week(context, w),
                  const SizedBox(height: 24),
                  _plan(context, w),
                  const SizedBox(height: 24),
                  _blocks(context, w),
                  const SizedBox(height: 24),
                  _team(context, w),
                ],
              ),
            ),
          ),
          _BottomBar(
            selected: _nav,
            onSelected: (i) => setState(() => _nav = i),
          ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 232,
          child: _Sidebar(
            selected: _nav,
            onSelected: (i) => setState(() => _nav = i),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              _TopBar(title: w.today, sub: w.team),
              Expanded(
                child: SingleChildScrollView(
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1040),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(28, 12, 28, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _hello(context, w, big: true),
                            const SizedBox(height: 20),
                            _pair(_timer(context, w), _week(context, w)),
                            const SizedBox(height: 28),
                            _pair(_plan(context, w), _team(context, w)),
                            const SizedBox(height: 28),
                            _pair(_blocks(context, w), _feed(context, w)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pair(Widget a, Widget b) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: a),
      const SizedBox(width: 20),
      Expanded(child: b),
    ],
  );

  Widget _hello(BuildContext context, StintWords w, {required bool big}) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          w.date,
          style: theme.textTheme.labelSmall.copyWith(color: c.light),
        ),
        const SizedBox(height: 4),
        Semantics(
          header: true,
          child: Text(
            w.greeting,
            style: (big ? theme.textTheme.headline : theme.textTheme.title)
                .copyWith(color: c.ink),
          ),
        ),
      ],
    );
  }

  Widget _timer(BuildContext context, StintWords w) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    return HologramCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: c.success,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  w.running,
                  style: theme.textTheme.labelSmall.copyWith(color: c.success),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(w.task1, style: theme.textTheme.heading),
          Text(w.p1 + w.sep + w.since, style: theme.textTheme.secondary),
          const SizedBox(height: 10),
          Directionality(
            textDirection: TextDirection.ltr,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                w.clock,
                style: theme.textTheme.display.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              HologramButton.primary(
                onPressed: () {},
                icon: const Icon(LucideIcons.square),
                child: Text(w.stop),
              ),
              HologramButton(
                onPressed: () => showHologramToast(
                  context,
                  const Text('Switched to Edit the walking route'),
                ),
                icon: const Icon(LucideIcons.arrowLeftRight),
                child: Text(w.switchTask),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _week(BuildContext context, StintWords w) {
    final theme = HologramTheme.of(context);
    Widget stat(String label, String value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.secondary, maxLines: 2),
        const SizedBox(height: 2),
        Text(value, style: theme.textTheme.figure, maxLines: 1),
      ],
    );
    return HologramCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 24,
            runSpacing: 12,
            children: [
              stat(w.openTasks, w.openCount),
              stat(w.hours, w.hoursValue),
            ],
          ),
          const SizedBox(height: 16),
          _WeekChart(values: _weekHours, labels: w.days, today: 4),
        ],
      ),
    );
  }

  Widget _list(BuildContext context, String title, List<Widget> rows) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _SectionHead(title),
      const SizedBox(height: 8),
      HologramCard(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        ),
      ),
    ],
  );

  Widget _plan(BuildContext context, StintWords w) {
    final c = HologramTheme.of(context).colors;
    Widget task(int i, String title, String project) => HologramListRow(
      leading: HologramCheckbox(
        value: _done.contains(i),
        semanticLabel: title,
        onChanged: (v) => setState(() => v! ? _done.add(i) : _done.remove(i)),
      ),
      title: Text(
        title,
        style: _done.contains(i)
            ? TextStyle(
                decoration: TextDecoration.lineThrough,
                color: c.inkMuted,
              )
            : null,
      ),
      subtitle: Text(project),
      trailing: i == 0
          ? Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: c.success,
                shape: BoxShape.circle,
              ),
            )
          : null,
      padding: const EdgeInsetsDirectional.fromSTEB(0, 4, 12, 4),
    );
    return _list(context, w.plan, [
      task(0, w.task1, w.p1),
      task(1, w.task2, w.p2),
      task(2, w.task3, w.p3),
      HologramListRow(
        leading: const Icon(LucideIcons.listChecks),
        title: Text(w.viewTasks),
        subtitle: Text(w.progress),
        trailing: Icon(
          Directionality.of(context) == TextDirection.rtl
              ? LucideIcons.chevronLeft
              : LucideIcons.chevronRight,
        ),
        onTap: () {},
      ),
    ]);
  }

  Widget _blocks(BuildContext context, StintWords w) =>
      _list(context, w.blocks, [
        HologramListRow(
          leading: const Icon(LucideIcons.play),
          title: Text(w.task1),
          subtitle: Text(w.p1),
          trailing: Text(w.range1),
          onTap: () {},
        ),
        HologramListRow(
          leading: const Icon(LucideIcons.clock),
          title: Text(w.task4),
          subtitle: Text(w.p2),
          trailing: Text(w.range2),
          onTap: () {},
        ),
        HologramListRow(
          leading: const Icon(LucideIcons.calendarDays),
          title: Text(w.seeTime),
          onTap: () {},
        ),
      ]);

  Widget _team(BuildContext context, StintWords w) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final status = [w.task2, w.task5, w.notTracking, w.task3];
    return _list(context, w.teamActivity, [
      for (final (i, (name, initials)) in w.people.indexed)
        HologramListRow(
          leading: _Initials(initials),
          title: Text(name),
          subtitle: Text(
            status[i],
            style: i == 2 ? TextStyle(color: c.inkFaint) : null,
          ),
          trailing: i == 2
              ? null
              : HologramChip(
                  label: Text(i == 0 ? '1:42' : (i == 1 ? '0:38' : '2:05')),
                  tone: i == 0 ? HologramTone.success : null,
                ),
        ),
    ]);
  }

  Widget _feed(BuildContext context, StintWords w) => _list(context, w.recent, [
    for (final (icon, what, ago) in w.feed)
      HologramListRow(
        leading: Icon(icon),
        title: Text(what),
        trailing: Text(ago),
      ),
  ]);
}

class _SectionHead extends StatelessWidget {
  const _SectionHead(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return Semantics(
      header: true,
      child: Text(title, style: theme.textTheme.heading),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials(this.letters);

  final String letters;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return HologramSurface(
      kind: HologramSurfaceKind.chip,
      radius: 16,
      child: SizedBox.square(
        dimension: 32,
        child: Center(
          child: Text(
            letters,
            style: theme.textTheme.labelSmall.copyWith(color: theme.colors.ink),
          ),
        ),
      ),
    );
  }
}

/// The week's hours as columns of light; today's the brightest.
class _WeekChart extends StatelessWidget {
  const _WeekChart({
    required this.values,
    required this.labels,
    required this.today,
  });

  final List<double> values;
  final List<String> labels;
  final int today;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    const top = 8.0;
    return Semantics(
      label: 'Hours by day',
      child: SizedBox(
        height: 112,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, v) in values.indexed)
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: HologramSurface(
                        kind: v == 0
                            ? HologramSurfaceKind.track
                            : HologramSurfaceKind.indicator,
                        states: {if (i == today) WidgetState.selected},
                        radius: 4,
                        child: SizedBox(
                          height: v == 0 ? 3 : 4 + 72 * (v / top),
                          width: double.infinity,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ExcludeSemantics(
                      child: Text(
                        labels[i],
                        style: theme.textTheme.caption.copyWith(
                          color: i == today ? c.light : c.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, this.sub});

  final String title;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: theme.textTheme.title),
                  ),
                  if (sub != null) Text(sub!, style: theme.textTheme.secondary),
                ],
              ),
            ),
            HologramIconButton(
              icon: const Icon(LucideIcons.search),
              semanticLabel: 'Search',
              onPressed: () {},
            ),
            HologramMenu(
              semanticLabel: 'More',
              entries: [
                _entry('New task', LucideIcons.plus),
                _entry('Start timer', LucideIcons.play),
                _entry('Settings', LucideIcons.settings),
              ],
              builder: (context, anchor) => HologramIconButton(
                icon: const Icon(LucideIcons.ellipsis),
                semanticLabel: 'More',
                onPressed: anchor.toggle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _places = [
  (LucideIcons.house, 'Today'),
  (LucideIcons.listChecks, 'Tasks'),
  (LucideIcons.clock, 'Time'),
  (LucideIcons.settings, 'Settings'),
];

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    return HologramSurface(
      kind: HologramSurfaceKind.bar,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Row(
            children: [
              for (final (i, (icon, label)) in _places.indexed)
                Expanded(
                  child: RawButton(
                    onPressed: () => onSelected(i),
                    selected: i == selected,
                    semanticSelected: i == selected,
                    semanticLabel: label,
                    builder: (context, states, _) => HologramSurface(
                      kind: HologramSurfaceKind.segment,
                      states: states,
                      radius: 12,
                      // Grows with large text.
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 54),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              icon,
                              size: 20,
                              color: i == selected ? c.ink : c.inkMuted,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              label,
                              style: theme.textTheme.labelSmall.copyWith(
                                color: i == selected ? c.ink : c.inkMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    return HologramSurface(
      kind: HologramSurfaceKind.rail,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: 10,
                  bottom: 22,
                ),
                child: Row(
                  children: [
                    Icon(LucideIcons.hourglass, color: c.light, size: 22),
                    const SizedBox(width: 10),
                    Text('Stint', style: theme.textTheme.title),
                  ],
                ),
              ),
              for (final (i, (icon, label)) in _places.indexed) ...[
                HologramListRow(
                  leading: Icon(icon),
                  title: Text(label),
                  selected: i == selected,
                  onTap: () => onSelected(i),
                ),
                const SizedBox(height: 4),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

RawMenuEntry _entry(String label, IconData icon) =>
    RawMenuEntry(label: label, leading: Icon(icon), onPressed: () {});
