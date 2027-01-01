part of '../stint_ant_design.dart';

extension _Time on _WorkspaceState {
  /// The week: what it comes to and its days, or everybody's report.
  Widget time() {
    final phone = context.isPhone;
    Widget tabs({Widget? extra}) => AntTabs(
      semanticLabel: w.time,
      selectedIndex: c.timeView.index,
      onChanged: (i) => c.showTime(TimeView.values[i]),
      extra: extra,
      tabs: [
        for (final view in TimeView.values) AntTab(label: w.timeView(view)),
      ],
    );
    return _Page(
      bar: _barOf(
        context,
        title: w.time,
        acts: [kit.signButton(context, StudioSign.add, w.addEntry, addTime)],
      ),
      under: ColoredBox(color: context.colors.container, child: tabs()),
      head: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          _Head(
            title: w.time,
            acts: [
              kit.button(
                context,
                w.addEntry,
                addTime,
                act: StudioAct.main,
                sign: kit.sign(StudioSign.add),
              ),
            ],
          ),
          tabs(extra: largeText(context) ? null : const _WeekSwitch()),
        ],
      ),
      body: WhenReady(
        this,
        timed: true,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 760;
            const week = _WeekSheet(), days = _EntryDays();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: phone ? 12 : 24,
              children: [
                if (phone || largeText(context))
                  const Center(child: _WeekSwitch()),
                switch (c.timeView) {
                  TimeView.report => WeekReport(c.week, wide: wide),
                  TimeView.timesheet when wide => kit.beside(
                    week,
                    days,
                    shares: (11, 13),
                  ),
                  TimeView.timesheet => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: phone ? 12 : 24,
                    children: const [week, days],
                  ),
                },
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The week in view, between the ways to the one before and the one after; from
/// another week a press on it leads back to this one.
class _WeekSwitch extends StatelessWidget {
  const _WeekSwitch();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, week = c.week;
    final away = mondayOf(studyToday).difference(week).inDays ~/ 7;
    Widget turn(AntIconData icon, String label, int by) => AntButton.icon(
      icon: AntIcon(icon),
      semanticLabel: label,
      onPressed: () => c.shiftWeek(by),
    );
    void back() => c.shiftWeek(away);
    if (context.isPhone || largeText(context)) {
      final kit = context.kit;
      final name = Text(
        w.weekRange(week),
        textAlign: TextAlign.center,
        style: kit.text(context).name,
      );
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          _Tool(
            AntIcons.leftOutlined,
            label: w.previousWeek,
            onPressed: () => c.shiftWeek(-1),
          ),
          Flexible(
            child: away == 0
                ? name
                : kit.press(
                    context,
                    label: w.weekRange(week),
                    onPressed: back,
                    child: name,
                  ),
          ),
          _Tool(
            AntIcons.rightOutlined,
            label: w.nextWeek,
            onPressed: () => c.shiftWeek(1),
          ),
        ],
      );
    }
    final name = Text(w.weekRange(week), maxLines: 1);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        turn(AntIcons.leftOutlined, w.previousWeek, -1),
        away == 0
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: name,
              )
            : AntButton(type: AntButtonType.text, onPressed: back, child: name),
        turn(AntIcons.rightOutlined, w.nextWeek, 1),
      ],
    );
  }
}

/// The week's hours against its target, and each day's under it.
class _WeekSheet extends StatelessWidget {
  const _WeekSheet();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, week = c.week;
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    final share = target == 0 ? 0.0 : (total / target).clamp(0.0, 1.0);
    final phone = context.isPhone;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: phone ? 12 : 24,
      children: [
        _Card(
          child: Row(
            spacing: phone ? 20 : 24,
            children: [
              AntProgress.dashboard(
                value: share,
                dimension: phone ? 96 : 120,
                semanticLabel: w.ofTarget(total, target),
                info: Text(w.percent(target == 0 ? 0 : total / target)),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    AntStatistic(title: w.weekTotal, value: w.duration(total)),
                    Facts([
                      '${w.weekTarget} ${w.duration(target)}',
                      w.toTarget(total, target),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
        _Card(
          title: w.logged,
          child: _Bars(
            label: w.logged,
            names: [
              for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i)),
            ],
            minutes: c.dailyMinutes(week),
          ),
        ),
      ],
    );
  }
}

/// The hours of a few days, a column for each.
class _Bars extends StatelessWidget {
  const _Bars({
    required this.label,
    required this.names,
    required this.minutes,
    this.height = 220,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final double height;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return AntBarChart(
      semanticLabel: label,
      semanticSummary: [
        for (final (i, name) in names.indexed)
          '$name ${w.duration(minutes[i])}',
      ].join(w.listSeparator),
      height: height,
      showValues: true,
      categories: names,
      valueFormat: AntChartValueFormat.custom(
        (hours, _, _) => w.duration((hours * 60).round()),
      ),
      series: [
        AntChartSeries(
          label: label,
          points: [
            for (final (i, minutes) in minutes.indexed)
              AntChartPoint(i.toDouble(), minutes / 60),
          ],
        ),
      ],
    );
  }
}

/// The week's entries, each day with its hours, its lines unfolding under it.
class _EntryDays extends StatelessWidget {
  const _EntryDays();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, kit = context.kit;
    final text = kit.text(context), week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) return kit.empty(context, title: w.noEntries);
    String hours(DateTime day) =>
        w.duration(c.dailyMinutes(week)[day.weekday - 1]);
    final days = AntCollapse<DateTime>(
      expanded: c.openDays(week, all: !context.isPhone),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      style: AntStyle(
        // A phone's days are in a card, which has the line round them.
        side: context.isPhone
            ? const WidgetStatePropertyAll(BorderSide.none)
            : null,
        // The days' own grey, on white rather than on the grey of the page.
        backgroundColor: WidgetStatePropertyAll(
          context.isPhone
              ? context.colors.container
              : Color.alphaBlend(
                  context.colors.fillQuaternary,
                  context.colors.container,
                ),
        ),
      ),
      panels: [
        for (final day in c.daysWorked(week))
          AntCollapsePanel(
            value: day,
            title: Text(
              [
                w.dayHeading(day),
                // A phone's title ends with its arrow.
                if (context.isPhone) hours(day),
              ].join(w.dot),
              style: context.isPhone ? text.row : null,
            ),
            extra: context.isPhone ? null : Text(hours(day), style: text.small),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: context.isPhone ? 12 : 16,
              children: [
                for (final entry in entries.where((e) => e.date == day))
                  MergeSemantics(
                    child: Row(
                      // Its words stand under those of the day.
                      spacing: context.isPhone ? 12 : 8,
                      children: [
                        kit.projectMark(context, entry.project, small: true),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(w.text(entry.note), style: text.row),
                              Facts([
                                w.timeRange(entry),
                                c.projectName(entry.project),
                              ]),
                            ],
                          ),
                        ),
                        Text(
                          w.duration(entry.end - entry.start),
                          style: text.small,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
    return context.isPhone
        ? AntCard(
            style: const AntStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.zero),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(context.look.corners.lg),
              child: days,
            ),
          )
        : days;
  }
}
