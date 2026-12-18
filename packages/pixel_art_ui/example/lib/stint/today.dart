// Stint's Today screen in Pixel: a phone (bottom bar) or a desktop
// (sidebar), built on the package's parts. The bars, the section heads and
// the week chart are the example's own until the package has them (M2).
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:ui_core/ui_core.dart'
    show RawButton, RawTapTargetPadding, RawTapTargets, rawShortcutLabel;

import 'words.dart';

const _weekHours = [6.5, 7.0, 7.5, 5.0, 3.2, 0.0, 0.0];

/// The Today screen.
class TodayScreen extends StatefulWidget {
  /// Today, laid out for a desktop when [desktop].
  const TodayScreen({super.key, this.desktop = false});

  /// Whether it has the sidebar.
  final bool desktop;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final _done = <int>{2};
  int _nav = 0;

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    final w = StintWords.of(context);
    if (!widget.desktop) {
      return Column(
        children: [
          _TopBar(title: w.today),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                grid.art(6),
                grid.art(4),
                grid.art(6),
                grid.art(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _hello(context, w, big: false),
                  const PixelGapY(6),
                  _timer(context, w),
                  const PixelGapY(6),
                  _week(context, w),
                  const PixelGapY(8),
                  _plan(context, w),
                  const PixelGapY(8),
                  _blocks(context, w),
                  const PixelGapY(8),
                  _team(context, w),
                  const PixelGapY(8),
                  _feed(context, w),
                ],
              ),
            ),
          ),
          // Labels stop growing at 1.3 times, as Material's navigation bar.
          PixelTheme.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: _BottomBar(
              selected: _nav,
              onSelected: (i) => setState(() => _nav = i),
            ),
          ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: grid.art(118),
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
                      constraints: BoxConstraints(maxWidth: grid.art(568)),
                      child: Padding(
                        padding: EdgeInsets.all(grid.art(12)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _hello(context, w, big: true),
                            const PixelGapY(8),
                            _pair(_timer(context, w), _week(context, w)),
                            const PixelGapY(10),
                            _pair(_plan(context, w), _team(context, w)),
                            const PixelGapY(10),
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
      const PixelGapX(8),
      Expanded(child: b),
    ],
  );

