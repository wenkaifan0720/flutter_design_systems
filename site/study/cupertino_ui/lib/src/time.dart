part of '../stint_cupertino.dart';

class _WeekChart extends StatelessWidget {
  const _WeekChart(this.c, this.week);
  final StintController c;
  final DateTime week;
  @override
  Widget build(BuildContext context) {
    final w = c.words, totals = c.dailyMinutes(week);
    final max = totals.fold(1, (a, b) => a > b ? a : b);
    final label = CupertinoTheme.of(context).textTheme.tabLabelTextStyle;
    final figure = label.copyWith(
      color: CupertinoColors.label.resolveFrom(context),
    );
    return LayoutBuilder(
      builder: (context, box) {
        // One form for the week: each day's hours in full where every one
        // fits over its bar, else all as h:mm under a caption naming them.
        final readings = WeekReadings.fit(
          context,
          words: w,
          minutes: totals,
          style: figure,
          slot: box.maxWidth / totals.length - 2,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            if (readings.compact)
              ExcludeSemantics(child: Text(w.logged, style: label)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (i, total) in totals.indexed)
                  Expanded(
                    child: Semantics(
                      label: w.shortDate(addDays(week, i)),
                      value: w.duration(total),
                      child: ExcludeSemantics(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              readings.labels[i],
                              textAlign: TextAlign.center,
                              style: figure,
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                              height: 52,
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: Container(
                                  height: total == 0 ? 1 : 52 * total / max,
                                  width: 16,
                                  decoration: BoxDecoration(
                                    color: total == 0
                                        ? CupertinoColors.systemGrey4
                                              .resolveFrom(context)
                                        : CupertinoTheme.of(context)
                                              .primaryColor,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              w.weekdayShort(addDays(week, i)),
                              style: label,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

Future<DateTime?> _pick(
  BuildContext context,
  StintWords w,
  DateTime initial, {
  CupertinoDatePickerMode mode = CupertinoDatePickerMode.date,
}) {
  var value = initial;
  Widget picker(BuildContext ctx) => ColoredBox(
    color: CupertinoColors.systemBackground.resolveFrom(ctx),
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CupertinoButton(
                child: Text(w.cancel),
                onPressed: () => Navigator.pop(ctx),
              ),
              CupertinoButton(
                child: Text(w.apply),
                onPressed: () => Navigator.pop(ctx, value),
              ),
            ],
          ),
          SizedBox(
            height: 216,
            child: CupertinoDatePicker(
              mode: mode,
              initialDateTime: initial,
              use24hFormat: true,
              onDateTimeChanged: (v) => value = v,
            ),
          ),
        ],
      ),
    ),
  );
  // A phone takes the wheel from the screen's foot; a wide window, as an iPad
  // does, in a form sheet over the app.
  return showCupertinoModalPopup<DateTime>(
    context: context,
    builder: (ctx) => _wide(ctx)
        ? _FormSheet(height: 216 + 48 + 16, child: picker(ctx))
        : picker(ctx),
  );
}

extension _Time on _Desk {
  Widget time() {
    final week = c.week, entries = c.entriesFor(week), rtl = w.arabic;
    final large = largeText(context);
    return groupedOverview(
      summary: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
          child: Row(
            children: [
              _IconButton(
                w.previousWeek,
                rtl
                    ? CupertinoIcons.chevron_right
                    : CupertinoIcons.chevron_left,
                () => c.shiftWeek(-1),
              ),
              Expanded(
                child: Text(
                  w.weekRange(week, compact: true),
                  textAlign: TextAlign.center,
                ),
              ),
              _IconButton(
                w.nextWeek,
                rtl
                    ? CupertinoIcons.chevron_left
                    : CupertinoIcons.chevron_right,
                () => c.shiftWeek(1),
              ),
            ],
          ),
        ),
        CupertinoListSection.insetGrouped(
          hasLeading: false,
          header: Text(w.weekTotal),
          children: [
            _RowTile(
              title: Text(w.duration(c.totalMinutes(week))),
              subtitle: Text(
                w.toTarget(c.totalMinutes(week), c.settings.weekTarget),
              ),
              additionalInfo: Text(w.duration(c.settings.weekTarget)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: _WeekChart(c, week),
            ),
          ],
        ),
        // On the inset groups' 20 pt margins, so its edges meet theirs.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: CupertinoButton.filled(
            onPressed: addTime,
            child: Text(w.addEntry),
          ),
        ),
      ],
      records: [
        if (entries.isEmpty)
          CupertinoListSection.insetGrouped(
            hasLeading: false,
            header: Text(w.entries),
            children: [_RowTile(title: Text(w.noEntries))],
          ),
        for (final day in c.daysWorked(week))
          CupertinoListSection.insetGrouped(
            hasLeading: false,
            header: Flex(
              direction: large ? Axis.vertical : Axis.horizontal,
              crossAxisAlignment: large
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              mainAxisSize: large ? MainAxisSize.min : MainAxisSize.max,
              children: [
                Expanded(flex: large ? 0 : 1, child: Text(w.dayHeading(day))),
                Text(
                  w.duration(c.dailyMinutes(week)[day.weekday - 1]),
                  style: CupertinoTheme.of(context).textTheme.textStyle
                      .copyWith(color: _secondaryInk(context)),
                ),
              ],
            ),
            children: [
              // An iOS subtitle row: the work as the title, its hours and
              // project as one secondary line, the duration as the row's
              // value.
              for (final e in entries.where((e) => e.date == day))
                _RowTile(
                  title: Text(w.text(e.note)),
                  subtitle: Text(
                    '${w.clock(e.start)} – ${w.clock(e.end)}${w.dot}${c.projectName(e.project)}${large ? '\n${w.duration(e.end - e.start)}' : ''}',
                  ),
                  additionalInfo: large
                      ? null
                      : Text(w.duration(e.end - e.start)),
                ),
            ],
          ),
      ],
    );
  }

  Future<void> addTime() async {
    await _present<void>(
      context,
      height: 480,
      (ctx, scroll) => _Entry(this, scroll),
    );
  }
}

class _Entry extends StatefulWidget {
  const _Entry(this.desk, this.scroll);
  final _Desk desk;
  final ScrollController? scroll;
  @override
  State<_Entry> createState() => _EntryState();
}

class _EntryState extends State<_Entry> {
  late final d = EntryDraft(
    addDays(widget.desk.c.week, studyToday.weekday - 1),
  );
  @override
  void dispose() {
    d.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.desk.w,
        c = widget.desk.c,
        errors = d.submitted ? d.errors(w) : const <String, String>{};
    Future<void> chooseStart() async {
      final v = await _pick(
        context,
        w,
        d.startsAt ?? d.date,
        mode: CupertinoDatePickerMode.dateAndTime,
      );
      if (mounted && v != null) setState(() => d.setStart(v));
    }

    Future<void> chooseEnd() async {
      final v = await _pick(
        context,
        w,
        d.date.add(Duration(minutes: d.end)),
        mode: CupertinoDatePickerMode.time,
      );
      if (mounted && v != null) {
        setState(() => d.end = v.hour * 60 + v.minute);
      }
    }

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        middle: Text(w.addEntry),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: Text(w.cancel),
        ),
      ),
      child: SafeArea(
        child: ListView(
          controller: widget.scroll,
          children: [
            CupertinoListSection.insetGrouped(
              hasLeading: false,
              children: [
                _SettingRow(
                  w.starts,
                  '${w.shortDate(d.date)}${w.dot}${w.clock(d.start)}',
                  chooseStart,
                ),
                _SettingRow(w.ends, w.clock(d.end), chooseEnd),
                if (errors['end'] case final error?)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      error,
                      style: const TextStyle(color: CupertinoColors.systemRed),
                    ),
                  ),
                _SettingRow(w.project, c.projectName(d.project), () async {
                  final v = await widget.desk.choose(w.project, {
                    for (final p in projects) p.id: w.text(p.name),
                  }, value: d.project);
                  if (mounted && v != null) setState(() => d.project = v);
                }),
                _Input(
                  w.note,
                  '',
                  (v) => setState(() => d.note = v),
                  lines: 2,
                  error: errors['note'],
                ),
              ],
            ),
            // On the inset group's 20 pt margins, as the page's own key.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: CupertinoButton.filled(
                child: Text(w.addEntry),
                onPressed: () {
                  if (c.addEntry(d)) {
                    Navigator.pop(context);
                  } else {
                    setState(() {});
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
