part of '../stint_neumorphism.dart';

extension _Timesheet on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    final tabs = NeumorphicTabBar(
      semanticLabel: w.time,
      selectedIndex: view.index,
      onChanged: (i) => c.showTime(TimeView.values[i]),
      tabs: [for (final v in TimeView.values) Text(w.timeView(v))],
    );
    return NeumorphicScaffold(
      topBar: NeumorphicAppBar(title: StintTitle(w.time), actions: [command]),
      body: data(
        () => LayoutBuilder(
          builder: (_, box) {
            final wide = box.maxWidth >= 740;
            return NeumorphicSections(
              children: [
                if (wide)
                  Row(
                    spacing: _columnGap,
                    children: [
                      Expanded(child: tabs),
                      SizedBox(
                        width: largeText(context) ? 340 : 300,
                        child: _weekSwitcher(),
                      ),
                    ],
                  )
                else ...[
                  tabs,
                  _weekSwitcher(),
                ],
                switch (view) {
                  TimeView.timesheet => _sides(
                    _weekReadout(),
                    _entryDays(wide: wide),
                    wide: wide,
                    flex: (5, 6),
                  ),
                  TimeView.report => _report(
                    half: wide ? (box.maxWidth - _columnGap) / 2 : null,
                  ),
                },
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _weekSwitcher() {
    final full = w.weekRange(c.week),
        compact = w.weekRange(c.week, compact: true);
    return Row(
      spacing: 8,
      children: [
        NeumorphicIconButton(
          const Icon(LucideIcons.chevronLeftDir),
          semanticLabel: w.previousWeek,
          onPressed: () => c.shiftWeek(-1),
        ),
        Expanded(
          child: Semantics(
            label: full,
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (ctx, box) {
                  final style = plaster.textTheme.title;
                  final width = TextPainter.computeWidth(
                    text: TextSpan(text: full, style: style),
                    textDirection: Directionality.of(ctx),
                    textScaler: MediaQuery.textScalerOf(ctx),
                  );
                  return Text(
                    width <= box.maxWidth
                        ? full
                        : compact.replaceFirst(' – ', ' –\n'),
                    textAlign: TextAlign.center,
                    style: style,
                  );
                },
              ),
            ),
          ),
        ),
        NeumorphicIconButton(
          const Icon(LucideIcons.chevronRightDir),
          semanticLabel: w.nextWeek,
          onPressed: () => c.shiftWeek(1),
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
          spacing: _columnGap,
          children: [
            Expanded(flex: flex.$1, child: leading),
            Expanded(flex: flex.$2, child: trailing),
          ],
        )
      : NeumorphicSections(children: [leading, trailing]);

  /// The week's slab: its hours against their target, its days, and the filled
  /// key to log more.
  Widget _weekReadout() {
    final week = c.week, minutes = c.dailyMinutes(c.week);
    final days = List.generate(7, (i) => addDays(week, i));
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    final (:hours, scale: full) = c.weekProgress;
    final gauge = Semantics(
      label: w.weekTotal,
      value: w.ofTarget(total, target),
      excludeSemantics: true,
      child: NeumorphicGauge(
        value: hours,
        max: full,
        figure: w.duration(total),
        name: w.weekTotal,
      ),
    );
    final goal = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(w.weekTarget, style: plaster.textTheme.caption),
        Text(w.duration(target), style: plaster.textTheme.title),
        Text(w.toTarget(total, target), style: plaster.textTheme.caption),
      ],
    );
    return NeumorphicCard(
      children: [
        if (MediaQuery.textScalerOf(context).scale(1) > 1.4) ...[
          Center(child: gauge),
          goal,
        ] else
          Row(
            spacing: 24,
            children: [
              gauge,
              Expanded(child: goal),
            ],
          ),
        // An empty week has nothing to chart (an axis from 0h to 0h); the log
        // says so beside it.
        if (total > 0)
          Semantics(
            label: [
              w.logged,
              for (var i = 0; i < 7; i++)
                '${w.weekday(days[i])} ${w.duration(minutes[i])}',
            ].join(', '),
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (ctx, bounds) => NeumorphicColumnBars(
                  values: [for (final n in minutes) n / 60],
                  labels: [
                    for (final day in days)
                      bounds.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) <
                              230
                          ? w.weekdayNarrow(day)
                          : w.weekdayShort(day),
                  ],
                  now: week == mondayOf(studyToday)
                      ? studyToday.weekday - 1
                      : null,
                  nowLabel: w.today,
                  format: (n) => w.duration((n * 60).round()),
                ),
              ),
            ),
          ),
        NeumorphicButton.filled(
          icon: const Icon(LucideIcons.plus),
          onPressed: addTime,
          child: Text(w.addEntry),
        ),
      ],
    );
  }

  /// The week's entries, a section for each day with its total.
  Widget _entryDays({required bool wide}) {
    final week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) {
      return NeumorphicEmptyState(
        title: Text(w.noEntries),
        icon: const Icon(LucideIcons.clock3),
      );
    }
    return NeumorphicAccordion<DateTime>(
      expanded: c.openDays(week, all: wide),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final (i, day) in c.daysWorked(week).indexed)
          NeumorphicDisclosure(
            value: day,
            isFirst: i == 0,
            title: Text(w.dayHeading(day)),
            subtitle: Text(w.duration(c.dailyMinutes(week)[day.weekday - 1])),
            child: NeumorphicTimeline(
              semanticLabel: w.entries,
              stops: [
                for (final e in entries.where((e) => e.date == day))
                  NeumorphicTimelineStop(
                    title: Text(w.text(e.note)),
                    time: Text('${w.clock(e.start)}–${w.clock(e.end)}'),
                    body: Text(
                      '${c.projectName(e.project)}${w.dot}${w.duration(e.end - e.start)}',
                    ),
                    // A logged entry is done, today's too: the pigment stays
                    // on the chart's today and the one act.
                    state: NeumorphicStepStatus.past,
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> addTime() async {
    final saved = await showNeumorphicBottomSheet<bool>(
      context,
      builder: (_) => _TimeEntry(c),
    );
    if (saved == true && mounted) {
      showNeumorphicSnackBar(context, message: w.entrySaved);
    }
  }

  Future<void> signOut() async {
    final confirmed = await showNeumorphicDialog<bool>(
      context,
      builder: (sheet) => NeumorphicDialog(
        title: Text(w.signOutMessage),
        actions: [
          NeumorphicButton(
            child: Text(w.cancel),
            onPressed: () => Navigator.pop(sheet, false),
          ),
          NeumorphicButton.filled(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(sheet, true),
            child: Text(w.signOut),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) c.signIn(false);
  }

  Widget settings() {
    final s = c.settings;
    // The three selects share one measure (as Filters' fill their cells);
    // each shrank to its value, three widths down one column.
    Widget measured(Widget select) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: SizedBox(width: double.infinity, child: select),
      ),
    );
    final prefs = NeumorphicCard(
      title: Text(w.preferences),
      children: [
        measured(
          NeumorphicSelect(
            labelText: w.appearance,
            value: s.appearance,
            options: [
              for (final a in Appearance.values)
                NeumorphicMenuItem(a, label: Text(w.appearanceName(a))),
            ],
            onChanged: (a) => s.update(() => s.appearance = a),
          ),
        ),
        measured(
          NeumorphicSelect<double>(
            labelText: w.textSize,
            value: s.scale ?? 0,
            options: [
              NeumorphicMenuItem(0, label: Text(w.system)),
              for (final v in [1.0, 1.5, 2.0])
                NeumorphicMenuItem(v, label: Text(w.percent(v))),
            ],
            onChanged: (v) => s.update(() => s.scale = v == 0 ? null : v),
          ),
        ),
        measured(
          NeumorphicSelect(
            labelText: w.languageLabel,
            value: s.language,
            options: [
              for (final l in StintLanguage.values)
                NeumorphicMenuItem(l, label: Text(l.nativeName)),
            ],
            onChanged: (v) => s.update(() => s.language = v),
          ),
        ),
        _FieldGroup(
          label: w.density,
          child: NeumorphicSegmentedButton<bool>(
            semanticLabel: w.density,
            value: s.compact,
            segments: [
              NeumorphicButtonSegment(false, label: Text(w.standard)),
              NeumorphicButtonSegment(true, label: Text(w.compact)),
            ],
            onChanged: (v) => s.update(() => s.compact = v),
          ),
        ),
      ],
    );
    final profile = NeumorphicCard(
      title: Text(w.account),
      children: [
        NeumorphicListTile(
          title: Text(c.personName('maya')),
          subtitle: Text(w.teamName),
          leading: NeumorphicAvatar(w.mayaInitials, name: c.personName('maya')),
          isFirst: true,
        ),
        NeumorphicButton(
          icon: Icon(LucideIcons.logOutDir),
          onPressed: signOut,
          child: Text(w.signOut),
        ),
      ],
    );
    final target = NeumorphicCard(
      title: Text(w.weekTarget),
      children: [
        Row(
          spacing: 18,
          children: [
            // From 5 to 60 hours, an hour a stop.
            NeumorphicKnob(
              semanticLabel: w.weekTarget,
              value: (s.weekTarget / 60 - 5) / 55,
              divisions: 55,
              semanticFormatter: (turn) =>
                  w.duration((5 + turn * 55).round() * 60),
              onChanged: (turn) =>
                  s.update(() => s.weekTarget = (5 + turn * 55).round() * 60),
            ),
            Expanded(
              child: ExcludeSemantics(
                child: Text(
                  w.duration(s.weekTarget),
                  style: plaster.textTheme.title,
                ),
              ),
            ),
          ],
        ),
      ],
    );
    final about = NeumorphicCard(
      title: Text(w.about),
      children: [Text(w.aboutDetail, style: plaster.textTheme.body)],
    );
    return NeumorphicScaffold(
      topBar: NeumorphicAppBar(
        title: StintTitle(w.settings),
        actions: [command],
      ),
      body: LayoutBuilder(
        builder: (_, box) => box.maxWidth >= 700
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 26,
                children: [
                  Expanded(flex: 6, child: prefs),
                  Expanded(
                    flex: 5,
                    child: NeumorphicSections(
                      children: [profile, target, about],
                    ),
                  ),
                ],
              )
            : NeumorphicSections(children: [profile, prefs, target, about]),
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
          errors = d.submitted ? d.errors(w) : const <String, String>{};
      return NeumorphicBottomSheet(
        title: Text(w.addEntry),
        actions: [
          NeumorphicButton.filled(
            child: Text(w.addEntry),
            onPressed: () {
              if (c.addEntry(d)) Navigator.pop(ctx, true);
            },
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            NeumorphicDateTimePicker(
              labelText: w.starts,
              value: d.startsAt,
              firstDate: DateTime(2020),
              lastDate: DateTime(2040, 12, 31),
              currentDate: studyToday,
              errorText: errors['start'],
              onChanged: d.setStart,
            ),
            NeumorphicFormField(
              errorText: errors['end'],
              child: _ClockSetting(
                words: w,
                label: w.ends,
                minute: d.end,
                onChanged: (n) => d.update(() => d.end = n),
              ),
            ),
            NeumorphicSelect(
              labelText: w.project,
              value: d.project,
              options: [
                for (final p in projects)
                  NeumorphicMenuItem(p.id, label: Text(w.text(p.name))),
              ],
              onChanged: (p) => d.update(() => d.project = p),
            ),
            NeumorphicTextArea(
              labelText: w.note,
              hintText: w.noteHint,
              maxLines: 2,
              errorText: errors['note'],
              onChanged: (v) => d.update(() => d.note = v),
            ),
          ],
        ),
      );
    },
  );
}
