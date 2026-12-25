part of '../stint_fluent2_design.dart';

extension _TimeAndSettings on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    final tabs = Fluent2TabList(
      semanticLabel: w.time,
      selectedIndex: view.index,
      onChanged: (i) => c.showTime(TimeView.values[i]),
      tabs: [for (final v in TimeView.values) Text(w.timeView(v))],
    );
    return Fluent2Scaffold(
      topBar: Fluent2AppBar(title: Text(w.time), actions: [commands]),
      body: data(
        () => LayoutBuilder(
          builder: (_, box) {
            final wide = box.maxWidth >= 760;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 18,
              children: [
                if (wide)
                  Row(
                    spacing: 24,
                    children: [
                      Expanded(child: tabs),
                      SizedBox(
                        width: largeText(context) ? 340 : 280,
                        child: _weekSwitcher(),
                      ),
                    ],
                  )
                else ...[
                  tabs,
                  _weekSwitcher(),
                ],
                switch (view) {
                  TimeView.timesheet => _timesheet(wide: wide),
                  TimeView.report => _report(
                    half: wide ? (box.maxWidth - 18) / 2 : null,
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
    final range = w.weekRange(c.week);
    return Row(
      spacing: 8,
      children: [
        icon(Fluent2Icons.chevronLeft, w.previousWeek, () => c.shiftWeek(-1)),
        Expanded(
          child: Semantics(
            label: range,
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (ctx, box) {
                  final style = theme.body1Strong;
                  final width = TextPainter.computeWidth(
                    text: TextSpan(text: range, style: style),
                    textDirection: Directionality.of(ctx),
                    textScaler: MediaQuery.textScalerOf(ctx),
                  );
                  final compact = w.weekRange(c.week, compact: true);
                  return Text(
                    width <= box.maxWidth
                        ? range
                        : compact.replaceFirst(' – ', ' –\n'),
                    style: style,
                    textAlign: TextAlign.center,
                  );
                },
              ),
            ),
          ),
        ),
        icon(Fluent2Icons.chevronRight, w.nextWeek, () => c.shiftWeek(1)),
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
          spacing: 18,
          children: [
            Expanded(flex: flex.$1, child: leading),
            Expanded(flex: flex.$2, child: trailing),
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: [leading, trailing],
        );

  Widget _timesheet({required bool wide}) => _sides(
    _weekReadout(),
    _entryDays(wide: wide),
    wide: wide,
    flex: (2, 3),
  );

  /// The week's readout: its hours against their target, its chart, and the
  /// primary key to log more.
  Widget _weekReadout() {
    final total = c.totalMinutes(c.week), target = c.settings.weekTarget;
    final (:hours, scale: full) = c.weekProgress;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final gauge = Fluent2Gauge(
      value: hours,
      max: full,
      label: w.weekTotal,
      valueFormat: w.hoursFormat,
      semanticValue: w.ofTarget(total, target),
      size: 160 * scale.clamp(1, 1.6),
    );
    final goal = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(w.weekTarget, style: theme.caption1.c(theme.textSecondary)),
        Text(w.duration(target), style: theme.subtitle1),
        Text(
          w.toTarget(total, target),
          style: theme.caption1.c(theme.textSecondary),
        ),
      ],
    );
    return Fluent2Card(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            if (scale > 1.4) ...[
              Center(child: gauge),
              goal,
            ] else
              Row(
                spacing: 18,
                children: [
                  gauge,
                  Expanded(child: goal),
                ],
              ),
            // An empty week has nothing to chart; the empty state beside it
            // says so instead.
            if (total > 0) chart(c.week),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Fluent2Button(
                appearance: Fluent2ButtonAppearance.primary,
                icon: const Icon(Fluent2Icons.add),
                onPressed: addTime,
                child: Text(w.addEntry),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// The week's entries, a section for each day with its total.
  Widget _entryDays({required bool wide}) {
    final week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) {
      return Fluent2EmptyState(
        title: Text(w.noEntries),
        icon: const Icon(Fluent2Icons.clock),
      );
    }
    final open = c.openDays(week, all: wide);
    return Fluent2Accordion(
      multiple: true,
      expanded: open,
      onExpansionChanged: (day, unfolded) => c.unfoldDays(week, {
        for (final worked in c.daysWorked(week))
          if (worked == day ? unfolded : open.contains(worked)) worked,
      }),
      items: [
        for (final day in c.daysWorked(week))
          Fluent2AccordionItem(
            value: day,
            title: w.dayHeading(day),
            titleWidget: Text.rich(
              TextSpan(
                text: w.dayHeading(day),
                children: [
                  TextSpan(
                    text:
                        '${w.dot}${w.duration(c.dailyMinutes(week)[day.weekday - 1])}',
                    style: TextStyle(color: theme.textSecondary),
                  ),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in entries.where((e) => e.date == day))
                  Fluent2ListItem(
                    title: Text(w.text(e.note)),
                    subtitle: Text(
                      '${w.clock(e.start)}–${w.clock(e.end)}${w.dot}${c.projectName(e.project)}',
                    ),
                    value: Text(w.duration(e.end - e.start)),
                    leading: Fluent2IconTile(
                      const Icon(Fluent2Icons.clock),
                      hue: _hue(e.project),
                      size: 28,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> addTime() async {
    final saved = await _drawer<bool>(context, (ctx) => _Entry(c));
    if (saved == true && mounted) showFluent2Toast(context, w.entrySaved);
  }

  Widget settings() {
    final prefs = c.settings;
    return Fluent2Scaffold(
      topBar: Fluent2AppBar(title: Text(w.settings), actions: [commands]),
      // On the title's start line, not centred beside it.
      body: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 20,
            children: [
              Fluent2ListGroup(
                title: Text(w.account),
                children: [
                  Fluent2ListItem(
                    title: Text(c.personName('maya')),
                    subtitle: Text(w.teamName),
                    // The avatar every other place draws for Maya: its colour
                    // from her name's one spelling, not the Arabic one.
                    leading: _personAvatar(
                      team.firstWhere((p) => p.id == 'maya'),
                      size: 44,
                    ),
                  ),
                ],
              ),
              Fluent2FormSection(
                title: Text(w.preferences),
                children: [
                  Fluent2FormField(
                    labelText: w.appearance,
                    child: Fluent2Select(
                      value: prefs.appearance,
                      options: [
                        for (final a in Appearance.values)
                          Fluent2Option(a, w.appearanceName(a)),
                      ],
                      onChanged: (v) =>
                          prefs.update(() => prefs.appearance = v),
                    ),
                  ),
                  Fluent2FormField(
                    labelText: w.textSize,
                    child: Fluent2Select<double>(
                      value: prefs.scale ?? 0,
                      options: [
                        Fluent2Option(0, w.system),
                        for (final n in [1.0, 1.5, 2.0])
                          Fluent2Option(n, w.percent(n)),
                      ],
                      onChanged: (v) =>
                          prefs.update(() => prefs.scale = v == 0 ? null : v),
                    ),
                  ),
                  Fluent2FormField(
                    labelText: w.languageLabel,
                    child: Fluent2Select(
                      value: prefs.language,
                      options: [
                        for (final l in StintLanguage.values)
                          Fluent2Option(l, l.nativeName),
                      ],
                      onChanged: (v) => prefs.update(() => prefs.language = v),
                    ),
                  ),
                  Fluent2FormField(
                    labelText: w.density,
                    child: Fluent2Select(
                      value: prefs.compact,
                      options: [
                        Fluent2Option(false, w.standard),
                        Fluent2Option(true, w.compact),
                      ],
                      onChanged: (v) => prefs.update(() => prefs.compact = v),
                    ),
                  ),
                ],
              ),
              Fluent2FormSection(
                title: Text(w.weekTarget),
                children: [
                  Fluent2RulerPicker(
                    value: prefs.weekTarget / 60,
                    min: 5,
                    max: 60,
                    majorEvery: 5,
                    format: (hours, _) => w.duration((hours * 60).round()),
                    semanticLabel: w.weekTarget,
                    onChanged: (hours) => prefs.update(
                      () => prefs.weekTarget = (hours * 60).round(),
                    ),
                  ),
                ],
              ),
              Fluent2ListGroup(
                title: Text(w.about),
                children: [
                  Fluent2ListItem(
                    title: Text('Stint'),
                    subtitle: Text(w.aboutDetail),
                    icon: Icon(Fluent2Icons.info),
                  ),
                ],
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Fluent2Button(
                  icon: Icon(Fluent2Icons.arrowExit),
                  onPressed: () async {
                    final yes = await Fluent2Dialog.confirm(
                      context,
                      title: w.signOut,
                      message: w.signOutMessage,
                      confirmLabel: w.signOut,
                      cancelLabel: w.cancel,
                    );
                    if (yes == true && mounted) c.signIn(false);
                  },
                  child: Text(w.signOut),
                ),
              ),
            ],
          ),
        ),
      ),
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
  late final d = EntryDraft(
    widget.c.week == mondayOf(studyToday) ? studyToday : widget.c.week,
  );
  @override
  void dispose() {
    d.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: d,
    builder: (ctx, _) {
      final w = widget.c.words,
          errors = d.submitted
              ? d.errors(widget.c.words)
              : const <String, String>{};
      return Fluent2Sheet(
        title: Text(w.addEntry),
        actions: [
          Fluent2Button(
            appearance: Fluent2ButtonAppearance.primary,
            icon: Icon(Fluent2Icons.add),
            onPressed: () {
              if (widget.c.addEntry(d)) Navigator.pop(ctx, true);
            },
            child: Text(w.addEntry),
          ),
        ],
        child: Fluent2FormSection(
          children: [
            Fluent2FormField(
              labelText: w.starts,
              validationMessage: errors['start'],
              validationState: errors['start'] == null
                  ? null
                  : Fluent2ValidationState.error,
              child: Fluent2DateTimePicker(
                semanticLabel: w.starts,
                value: d.startsAt,
                firstDate: DateTime(2020),
                lastDate: DateTime(2040, 12, 31),
                today: studyToday,
                invalid: errors['start'] != null,
                onChanged: d.setStart,
              ),
            ),
            Fluent2FormField(
              labelText: w.ends,
              validationMessage: errors['end'],
              validationState: errors['end'] == null
                  ? null
                  : Fluent2ValidationState.error,
              child: _ClockField(
                label: w.ends,
                value: d.end,
                onChanged: (v) => d.update(() => d.end = v),
              ),
            ),
            Fluent2FormField(
              labelText: w.project,
              child: Fluent2Select(
                value: d.project,
                options: [
                  for (final p in projects) Fluent2Option(p.id, w.text(p.name)),
                ],
                onChanged: (v) => d.update(() => d.project = v),
              ),
            ),
            Fluent2FormField(
              labelText: w.note,
              validationMessage: errors['note'],
              validationState: errors['note'] == null
                  ? null
                  : Fluent2ValidationState.error,
              child: Fluent2TextArea(
                hintText: w.noteHint,
                invalid: errors['note'] != null,
                onChanged: (v) => d.update(() => d.note = v),
              ),
            ),
          ],
        ),
      );
    },
  );
}
