part of '../stint_frosted.dart';

extension _Timesheet on _WorkspaceState {
  Widget weekHeader() {
    final range = w.weekRange(c.week),
        compact = w.weekRange(c.week, compact: true);
    Widget arrow(bool previous) => _IconAct(
      icon: previous ? LucideIcons.chevronLeftDir : LucideIcons.chevronRightDir,
      label: previous ? w.previousWeek : w.nextWeek,
      act: () => c.shiftWeek(previous ? -1 : 1),
    );
    return Row(
      spacing: 4,
      children: [
        arrow(true),
        Expanded(
          child: Semantics(
            label: range,
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (ctx, b) {
                  final style = glass.textTheme.titleLarge;
                  final measured = TextPainter.computeWidth(
                    text: TextSpan(text: range, style: style),
                    textDirection: Directionality.of(ctx),
                    textScaler: MediaQuery.textScalerOf(ctx),
                  );
                  return Text(
                    measured <= b.maxWidth
                        ? range
                        : compact.replaceFirst(' – ', ' –\n'),
                    textAlign: TextAlign.center,
                    style: style,
                  );
                },
              ),
            ),
          ),
        ),
        arrow(false),
      ],
    );
  }

  Widget time() {
    final view = c.timeView;
    return page(
      w.time,
      WhenReady(
        this,
        timed: true,
        builder: (_) => LayoutBuilder(
          builder: (_, box) {
            final wide = box.maxWidth >= 740;
            final tabs = FrostedTabBar(
              semanticLabel: w.time,
              selectedIndex: view.index,
              expand: !wide,
              onChanged: (i) => c.showTime(TimeView.values[i]),
              tabs: [for (final v in TimeView.values) Text(w.timeView(v))],
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                if (wide)
                  Row(
                    spacing: 16,
                    children: [
                      Expanded(child: tabs),
                      SizedBox(width: 320, child: weekHeader()),
                    ],
                  )
                else ...[
                  tabs,
                  weekHeader(),
                ],
                switch (view) {
                  TimeView.timesheet => _sides(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 16,
                      children: [_targetCard(), _daysCard()],
                    ),
                    _entryDays(wide: wide),
                    wide: wide,
                    flex: (5, 6),
                  ),
                  TimeView.report => WeekReport(c.week, wide: wide),
                },
              ],
            );
          },
        ),
      ),
      actions: [
        ?searchAct,
        if (context.isPhone)
          _IconAct(icon: LucideIcons.plus, label: w.addEntry, act: addTime)
        else
          FrostedButton.glass(
            icon: const Icon(LucideIcons.plus),
            onPressed: addTime,
            child: Text(w.addEntry),
          ),
      ],
    );
  }

  /// [leading] and [trailing] side by side where the page is [wide], else one
  /// under the other.
  Widget _sides(
    Widget leading,
    Widget trailing, {
    required bool wide,
    (int, int) flex = (1, 1),
  }) => wide
      ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            Expanded(flex: flex.$1, child: leading),
            Expanded(flex: flex.$2, child: trailing),
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [leading, trailing],
        );

  /// The week against its target.
  Widget _targetCard() {
    final total = c.totalMinutes(c.week), target = c.settings.weekTarget;
    final (:hours, scale: full) = c.weekProgress;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final gauge = FrostedGauge(
      value: hours,
      max: full,
      label: w.weekTotal,
      valueFormat: w.hoursFormat,
      semanticValue: w.ofTarget(total, target),
      size: 156 * scale.clamp(1, 1.6),
    );
    final goal = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(w.weekTarget, style: glass.textTheme.labelMedium),
        Text(w.duration(target), style: glass.textTheme.titleLarge),
        Text(
          w.toTarget(total, target),
          textAlign: TextAlign.start,
          style: glass.textTheme.bodyMedium,
        ),
      ],
    );
    return FrostedCard.hero(
      hue: glass.hue(1),
      child: scale > 1.4
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Center(child: gauge),
                goal,
              ],
            )
          : Row(
              spacing: 24,
              children: [
                gauge,
                Expanded(child: goal),
              ],
            ),
    );
  }

  /// The hours of each day.
  Widget _daysCard() => _Section(
    title: w.hoursByDay,
    child: Padding(
      padding: const EdgeInsets.only(top: 6),
      child: _DayBars(
        minutes: c.dailyMinutes(c.week),
        days: [for (var i = 0; i < 7; i++) addDays(c.week, i)],
      ),
    ),
  );

  /// The week's entries, a section for each day with its total.
  Widget _entryDays({required bool wide}) {
    final week = c.week, entries = c.entriesFor(week);
    // FrostedEmptyState is a glass face of its own: one face, not one set in
    // a card.
    if (entries.isEmpty) return FrostedEmptyState(title: Text(w.noEntries));
    return FrostedCard(
      child: FrostedAccordion<DateTime>(
        expanded: c.openDays(week, all: wide),
        onExpansionChanged: (days) => c.unfoldDays(week, days),
        children: [
          for (final day in c.daysWorked(week))
            FrostedDisclosure(
              value: day,
              title: Text(w.dayHeading(day)),
              meta: Text(w.duration(c.dailyMinutes(week)[day.weekday - 1])),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final e in entries.where((e) => e.date == day))
                    _EntryRow(
                      leading: projectMark(e.project),
                      title: w.text(e.note),
                      facts:
                          '${w.timeRange(e)}${w.dot}${c.projectName(e.project)}',
                      length: w.duration(e.end - e.start),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// An entry of the time sheet, its length at the row's end, or under its words
/// in large type.
class _EntryRow extends StatelessWidget {
  const _EntryRow({
    required this.leading,
    required this.title,
    required this.facts,
    required this.length,
  });
  final Widget leading;
  final String title, facts, length;

  @override
  Widget build(BuildContext context) {
    final folds = MediaQuery.textScalerOf(context).scale(1) >= 1.6;
    return FrostedListTile(
      leading: leading,
      title: Text(title),
      titleLines: 8,
      meta: Text([facts, if (folds) length].join('\n'), maxLines: 5),
      trailing: folds ? null : Text(length, style: context.type.bodyMedium),
    );
  }
}

class _Entry extends StatefulWidget {
  const _Entry(this.c);
  final StintController c;
  @override
  State<_Entry> createState() => _EntryState();
}

class _EntryState extends State<_Entry> {
  late final draft = EntryDraft(
    widget.c.week == mondayOf(studyToday) ? studyToday : widget.c.week,
  );
  @override
  void dispose() {
    draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (ctx, _) {
      final w = widget.c.words,
          errors = draft.submitted ? draft.errors(w) : const <String, String>{};
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          _KeyInField(
            child: FrostedDateTimePicker(
              labelText: w.starts,
              value: draft.startsAt,
              firstDate: DateTime(2020),
              lastDate: DateTime(2040, 12, 31),
              currentDate: studyToday,
              errorText: errors['start'],
              onChanged: draft.setStart,
            ),
          ),
          FrostedFormField(
            errorText: errors['end'],
            mergeSemantics: false,
            child: FrostedCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _TimeRow(
                label: w.ends,
                minute: draft.end,
                words: w,
                changed: (v) => draft.update(() => draft.end = v),
              ),
            ),
          ),
          FrostedSelect(
            labelText: w.project,
            value: draft.project,
            errorText: errors['project'],
            options: [
              for (final p in widget.c.projects)
                FrostedSelectOption(p.id, Text(w.text(p.name))),
            ],
            onChanged: (v) => draft.update(() => draft.project = v),
          ),
          Semantics(
            container: true,
            child: FrostedTextArea(
              labelText: w.note,
              hintText: w.noteHint,
              errorText: errors['note'],
              minLines: 2,
              maxLines: 5,
              onChanged: (v) => draft.update(() => draft.note = v),
            ),
          ),
          _Ways(
            other: (w.cancel, () => Navigator.pop(ctx)),
            main: (
              w.addEntry,
              () {
                if (widget.c.addEntry(draft)) Navigator.pop(ctx, true);
              },
            ),
          ),
        ],
      );
    },
  );
}

/// The days of a week as pills on one line, each with its hours over it and
/// its name under it. Today's is the strongest, a day without work a dot.
class _DayBars extends StatelessWidget {
  const _DayBars({required this.minutes, required this.days});

  /// Monday first.
  final List<int> minutes;
  final List<DateTime> days;

  static const double _width = 24, _height = 116;

  @override
  Widget build(BuildContext context) {
    final w = context.words, t = context.frostedTheme;
    final motion = FrostedMotion.of(context), hue = t.hue(1);
    final most = math.max(60, minutes.fold(0, math.max));
    final quiet = context.type.labelSmall.tabular;
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: [
        w.logged,
        for (final (i, day) in days.indexed)
          '${w.weekday(day)} ${w.duration(minutes[i])}',
      ].join(w.listSeparator),
      child: LayoutBuilder(
        builder: (context, box) {
          final scale = MediaQuery.textScalerOf(context).scale(1);
          // Enlarged, or in a narrow pane, a day has room for its letter.
          final wide = box.maxWidth / 7, room = wide / scale;
          // Its hours in words, as figures, or none: what stands whole over
          // every bar.
          bool fits(String Function(int minutes) written) =>
              widestOf(
                context,
                [for (final day in minutes) written(day)],
                quiet,
                least: 0,
                gap: 2,
              ) <=
              wide;
          final written = [w.duration, w.hours].where(fits).firstOrNull;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, day) in days.indexed)
                Expanded(
                  child: Column(
                    children: [
                      if (written != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            minutes[i] == 0 ? '' : written(minutes[i]),
                            maxLines: 1,
                            softWrap: false,
                            style: quiet,
                          ),
                        ),
                      AnimatedContainer(
                        duration: motion.slow,
                        curve: motion.curve,
                        width: minutes[i] == 0 ? 6 : _width,
                        height: minutes[i] == 0
                            ? 6
                            : math.max(_width, _height * minutes[i] / most),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(_width / 2),
                          color: minutes[i] == 0
                              ? t.colorScheme.textTertiary.withValues(alpha: .4)
                              : Color.lerp(
                                  hue.a,
                                  hue.foreground,
                                  day == studyToday ? .72 : .38,
                                ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        room >= 34 ? w.weekdayShort(day) : w.weekdayNarrow(day),
                        maxLines: 1,
                        softWrap: false,
                        style: day == studyToday
                            ? context.type.labelMedium.copyWith(
                                color: t.colorScheme.textPrimary,
                                fontWeight: FontWeight.w700,
                              )
                            : context.type.labelMedium,
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// A field whose own key is smaller than the field: it has room round it there.
class _KeyInField extends StatelessWidget {
  const _KeyInField({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.frostedTheme, components = theme.components;
    return FrostedTheme(
      data: theme.copyWith(
        components: components.copyWith(
          iconButton: const FrostedStyle(
            minimumSize: WidgetStatePropertyAll(Size.square(32)),
          ).merge(components.iconButton),
        ),
      ),
      child: child,
    );
  }
}