  Widget _hello(BuildContext context, StintWords w, {required bool big}) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PixelText(
          w.date,
          style: theme.textTheme.caption.copyWith(color: c.textMuted),
        ),
        const PixelGapY(2),
        Semantics(
          header: true,
          child: PixelText(
            w.greeting,
            style: (big ? theme.textTheme.display : theme.textTheme.title)
                .copyWith(color: c.text),
          ),
        ),
      ],
    );
  }

  Widget _timer(BuildContext context, StintWords w) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    return PixelCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PixelPaint(
                size: (5, 5),
                painter: (canvas) {
                  final s = PixelShape.box(5, 5, PixelCorners.small);
                  canvas
                    ..shape(s, c.success.face)
                    ..rect(1, 1, 1, 1, c.success.light)
                    ..runs(s.outline(), c.success.edge);
                },
              ),
              const PixelGapX(3),
              Flexible(
                child: PixelText(
                  w.running,
                  style: theme.textTheme.caption.copyWith(
                    color: c.isDark ? c.success.light : c.success.shade,
                  ),
                ),
              ),
            ],
          ),
          const PixelGapY(3),
          PixelText(
            w.task1,
            style: theme.textTheme.body.copyWith(color: c.text),
          ),
          PixelText(
            w.p1 + w.sep + w.since,
            style: theme.textTheme.caption.copyWith(color: c.textMuted),
          ),
          const PixelGapY(4),
          Directionality(
            textDirection: TextDirection.ltr,
            child: PixelText(
              w.clock,
              fit: true,
              style: theme.textTheme.display.copyWith(
                color: c.isDark ? c.fill.face : c.text,
              ),
            ),
          ),
          const PixelGapY(5),
          Wrap(
            spacing: PixelGrid.of(context).art(4),
            runSpacing: PixelGrid.of(context).art(3),
            children: [
              PixelButton.primary(
                onPressed: () {},
                icon: const PixelIcon(PixelIcons.stop),
                child: Text(w.stop),
              ),
              PixelButton(
                onPressed: () {},
                icon: const PixelIcon(PixelIcons.swap),
                child: Text(w.switchTask),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _week(BuildContext context, StintWords w) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    Widget stat(String label, String value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PixelText(
          label,
          style: theme.textTheme.caption.copyWith(color: c.textMuted),
          maxLines: 2,
        ),
        const PixelGapY(1),
        PixelText(
          value,
          style: theme.textTheme.title.copyWith(color: c.text),
          maxLines: 1,
        ),
      ],
    );
    final tall =
        MediaQuery.textScalerOf(context).scale(10) >= 15 ||
        PixelTheme.of(context).textTheme.body.fontSize! >
            PixelGrid.of(context).art(14);
    return PixelCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (tall)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                stat(w.openTasks, w.openCount),
                const PixelGapY(3),
                stat(w.hours, w.hoursValue),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: stat(w.openTasks, w.openCount)),
                const PixelGapX(4),
                Expanded(child: stat(w.hours, w.hoursValue)),
              ],
            ),
          const PixelGapY(5),
          _WeekChart(values: _weekHours, labels: w.days, today: 4),
        ],
      ),
    );
  }

  Widget _list(String title, List<Widget> rows) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _SectionHead(title),
      PixelCard(
        padding: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, r) in rows.indexed) ...[
              if (i > 0) const PixelDivider(indent: 5),
              r,
            ],
          ],
        ),
      ),
    ],
  );

  Widget _plan(BuildContext context, StintWords w) {
    final c = PixelTheme.of(context).colors;
    Widget task(int i, String title, String project) => PixelListTile(
      leading: PixelCheckbox(
        value: _done.contains(i),
        semanticLabel: title,
        onChanged: (v) => setState(() => v! ? _done.add(i) : _done.remove(i)),
      ),
      title: Text(
        title,
        style: _done.contains(i)
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: Text(project),
      trailing: i == 0
          ? PixelPaint(
              size: (5, 5),
              painter: (canvas) => canvas.rect(0, 0, 5, 5, c.success.face),
            )
          : null,
    );
    return _list(w.plan, [
      task(0, w.task1, w.p1),
      task(1, w.task2, w.p2),
      task(2, w.task3, w.p3),
      PixelListTile(
        leading: const PixelIcon(PixelIcons.tasks),
        title: Text(w.viewTasks),
        subtitle: Text(w.progress),
        trailing: const PixelIcon(PixelIcons.chevronEnd),
        onTap: () {},
      ),
    ]);
  }

  Widget _blocks(BuildContext context, StintWords w) {
    final c = PixelTheme.of(context).colors;
    Widget cap(PixelRamp r) => PixelPaint(
      size: (8, 8),
      painter: (canvas) {
        final s = PixelShape.box(8, 8, PixelCorners.small);
        canvas
          ..shape(s, r.face)
          ..runs(s.outline(), r.edge);
      },
    );
    return _list(w.blocks, [
      PixelListTile(
        leading: cap(c.fill),
        title: Text(w.task1),
        subtitle: Text(w.range1 + w.sep + w.p1),
      ),
      PixelListTile(
        leading: cap(c.info),
        title: Text(w.task4),
        subtitle: Text(w.range2 + w.sep + w.p3),
      ),
      PixelListTile(
        leading: const PixelIcon(PixelIcons.clock),
        title: Text(w.seeTime),
        trailing: const PixelIcon(PixelIcons.chevronEnd),
        onTap: () {},
      ),
    ]);
  }

  Widget _team(BuildContext context, StintWords w) {
    final subs = [w.task1, w.task2, w.notTracking, w.task5];
    return _list(w.teamActivity, [
      for (final (i, (name, initials)) in w.people.indexed)
        PixelListTile(
          leading: PixelAvatar(
            initials: initials,
            tone: i,
            semanticLabel: name,
          ),
          title: Text(name),
          subtitle: Text(subs[i]),
        ),
    ]);
  }

  Widget _feed(BuildContext context, StintWords w) => _list(w.recent, [
    for (final (icon, what, ago) in w.feed)
      PixelListTile(
        leading: PixelIcon(icon),
        title: Text(what),
        subtitle: Text(ago),
      ),
  ]);
}

