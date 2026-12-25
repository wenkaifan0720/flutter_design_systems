part of '../stint_carbon.dart';

extension _TimeAndSettings on _WorkspaceState {
  /// A titled group of rows: its heading, then the rows in one list group.
  Widget _group(String header, List<Widget Function(bool rule)> rows) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CarbonSectionHeader(Text(header)),
      CarbonListGroup(
        children: [
          for (final (i, row) in rows.indexed) row(i < rows.length - 1),
        ],
      ),
    ],
  );

  Widget time() {
    final view = c.timeView;
    final tabs = CarbonTabBar<TimeView>(
      semanticLabel: w.time,
      value: view,
      onChanged: c.showTime,
      tabs: [
        for (final v in TimeView.values)
          CarbonSegment(value: v, label: w.timeView(v)),
      ],
    );
    return CarbonScreen(
      topBar: CarbonAppBar(title: Text(w.time), actions: [command]),
      maxWidth: _measure,
      body: dataBody(
        () => LayoutBuilder(
          builder: (_, box) {
            final wide = box.maxWidth >= 760;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CarbonSpacing.spacing06,
              children: [
                if (wide)
                  Row(
                    spacing: CarbonSpacing.spacing07,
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
                    half: wide
                        ? (box.maxWidth - CarbonSpacing.spacing06) / 2
                        : null,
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
      spacing: CarbonSpacing.spacing03,
      children: [
        glyphKey(
          CarbonIcons.chevronLeft,
          w.previousWeek,
          () => c.shiftWeek(-1),
        ),
        Expanded(
          child: Semantics(
            label: range,
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (ctx, box) {
                  final style = theme.textTheme.label01;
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
        glyphKey(CarbonIcons.chevronRight, w.nextWeek, () => c.shiftWeek(1)),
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
          spacing: CarbonSpacing.spacing06,
          children: [
            Expanded(flex: flex.$1, child: leading),
            Expanded(flex: flex.$2, child: trailing),
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CarbonSpacing.spacing06,
          children: [leading, trailing],
        );

  Widget _timesheet({required bool wide}) => _sides(
    _weekReadout(),
    _entryDays(wide: wide),
    wide: wide,
    flex: (2, 3),
  );

  /// The week's readout: its hours against their target, its chart, and the
  /// primary button to log more.
  Widget _weekReadout() {
    final type = theme.textTheme, colors = theme.colors;
    final total = c.totalMinutes(c.week), target = c.settings.weekTarget;
    final (:hours, scale: full) = c.weekProgress;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    // The gauge grows to 1.6 times its size at most, its words no further.
    final gauge = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.6,
      child: CarbonGauge(
        value: hours,
        max: full,
        // Its half ring has no room for a long name.
        label: w.weekTotalShort,
        valueFormat: w.hoursFormat,
        semanticValue: w.ofTarget(total, target),
        size: 160 * scale.clamp(1, 1.6),
      ),
    );
    final goal = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CarbonSpacing.spacing02,
      children: [
        Text(
          w.weekTarget,
          style: type.label01.copyWith(color: colors.textSecondary),
        ),
        Text(w.duration(target), style: type.heading03),
        Text(
          w.toTarget(total, target),
          style: type.bodyCompact01.copyWith(color: colors.textSecondary),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CarbonSpacing.spacing04,
      children: [
        if (scale > 1.4) ...[
          Center(child: gauge),
          goal,
        ] else
          Row(
            spacing: CarbonSpacing.spacing06,
            children: [
              gauge,
              Expanded(child: goal),
            ],
          ),
        // An empty week has nothing to chart; the empty state beside it
        // says so instead.
        if (total > 0) weekChart(c.week),
        CarbonButton.primary(
          icon: const Icon(CarbonIcons.add),
          onPressed: addTime,
          child: Text(w.addEntry),
        ),
      ],
    );
  }

  /// The week's entries, a section for each day with its total.
  Widget _entryDays({required bool wide}) {
    final type = theme.textTheme, colors = theme.colors;
    final week = c.week, entries = c.entriesFor(week);
    final large = largeText(context);
    if (entries.isEmpty) {
      return CarbonStatusView(
        status: CarbonStatus.empty,
        icon: const Icon(CarbonIcons.time),
        title: Text(w.noEntries),
      );
    }
    return CarbonAccordion(
      expanded: c.openDays(week, all: wide),
      onExpansionChanged: (days) => c.unfoldDays(week, days.cast<DateTime>()),
      children: [
        for (final day in c.daysWorked(week))
          CarbonDisclosure(
            value: day,
            title: Text.rich(
              TextSpan(
                text: w.dayHeading(day),
                children: [
                  TextSpan(
                    text:
                        '${large ? '\n' : w.dot}${w.duration(c.dailyMinutes(week)[day.weekday - 1])}',
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in entries.where((e) => e.date == day))
                  CarbonListTile(
                    leading: _Lead(child: _ProjectMark(project: e.project)),
                    title: Text(w.text(e.note)),
                    subtitle: Text(
                      '${w.clock(e.start)}–${w.clock(e.end)}${w.dot}${c.projectName(e.project)}${large ? '\n${w.duration(e.end - e.start)}' : ''}',
                    ),
                    trailing: large
                        ? null
                        : Text(
                            w.duration(e.end - e.start),
                            style: type.body01.copyWith(
                              color: colors.textPrimary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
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

  Widget weekChart(DateTime week) {
    final days = List.generate(7, (i) => addDays(week, i));
    final minutes = c.dailyMinutes(week);
    final values = [
      for (final (i, day) in days.indexed)
        '${w.weekday(day)} ${w.duration(minutes[i])}',
    ];
    // The chart grows taller only to keep its plot as the labels grow.
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    return Semantics(
      label: w.logged,
      value: values.join(w.listSeparator),
      child: ExcludeSemantics(
        child: CarbonBarChart(
          categories: [
            for (final day in days)
              largeText(context) ? w.weekdayNarrow(day) : w.weekdayShort(day),
          ],
          series: [
            RawChartSeries(
              label: w.logged,
              points: [
                for (final (i, m) in minutes.indexed)
                  RawChartPoint(i.toDouble(), m / 60),
              ],
            ),
          ],
          semanticLabel: w.logged,
          height: 180.0 * scale.clamp(1.0, 1.6),
        ),
      ),
    );
  }

  Future<void> addTime() async {
    final entry = GlobalKey<_EntrySheetState>();
    final saved = await _raise<bool>(
      context: context,
      cancel: w.cancel,
      title: w.addEntry,
      builder: (_) => _EntrySheet(c, key: entry),
      actions: (close) => [
        CarbonButton.primary(
          icon: const Icon(CarbonIcons.add),
          onPressed: () {
            if (entry.currentState?.add() ?? false) close(true);
          },
          child: Text(w.addEntry),
        ),
      ],
    );
    if (saved == true && mounted) showCarbonToast(context, w.entrySaved);
  }

  Future<void> signOut() async {
    final yes = await showCarbonDialog<bool>(
      context: context,
      builder: (ctx) => CarbonDialog(
        title: Text(w.signOutMessage),
        actions: [
          CarbonButton.text(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(w.cancel),
          ),
          CarbonButton.primary(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(w.signOut),
          ),
        ],
      ),
    );
    if (yes == true && mounted) c.signIn(false);
  }

  /// A preference row: the value at its end; pressed, the choices as radio
  /// keys in a sheet (a dialog from 600), committed with Apply.
  Widget Function(bool rule) _choice<T>({
    required String label,
    required T value,
    required List<T> options,
    required String Function(T) labelOf,
    required ValueChanged<T> onChanged,
  }) =>
      (rule) => Semantics(
        button: true,
        label: label,
        value: labelOf(value),
        excludeSemantics: true,
        child: CarbonListTile(
          title: Text(label),
          value: labelOf(value),
          onTap: () async {
            var picked = value;
            final chosen = await _raise<T>(
              context: context,
              cancel: w.cancel,
              title: label,
              builder: (_) => _Pick<T>(
                label: label,
                options: options,
                labelOf: labelOf,
                initial: value,
                onChanged: (v) => picked = v,
              ),
              actions: (close) => [
                CarbonButton.primary(
                  onPressed: () => close(picked),
                  child: Text(w.apply),
                ),
              ],
            );
            if (chosen != null && mounted) onChanged(chosen);
          },
        ),
      );

  Widget settings() {
    final p = c.settings;
    final danger = theme.colors.supportError;
    final account = _group(w.account, [
      (rule) => CarbonListTile(
        leading: _Avatar(id: 'maya', name: c.personName('maya')),
        title: Text(c.personName('maya')),
        subtitle: Text(w.teamName),
      ),
      // It asks first; it opens no page.
      (rule) => Semantics(
        button: true,
        label: w.signOut,
        excludeSemantics: true,
        child: CarbonListTile(
          leading: _Lead(child: Icon(CarbonIcons.logout, color: danger)),
          title: Text(w.signOut),
          onTap: signOut,
        ),
      ),
    ]);
    final prefs = _group(w.preferences, [
      _choice<Appearance>(
        label: w.appearance,
        value: p.appearance,
        options: Appearance.values,
        labelOf: w.appearanceName,
        onChanged: (v) => p.update(() => p.appearance = v),
      ),
      _choice<double>(
        label: w.textSize,
        value: p.scale ?? 0,
        options: const [0, 1, 1.5, 2],
        labelOf: (n) => n == 0 ? w.system : w.percent(n),
        onChanged: (v) => p.update(() => p.scale = v == 0 ? null : v),
      ),
      _choice<StintLanguage>(
        label: w.languageLabel,
        value: p.language,
        options: StintLanguage.values,
        labelOf: (l) => l.nativeName,
        onChanged: (v) => p.update(() => p.language = v),
      ),
      _choice<bool>(
        label: w.density,
        value: p.compact,
        options: const [false, true],
        labelOf: (compact) => compact ? w.compact : w.standard,
        onChanged: (v) => p.update(() => p.compact = v),
      ),
    ]);
    final target = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CarbonSectionHeader(Text(w.weekTarget)),
        CarbonRulerPicker(
          value: p.weekTarget / 60,
          min: 5,
          max: 60,
          majorEvery: 5,
          format: (hours, _) => w.duration((hours * 60).round()),
          semanticLabel: w.weekTarget,
          onChanged: (hours) =>
              p.update(() => p.weekTarget = (hours * 60).round()),
        ),
      ],
    );
    final mac = stintCommandKey;
    Widget keys(String key) => Semantics(
      label: mac ? 'Command $key' : 'Control $key',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: CarbonSpacing.spacing02,
        children: [CarbonKbd(Text(mac ? 'Cmd' : 'Ctrl')), CarbonKbd(Text(key))],
      ),
    );
    final shortcuts = _group(w.commands, [
      (rule) => CarbonListTile(title: Text(w.findCommand), trailing: keys('K')),
      (rule) => CarbonListTile(title: Text(w.save), trailing: keys('S')),
    ]);
    final about = _group(w.about, [
      (rule) => CarbonListTile(
        title: Text(w.aboutDetail),
        leading: const _Lead(child: Icon(CarbonIcons.information)),
      ),
    ]);
    return CarbonScreen(
      topBar: CarbonAppBar(title: Text(w.settings), actions: [command]),
      maxWidth: _measure,
      body: LayoutBuilder(
        builder: (_, box) => box.maxWidth >= 760
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CarbonSpacing.spacing07,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: CarbonSpacing.spacing06,
                      children: [account, target, about],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: CarbonSpacing.spacing06,
                      children: [prefs, shortcuts],
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CarbonSpacing.spacing06,
                children: [
                  account,
                  prefs,
                  target,
                  // A phone has no keyboard to press them on.
                  if (MediaQuery.sizeOf(context).width >= 600) shortcuts,
                  about,
                ],
              ),
      ),
    );
  }
}

/// A preference's choices as radio keys, and Apply under them.
class _Pick<T> extends StatefulWidget {
  const _Pick({
    required this.label,
    required this.options,
    required this.labelOf,
    required this.initial,
    required this.onChanged,
  });
  final String label;
  final List<T> options;
  final String Function(T) labelOf;
  final T initial;
  final ValueChanged<T> onChanged;

  @override
  State<_Pick<T>> createState() => _PickState<T>();
}

class _PickState<T> extends State<_Pick<T>> {
  late T chosen = widget.initial;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CarbonSpacing.spacing06,
    children: [
      CarbonRadioGroup<T>(
        semanticLabel: widget.label,
        options: widget.options,
        groupValue: chosen,
        labelOf: widget.labelOf,
        onChanged: (v) {
          setState(() => chosen = v);
          widget.onChanged(v);
        },
      ),
    ],
  );
}

class _EntrySheet extends StatefulWidget {
  const _EntrySheet(this.model, {super.key});
  final StintController model;
  @override
  State<_EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends State<_EntrySheet> {
  late final d = EntryDraft(
    widget.model.week == mondayOf(studyToday) ? studyToday : widget.model.week,
  );

  /// Saves the entry, or shows what it still needs.
  bool add() => widget.model.addEntry(d);

  @override
  void dispose() {
    d.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: d,
    builder: (ctx, _) {
      final c = widget.model,
          w = c.words,
          errors = d.submitted ? d.errors(w) : const <String, String>{};
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CarbonSpacing.spacing05,
        children: [
          CarbonDateTimePicker(
            labelText: w.starts,
            value: d.startsAt,
            firstDate: DateTime(2020),
            lastDate: DateTime(2040, 12, 31),
            currentDate: studyToday,
            errorText: errors['start'],
            onChanged: d.setStart,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _clock(w.ends, d.end, (v) => d.update(() => d.end = v)),
          ),
          if (errors['end'] case final error?) _FieldError(error),
          CarbonSelect<String>(
            labelText: w.project,
            value: d.project,
            items: [
              for (final p in projects)
                CarbonSelectItem(value: p.id, label: w.text(p.name)),
            ],
            onChanged: (v) => d.update(() => d.project = v),
          ),
          CarbonTextField(
            labelText: w.note,
            hintText: w.noteHint,
            errorText: errors['note'],
            minLines: 2,
            maxLines: 5,
            onChanged: (v) => d.update(() => d.note = v),
          ),
        ],
      );
    },
  );
}

/// Carbon's time picker for a minute of the day, called [label].
Widget _clock(String label, int minute, ValueChanged<int> onChanged) =>
    CarbonTimeField(
      labelText: label,
      value: CarbonTime(hour: minute ~/ 60, minute: minute % 60),
      onChanged: (v) {
        if (v != null) onChanged(v.hour * 60 + v.minute);
      },
    );
