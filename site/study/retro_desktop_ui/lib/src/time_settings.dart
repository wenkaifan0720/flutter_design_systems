part of '../stint_retro_desktop.dart';

extension _Timesheet on _WorkspaceState {
  Widget dailyChart(DateTime week) {
    final daily = c.dailyMinutes(week),
        days = List.generate(7, (i) => addDays(week, i));
    final spoken = [
      for (var i = 0; i < 7; i++)
        '${w.weekday(days[i])} ${w.duration(daily[i])}',
    ].join(', ');
    return LayoutBuilder(
      builder: (ctx, room) {
        final short =
            room.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) < 290;
        return RetroDesktopBarChart(
          semanticLabel: w.logged,
          summary: spoken,
          height: 144,
          series: [
            if (daily.any((n) => n > 0))
              RetroDesktopChartSeries(w.logged, [
                for (final n in daily) n / 60,
              ]),
          ],
          labels: [
            for (final d in days)
              short ? w.weekdayNarrow(d) : w.weekdayShort(d),
          ],
          format: (hours) => w.duration((hours * 60).round()),
        );
      },
    );
  }

  Widget weekSwitcher(DateTime week) {
    final full = w.weekRange(week), compact = w.weekRange(week, compact: true);
    return Row(
      spacing: 5,
      children: [
        _ToolButton(
          LucideIcons.chevronLeftDir,
          label: w.previousWeek,
          onPressed: () => c.shiftWeek(-1),
        ),
        Expanded(
          child: Semantics(
            label: full,
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (ctx, room) {
                  final style = desk.textTheme.chrome;
                  final width = TextPainter.computeWidth(
                    text: TextSpan(text: full, style: style),
                    textDirection: Directionality.of(ctx),
                    textScaler: MediaQuery.textScalerOf(ctx),
                  );
                  return Text(
                    width <= room.maxWidth
                        ? full
                        : compact.replaceFirst(' – ', ' –\n'),
                    style: style,
                    textAlign: TextAlign.center,
                  );
                },
              ),
            ),
          ),
        ),
        _ToolButton(
          LucideIcons.chevronRightDir,
          label: w.nextWeek,
          onPressed: () => c.shiftWeek(1),
        ),
      ],
    );
  }

  Widget time() {
    final view = c.timeView;
    final tabs = [for (final v in TimeView.values) Text(w.timeView(v))];
    // Both views stand in the one Time window, as a folder's leaves do.
    RetroDesktopWindow folder(List<Widget> leaf) => RetroDesktopWindow(
      title: Text(w.time),
      icon: const Icon(RetroDesktopGlyphs.clock),
      child: RetroDesktopTabBar(
        semanticLabel: w.time,
        tabs: tabs,
        selectedIndex: view.index,
        onChanged: (i) => c.showTime(TimeView.values[i]),
        child: Padding(
          padding: const EdgeInsets.all(RetroDesktopSpacing.s12),
          child: data(
            () =>
                RetroDesktopSections(children: [weekSwitcher(c.week), ...leaf]),
          ),
        ),
      ),
    );
    return RetroDesktopScaffold(
      body: RetroDesktopDesktop(
        active: w.time,
        tiles: switch (view) {
          TimeView.timesheet => [
            RetroDesktopWindowColumn(
              span: 5,
              windows: [folder(_weekReadout())],
            ),
            RetroDesktopWindowColumn(
              span: 7,
              windows: [
                RetroDesktopWindow(
                  title: Text(w.entries),
                  icon: const Icon(RetroDesktopGlyphs.fileText),
                  padding: const EdgeInsets.all(8),
                  child: data(_entryDays),
                ),
              ],
            ),
          ],
          TimeView.report => [
            RetroDesktopWindowColumn(
              span: 12,
              windows: [
                folder([_stats()]),
              ],
              under: [
                RetroDesktopWindowColumn(span: 6, windows: [_hoursWindow()]),
                RetroDesktopWindowColumn(span: 6, windows: [_estimateWindow()]),
              ],
            ),
          ],
        },
      ),
    );
  }

  /// The week's hours against their target, its chart, and the default button
  /// to log more.
  List<Widget> _weekReadout() {
    final total = c.totalMinutes(c.week), target = c.settings.weekTarget;
    final (:hours, scale: full) = c.weekProgress;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final gauge = RetroDesktopGauge(
      value: hours,
      max: full,
      // Its ring has no room for a long name.
      label: w.weekTotalShort,
      valueFormat: w.hoursFormat,
      semanticValue: w.ofTarget(total, target),
      size: 160 * scale.clamp(1, 1.6),
    );
    final goal = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(w.weekTarget, style: desk.textTheme.caption),
        Text(w.duration(target), style: desk.textTheme.head),
        Text(w.toTarget(total, target), style: desk.textTheme.meta),
      ],
    );
    return [
      if (scale > 1.4) ...[
        Center(child: gauge),
        goal,
      ] else
        Row(
          spacing: 16,
          children: [
            gauge,
            Expanded(child: goal),
          ],
        ),
      dailyChart(c.week),
      // A phone's block button: Spanish's words need the window's width on one
      // line.
      RetroDesktopButton(
        Text(w.addEntry),
        icon: const Icon(RetroDesktopGlyphs.plus),
        isDefaultAction: true,
        wide: true,
        onPressed: addTime,
      ),
    ];
  }

  /// The week's entries, a section for each day with its total.
  Widget _entryDays() {
    final week = c.week, entries = c.entriesFor(week);
    final large = largeText(context);
    if (entries.isEmpty) {
      return RetroDesktopEmptyState(title: Text(w.noEntries));
    }
    return RetroDesktopAccordion<DateTime>(
      expanded: c.openDays(week, all: desk.desk),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final day in c.daysWorked(week))
          RetroDesktopDisclosure(
            value: day,
            title: Text(
              '${w.dayHeading(day)}${w.dot}${w.duration(c.dailyMinutes(week)[day.weekday - 1])}',
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, e)
                    in entries.where((e) => e.date == day).indexed)
                  RetroDesktopListTile(
                    isFirst: i == 0,
                    title: Text(w.text(e.note)),
                    subtitle: Text(
                      '${w.clock(e.start)}–${w.clock(e.end)}${w.dot}${c.projectName(e.project)}${large ? '\n${w.duration(e.end - e.start)}' : ''}',
                    ),
                    trailing: large ? null : Text(w.duration(e.end - e.start)),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> addTime() async {
    final saved = await showRetroDesktopBottomSheet<bool>(
      context,
      builder: (_) => _TimeEntry(c),
    );
    if (mounted && saved == true) {
      showRetroDesktopSnackBar(context, w.entrySaved);
    }
  }

  Future<void> signOut() async {
    final confirmed = await showRetroDesktopDialog<bool>(
      context,
      builder: (_) => RetroDesktopDialog(
        // An alert, so the period's caution picture, as the load error
        // carries its stop sign.
        tone: RetroDesktopTone.warning,
        title: Text(w.signOutMessage),
        actions: [
          RetroDesktopDialogAction(Text(w.cancel), value: false),
          RetroDesktopDialogAction(
            Text(w.signOut),
            value: true,
            isDefaultAction: true,
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) c.signIn(false);
  }

  Widget settings() {
    final s = c.settings;
    return RetroDesktopScaffold(
      body: RetroDesktopDesktop(
        active: w.settings,
        phoneOrder: [w.settings, w.weekTarget, w.account, w.about],
        tiles: [
          RetroDesktopWindowColumn(
            span: 7,
            windows: [
              RetroDesktopWindow(
                title: Text(w.settings),
                icon: Icon(LucideIcons.slidersHorizontal),
                child: RetroDesktopSections(
                  children: [
                    RetroDesktopSelect(
                      labelText: w.appearance,
                      value: s.appearance,
                      options: [
                        for (final a in Appearance.values)
                          RetroDesktopOption(a, w.appearanceName(a)),
                      ],
                      onChanged: (a) => s.update(() => s.appearance = a),
                    ),
                    RetroDesktopSelect<double>(
                      labelText: w.textSize,
                      value: s.scale ?? 0,
                      options: [
                        RetroDesktopOption(0, w.system),
                        for (final v in [1.0, 1.5, 2.0])
                          RetroDesktopOption(v, w.percent(v)),
                      ],
                      onChanged: (v) =>
                          s.update(() => s.scale = v == 0 ? null : v),
                    ),
                    RetroDesktopSelect(
                      labelText: w.languageLabel,
                      value: s.language,
                      options: [
                        for (final l in StintLanguage.values)
                          RetroDesktopOption(l, l.nativeName),
                      ],
                      onChanged: (v) => s.update(() => s.language = v),
                    ),
                    RetroDesktopSelect<RetroDesktopDensity>(
                      labelText: w.density,
                      value: desk.density,
                      options: [
                        RetroDesktopOption(
                          RetroDesktopDensity.standard,
                          w.standard,
                        ),
                        RetroDesktopOption(
                          RetroDesktopDensity.comfortable,
                          w.comfortable,
                        ),
                        RetroDesktopOption(
                          RetroDesktopDensity.compact,
                          w.compact,
                        ),
                      ],
                      onChanged: widget.chooseDensity,
                    ),
                  ],
                ),
              ),
            ],
          ),
          RetroDesktopWindowColumn(
            span: 5,
            windows: [
              RetroDesktopWindow(
                title: Text(w.account),
                icon: Icon(RetroDesktopGlyphs.user),
                child: RetroDesktopSections(
                  children: [
                    // Who is signed in, on the window's content line as Sign
                    // out and About's words are (a list row's own margin set
                    // the avatar 10 px in from both).
                    Row(
                      spacing: 10,
                      children: [
                        RetroDesktopAvatar(
                          w.mayaInitials,
                          name: c.personName('maya'),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(
                                c.personName('maya'),
                                style: desk.textTheme.row,
                              ),
                              Text(w.teamName, style: desk.textTheme.meta),
                            ],
                          ),
                        ),
                      ],
                    ),
                    RetroDesktopButton(
                      Text(w.signOut),
                      icon: Icon(RetroDesktopGlyphs.signOut),
                      onPressed: signOut,
                    ),
                  ],
                ),
              ),
              RetroDesktopWindow(
                title: Text(w.weekTarget),
                icon: const Icon(RetroDesktopGlyphs.clock),
                child: RetroDesktopRulerPicker(
                  value: s.weekTarget / 60,
                  min: 5,
                  max: 60,
                  majorEvery: 5,
                  valueFormat: w.hoursFormat,
                  semanticLabel: w.weekTarget,
                  onChanged: (hours) =>
                      s.update(() => s.weekTarget = (hours * 60).round()),
                ),
              ),
              RetroDesktopWindow(
                title: Text(w.about),
                icon: Icon(RetroDesktopGlyphs.fileText),
                child: Text(w.aboutDetail, style: desk.textTheme.read),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeEntry extends StatefulWidget {
  const _TimeEntry(this.c);
  final StintController c;
  @override
  State<_TimeEntry> createState() => _TimeEntryState();
}

class _TimeEntryState extends State<_TimeEntry> {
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
      final c = widget.c,
          w = c.words,
          d = draft,
          e = draft.submitted ? draft.errors(w) : const <String, String>{};
      return RetroDesktopBottomSheet(
        title: Text(w.addEntry),
        actions: [
          RetroDesktopButton(
            Text(w.addEntry),
            isDefaultAction: true,
            onPressed: () {
              if (c.addEntry(d)) Navigator.pop(ctx, true);
            },
          ),
        ],
        child: RetroDesktopSections(
          children: [
            RetroDesktopDateTimePicker(
              labelText: w.starts,
              value: d.startsAt,
              firstDate: DateTime(2020),
              lastDate: DateTime(2040, 12, 31),
              currentDate: studyToday,
              errorText: e['start'],
              onChanged: d.setStart,
            ),
            RetroDesktopFormField(
              errorText: e['end'],
              child: _ClockSetting(
                words: w,
                label: w.ends,
                minute: d.end,
                onChanged: (v) => d.update(() => d.end = v),
              ),
            ),
            RetroDesktopSelect(
              labelText: w.project,
              value: d.project,
              options: [
                for (final p in projects)
                  RetroDesktopOption(p.id, w.text(p.name)),
              ],
              onChanged: (p) => d.update(() => d.project = p),
            ),
            Semantics(
              container: true,
              child: RetroDesktopTextArea(
                labelText: w.note,
                hintText: w.noteHint,
                errorText: e['note'],
                lines: 2,
                onChanged: (v) => d.update(() => d.note = v),
              ),
            ),
          ],
        ),
      );
    },
  );
}