class _SectionHead extends StatelessWidget {
  const _SectionHead(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final accent = c.linkText;
    return Padding(
      padding: EdgeInsets.only(bottom: PixelGrid.of(context).art(3)),
      child: Row(
        children: [
          PixelPaint(
            size: (3, 3),
            painter: (canvas) => canvas
              ..rect(1, 0, 1, 3, accent)
              ..rect(0, 1, 3, 1, accent),
          ),
          const PixelGapX(3),
          Expanded(
            child: Semantics(
              header: true,
              child: PixelText(
                title,
                style: theme.textTheme.label.copyWith(color: c.text),
                maxLines: 1,
              ),
            ),
          ),
        ],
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
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final words = sub;
    return PixelPaint(
      painter: (canvas) {
        canvas
          ..rect(
            0,
            0,
            canvas.width,
            canvas.height,
            c.isDark ? c.surface.band : c.surface.face,
          )
          ..rect(0, canvas.height - 1, canvas.width, 1, c.edge);
        if (theme.effects.bevels) {
          canvas.rect(
            0,
            canvas.height - 2,
            canvas.width,
            1,
            c.isDark ? c.surface.face : c.surface.shade,
          );
        }
      },
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            PixelGrid.of(context).art(6),
            PixelGrid.of(context).art(3),
            PixelGrid.of(context).art(4),
            PixelGrid.of(context).art(4),
          ),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Semantics(
                      header: true,
                      child: PixelText(
                        title,
                        style: theme.textTheme.title.copyWith(color: c.text),
                        maxLines: 1,
                      ),
                    ),
                    if (words != null) ...[
                      const PixelGapX(6),
                      Flexible(
                        child: PixelText(
                          words,
                          style: theme.textTheme.caption.copyWith(
                            color: c.textMuted,
                          ),
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              PixelIconButton(
                icon: const PixelIcon(PixelIcons.command),
                semanticLabel: StintWords.of(context).commands,
                flat: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}

List<(PixelIconData, String)> _items(StintWords w) => [
  (PixelIcons.home, w.today),
  (PixelIcons.tasks, w.tasks),
  (PixelIcons.clock, w.time),
  (PixelIcons.settings, w.settings),
];

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.selected, required this.onSelected});
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final items = _items(StintWords.of(context));
    // Every label while all fit; otherwise the chosen one's, as Material's
    // onlyShowSelected.
    final roomy =
        PixelTheme.of(context).textTheme.caption.fontSize! <= grid.art(10) &&
        Directionality.of(context) == TextDirection.ltr;
    return PixelPaint(
      painter: (canvas) {
        canvas
          ..rect(
            0,
            0,
            canvas.width,
            canvas.height,
            c.isDark ? c.surface.band : c.surface.face,
          )
          ..rect(0, 0, canvas.width, 1, c.edge);
        if (theme.effects.bevels) {
          canvas.rect(
            0,
            1,
            canvas.width,
            1,
            c.isDark ? c.surface.face : c.surface.light,
          );
        }
      },
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            grid.art(3),
            grid.art(3),
            grid.art(3),
            grid.art(4),
          ),
          child: Row(
            children: [
              for (final (i, (icon, label)) in items.indexed)
                Expanded(
                  child: _NavItem(
                    icon: icon,
                    label: label,
                    selected: i == selected,
                    showLabel: roomy || i == selected,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.showLabel,
    required this.onTap,
  });
  final PixelIconData icon;
  final String label;
  final bool selected, showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onTap,
      selected: selected,
      semanticLabel: label,
      // An icon alone (its label hidden at a large text size) still stands
      // as high as a finger's reach.
      builder: (context, states, _) => RawTapTargetPadding(
        minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
        child: PixelFocusMark(
          shown: states.contains(WidgetState.focused),
          child: PixelPaint(
            painter: (canvas) {
              if (!selected) return;
              final s = PixelShape.box(
                canvas.width - 2,
                canvas.height,
                PixelCorners.medium,
              );
              canvas.shape(s, c.isDark ? c.key.face : c.surface.light, dx: 1);
              if (theme.effects.bevels) {
                final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
                canvas
                  ..runs(
                    light,
                    c.isDark ? c.key.light : const Color(0xFFFFFFFF),
                    dx: 1,
                  )
                  ..runs(shade, c.isDark ? c.key.shade : c.well.band, dx: 1);
              }
              canvas.runs(s.outline(), c.well.edge, dx: 1);
            },
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: PixelGrid.of(context).art(2),
              ),
              child: ExcludeSemantics(
                child: Column(
                  children: [
                    PixelIcon(icon, color: selected ? c.linkText : c.textMuted),
                    if (showLabel) ...[
                      const PixelGapY(1),
                      PixelText(
                        label,
                        style: theme.textTheme.caption.copyWith(
                          color: selected ? c.text : c.textMuted,
                        ),
                        maxLines: 1,
                      ),
                    ],
                  ],
                ),
              ),
            ),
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
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final w = StintWords.of(context);
    return PixelPaint(
      painter: (canvas) {
        canvas
          ..rect(
            0,
            0,
            canvas.width,
            canvas.height,
            c.isDark ? c.surface.band : c.surface.face,
          )
          ..rect(
            canvas.rtl ? 0 : canvas.width - 1,
            0,
            1,
            canvas.height,
            c.edge,
          );
        if (theme.effects.bevels) {
          canvas.rect(
            canvas.rtl ? 1 : canvas.width - 2,
            0,
            1,
            canvas.height,
            c.isDark ? c.surface.face : c.surface.shade,
          );
        }
      },
      child: Padding(
        padding: EdgeInsets.all(grid.art(6)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                PixelPaint(
                  size: (16, 16),
                  painter: (canvas) {
                    final s = PixelShape.box(16, 16, PixelCorners.large);
                    canvas.shape(s, c.fill.face);
                    if (theme.effects.bevels) {
                      final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
                      canvas
                        ..runs(light, c.fill.light)
                        ..runs(shade, c.fill.shade);
                    }
                    canvas.runs(s.outline(), c.fill.edge);
                  },
                  child: Center(
                    child: PixelIcon(PixelIcons.clock, color: c.fill.onFace),
                  ),
                ),
                const PixelGapX(4),
                PixelText(
                  'Stint',
                  style: theme.textTheme.title.copyWith(color: c.text),
                  maxLines: 1,
                ),
              ],
            ),
            const PixelGapY(8),
            PixelText(
              w.team,
              style: theme.textTheme.caption.copyWith(color: c.textMuted),
              maxLines: 1,
            ),
            const PixelGapY(3),
            for (final (i, (icon, label)) in _items(w).indexed) ...[
              PixelListTile(
                leading: PixelIcon(
                  icon,
                  color: i == selected ? null : c.textMuted,
                ),
                title: Text(label),
                selected: i == selected,
                onTap: () => onSelected(i),
              ),
              const PixelGapY(1),
            ],
            const Spacer(),
            PixelListTile(
              leading: const PixelIcon(PixelIcons.command),
              title: Text(w.commands, maxLines: 1),
              // The key's hint while the row has room for it (not at large
              // text sizes, where the words take the row).
              trailing:
                  theme.textTheme.body.fontSize! <=
                      PixelGrid.of(context).art(10)
                  ? Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(_commandsShortcut(context)),
                    )
                  : null,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}

// The command palette's keys as the platform writes them, as Material's
// menus do: ⌘ K on macOS and iOS, Ctrl+K elsewhere.
String _commandsShortcut(BuildContext context) {
  final apple = switch (defaultTargetPlatform) {
    TargetPlatform.macOS || TargetPlatform.iOS => true,
    _ => false,
  };
  return rawShortcutLabel(
    context,
    SingleActivator(LogicalKeyboardKey.keyK, meta: apple, control: !apple),
  );
}

/// The week's hours as stepped bars; today's in the fill colour.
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
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    const max = 8.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PixelPaint(
          minSize: (40, 40),
          painter: (canvas) {
            final n = values.length;
            final h = canvas.height - 1;
            for (var q = 1; q <= 3; q++) {
              canvas.dots(
                0,
                h - (h * q / 4).round(),
                canvas.width,
                c.textFaint,
                step: 3,
              );
            }
            canvas.rect(0, h, canvas.width, 1, c.textMuted);
            final slot = canvas.width ~/ n;
            final bw = (slot * 0.5).floor().clamp(4, 14);
            for (var i = 0; i < n; i++) {
              final bh = (h * (values[i] / max).clamp(0.0, 1.0)).round();
              if (bh <= 0) continue;
              final x0 = i * slot + (slot - bw) ~/ 2;
              final x = canvas.rtl ? canvas.width - x0 - bw : x0;
              final r = i == today ? c.fill : c.key;
              final s = PixelShape.box(bw, bh, PixelCorners.small);
              canvas.shape(s, r.face, dx: x, dy: h - bh);
              if (theme.effects.bevels) {
                final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
                canvas
                  ..runs(light, r.light, dx: x, dy: h - bh)
                  ..runs(shade, r.shade, dx: x, dy: h - bh);
              }
              canvas.runs(s.outline(), r.edge, dx: x, dy: h - bh);
            }
          },
        ),
        const PixelGapY(2),
        Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: PixelText(
                  labels[i],
                  style: theme.textTheme.caption.copyWith(
                    color: i == today ? c.text : c.textMuted,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
