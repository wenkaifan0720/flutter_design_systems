part of '../stint_civic.dart';

extension _Time on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    return _Page(
      title: w.time,
      acts: [
        ?searchAct,
        if (context.isPhone)
          _Sign(LucideIcons.plus, label: w.addEntry, onPressed: addTime)
        else
          kit.button(
            context,
            w.addEntry,
            addTime,
            sign: kit.sign(StudioSign.add),
          ),
      ],
      under: _Tabs(
        open: view.index,
        onChanged: (i) => c.showTime(TimeView.values[i]),
        tabs: [
          for (final view in TimeView.values) (w.timeView(view), null, null),
        ],
      ),
      body: WhenReady(
        this,
        timed: true,
        builder: (_) => LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 760;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CivicSpacing.s16,
              children: [
                const _WeekLine(),
                switch (view) {
                  TimeView.report => WeekReport(c.week, wide: wide),
                  TimeView.timesheet => const _Columns(
                    [_WeekCard()],
                    [_EntryDays()],
                    shares: (5, 7),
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

/// The week in view, and the ways to the one before and the one after.
class _WeekLine extends StatelessWidget {
  const _WeekLine();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    return Row(
      children: [
        Expanded(child: _Heading(w.weekRange(c.week))),
        for (final (icon, label, by) in [
          (LucideIcons.chevronLeftDir, w.previousWeek, -1),
          (LucideIcons.chevronRightDir, w.nextWeek, 1),
        ])
          if (by < 0)
            _Sign(icon, label: label, onPressed: () => c.shiftWeek(by))
          else
            _AtEnd(
              child: _Sign(
                icon,
                label: label,
                onPressed: () => c.shiftWeek(by),
              ),
            ),
      ],
    );
  }
}

/// The week's hours in large figures, how far they are to the week's target,
/// and each day's.
class _WeekCard extends StatelessWidget {
  const _WeekCard();

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context);
    final c = context.crew.c, w = c.words, week = c.week;
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(w.weekTotal, style: text.heading),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    w.duration(total),
                    style: context.civicText.headingXL,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: CivicSpacing.s4),
          Facts([
            '${w.weekTarget} ${w.duration(target)}',
            w.toTarget(total, target),
          ]),
          const SizedBox(height: CivicSpacing.s32),
          _Days(
            label: w.logged,
            height: 220,
            names: [
              for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i)),
            ],
            minutes: c.dailyMinutes(week),
            today: week == mondayOf(studyToday) ? studyToday.weekday - 1 : -1,
          ),
        ],
      ),
    );
  }
}

/// The week's entries, a section for each day, to be opened and shut.
class _EntryDays extends StatelessWidget {
  const _EntryDays();

  @override
  Widget build(BuildContext context) {
    final kit = context.kit;
    final c = context.crew.c, w = c.words, week = c.week;
    final entries = c.entriesFor(week), daily = c.dailyMinutes(week);
    if (entries.isEmpty) {
      return kit.empty(context, title: w.noEntries, sign: StudioSign.time);
    }
    final open = c.openDays(week, all: !context.isPhone);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CivicSpacing.s16,
      children: [
        for (final day in c.daysWorked(week))
          _Card(
            rows: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DayLine(
                  w.dayHeading(day),
                  hours: w.duration(daily[day.weekday - 1]),
                  open: open.contains(day),
                  onPressed: () => c.unfoldDays(week, {
                    for (final one in open)
                      if (one != day) one,
                    if (!open.contains(day)) day,
                  }),
                ),
                if (open.contains(day))
                  for (final entry in entries.where((e) => e.date == day)) ...[
                    const _Rule(),
                    _EntryLine(entry),
                  ],
              ],
            ),
          ),
      ],
    );
  }
}

/// A day, its hours, and whether its entries show.
class _DayLine extends StatelessWidget {
  const _DayLine(
    this.name, {
    required this.hours,
    required this.open,
    required this.onPressed,
  });

  final String name, hours;
  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context);
    return _PressRow(
      label: '$name${context.words.listSeparator}$hours',
      expanded: open,
      onPressed: onPressed,
      child: Row(
        spacing: CivicSpacing.s12,
        children: [
          Expanded(
            // Enlarged, the hours stand under the day.
            child: RawBesideOrUnder(
              spacing: CivicSpacing.s12,
              end: Text(hours, style: text.title),
              child: Text(name, style: text.title),
            ),
          ),
          Icon(
            open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
            size: 20,
            color: context.civicTheme.action,
          ),
        ],
      ),
    );
  }
}

class _EntryLine extends StatelessWidget {
  const _EntryLine(this.entry);

  final TimeEntry entry;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context), c = context.crew.c, w = c.words;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: _inset(context),
        vertical: CivicSpacing.s12,
      ),
      child: MergeSemantics(
        child: Row(
          spacing: CivicSpacing.s12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CivicSpacing.s4,
                children: [
                  Text(w.text(entry.note), style: text.row),
                  Facts([c.projectName(entry.project), w.timeRange(entry)]),
                ],
              ),
            ),
            Text(w.duration(entry.end - entry.start), style: text.reading),
          ],
        ),
      ),
    );
  }
}

/// A line for each teammate and a column for each project, and the sums.
class _HoursTable extends StatefulWidget {
  const _HoursTable({required this.projects, required this.rows});

  final List<String> projects;
  final List<(String, List<int>)> rows;

  @override
  State<_HoursTable> createState() => _HoursTableState();
}

class _HoursTableState extends State<_HoursTable> {
  late RawDataTableController<(String, List<int>)> table;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    table = _tableOf();
  }

  @override
  void didUpdateWidget(_HoursTable old) {
    super.didUpdateWidget(old);
    table.dispose();
    table = _tableOf();
  }

  @override
  void dispose() {
    table.dispose();
    super.dispose();
  }

  RawDataTableController<(String, List<int>)> _tableOf() {
    final c = context.crew.c, w = c.words;
    return RawDataTableController(
      rows: [
        for (final (who, minutes) in widget.rows)
          (c.personName(who), [...minutes, _sum(minutes)]),
        (
          w.everybody,
          [
            for (var i = 0; i < widget.projects.length; i++)
              _sum([for (final (_, minutes) in widget.rows) minutes[i]]),
            _sum([for (final (_, minutes) in widget.rows) _sum(minutes)]),
          ],
        ),
      ],
      rowKey: (row) => row.$1,
      columns: [
        RawDataColumn(id: 'name', label: w.name),
        for (final (i, project) in widget.projects.indexed)
          RawDataColumn(id: '$i', label: c.projectName(project), numeric: true),
        RawDataColumn(
          id: '${widget.projects.length}',
          label: w.total,
          numeric: true,
        ),
      ],
    );
  }

  static int _sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);

  @override
  Widget build(BuildContext context) {
    final w = context.words, text = context.kit.text(context);
    return _Card(
      child: CivicTable<(String, List<int>)>(
        controller: table,
        cellBuilder: (context, row, column) {
          final strong =
              row.$1 == w.everybody || column.id == '${widget.projects.length}';
          return Text(
            column.id == 'name'
                ? row.$1
                : switch (row.$2[int.parse(column.id)]) {
                    0 => '–',
                    final minutes => w.duration(minutes),
                  },
            style: strong ? text.heading : text.reading,
          );
        },
      ),
    );
  }
}
