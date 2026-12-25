part of '../stint_lacquer.dart';

extension _TimeAndSettings on _WorkspaceState {
  /// A titled group of rows: its heading, then the rows in one list group.
  Widget _group(String header, List<Widget Function(bool rule)> rows) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LacquerSectionHeader(Text(header)),
      LacquerListGroup(
        children: [
          for (final (i, row) in rows.indexed) row(i < rows.length - 1),
        ],
      ),
    ],
  );

  Widget time() {
    final view = c.timeView;
    final tabs = LacquerTabBar<TimeView>(
      semanticLabel: w.time,
      value: view,
      onChanged: c.showTime,
      tabs: [
        for (final v in TimeView.values)
          LacquerSegment(value: v, label: Text(w.timeView(v))),
      ],
    );
    return LacquerScreen(
      topBar: LacquerAppBar(title: StintTitle(w.time), actions: [command]),
      maxWidth: _measure,
      body: dataBody(
        () => LayoutBuilder(
          builder: (_, box) {
            final wide = box.maxWidth >= 760;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: LacquerSpacing.large,
              children: [
                if (wide)
                  Row(
                    spacing: LacquerSpacing.extraLarge,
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
                        ? (box.maxWidth - LacquerSpacing.large) / 2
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
      spacing: LacquerSpacing.small,
      children: [
        glyphKey(
          LucideIcons.chevronLeftDir,
          w.previousWeek,
          () => c.shiftWeek(-1),
        ),
        Expanded(
          child: Semantics(
            label: range,
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (ctx, box) {
                  final style = theme.textTheme.label;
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
        glyphKey(LucideIcons.chevronRightDir, w.nextWeek, () => c.shiftWeek(1)),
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
          spacing: LacquerSpacing.large,
          children: [
            Expanded(flex: flex.$1, child: leading),
            Expanded(flex: flex.$2, child: trailing),
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: LacquerSpacing.large,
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
    final type = theme.textTheme, colors = theme.colors;
    final total = c.totalMinutes(c.week), target = c.settings.weekTarget;
    final (:hours, scale: full) = c.weekProgress;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final gauge = LacquerGauge(
      value: hours,
      max: full,
      label: w.weekTotal,
      valueFormat: w.hoursFormat,
      semanticValue: w.ofTarget(total, target),
      size: 160 * scale.clamp(1, 1.6),
    );
    final goal = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: LacquerSpacing.tight,
      children: [
        Text(
          w.weekTarget.toUpperCase(),
          style: type.label.copyWith(color: colors.textMuted),
        ),
        Text(w.duration(target), style: type.heading),
        Text(w.toTarget(total, target), style: type.secondary),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LacquerSpacing.medium,
      children: [
        if (scale > 1.4) ...[
          Center(child: gauge),
          goal,
        ] else
          Row(
            spacing: LacquerSpacing.large,
            children: [
              gauge,
              Expanded(child: goal),
            ],
          ),
        // An empty week has nothing to chart; the empty state beside it
        // says so instead.
        if (total > 0) weekChart(c.week),
        LacquerButton.primary(
          icon: const Icon(LucideIcons.plus),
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
      return LacquerStatusView(
        status: LacquerStatus.empty,
        icon: Icon(LucideIcons.clock),
        title: Text(w.noEntries),
      );
    }
    return LacquerAccordion<DateTime>(
      expanded: c.openDays(week, all: wide),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final day in c.daysWorked(week))
          LacquerDisclosure(
            value: day,
            title: Text(w.dayHeading(day)),
            subtitle: Text(w.duration(c.dailyMinutes(week)[day.weekday - 1])),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in entries.where((e) => e.date == day))
                  LacquerListTile(
                    leading: _Lead(child: _ProjectMark(project: e.project)),
                    title: Text(w.text(e.note)),
                    subtitle: Text(
                      '${w.clock(e.start)}–${w.clock(e.end)}${w.dot}${c.projectName(e.project)}${large ? '\n${w.duration(e.end - e.start)}' : ''}',
                    ),
                    // The duration in the reading face's figures: the look's
                    // figure face is its 38 display numerals.
                    trailing: large
                        ? null
                        : Text(
                            w.duration(e.end - e.start),
                            style: type.body.copyWith(
                              color: colors.text,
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
        child: LacquerBarChart(
          categories: [for (final day in days) w.weekdayShort(day)],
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
        LacquerButton.primary(
          icon: const Icon(LucideIcons.plus),
          onPressed: () {
            if (entry.currentState?.add() ?? false) close(true);
          },
          child: Text(w.addEntry),
        ),
      ],
    );
    if (saved == true && mounted) showLacquerToast(context, w.entrySaved);
  }

  Future<void> signOut() async {
    final yes = await showLacquerDialog<bool>(
      context: context,
      builder: (ctx) => LacquerDialog(
        title: Text(w.signOutMessage),
        actions: [
          LacquerButton.text(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(w.cancel),
          ),
          LacquerButton.primary(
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
        child: LacquerListTile(
          title: Text(label),
          subtitle: largeText(context) ? Text(labelOf(value)) : null,
          value: largeText(context) ? null : Text(labelOf(value)),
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
                LacquerButton.primary(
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
    final danger = theme.colors.danger;
    final account = _group(w.account, [
      (rule) => LacquerListTile(
        leading: _Avatar(id: 'maya', name: c.personName('maya')),
        title: Text(c.personName('maya')),
        subtitle: Text(w.teamName),
      ),
      // It asks first; it opens no page.
      (rule) => Semantics(
        button: true,
        label: w.signOut,
        excludeSemantics: true,
        child: LacquerListTile(
          leading: _Lead(child: Icon(LucideIcons.logOutDir, color: danger)),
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
        LacquerSectionHeader(Text(w.weekTarget)),
        LacquerRulerPicker(
          value: p.weekTarget / 60,
          min: 5,
          max: 60,
          majorEvery: 5,
          valueFormat: w.hoursFormat,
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
        spacing: LacquerSpacing.tight,
        children: [
          LacquerKbd(Text(mac ? 'Cmd' : 'Ctrl')),
          LacquerKbd(Text(key)),
        ],
      ),
    );
    final shortcuts = _group(w.commands, [
      (rule) =>
          LacquerListTile(title: Text(w.findCommand), trailing: keys('K')),
      (rule) => LacquerListTile(title: Text(w.save), trailing: keys('S')),
    ]);
    final about = _group(w.about, [
      (rule) => LacquerListTile(
        title: Text(w.aboutDetail),
        leading: const _Lead(child: Icon(LucideIcons.info)),
      ),
    ]);
    return LacquerScreen(
      topBar: LacquerAppBar(title: StintTitle(w.settings), actions: [command]),
      maxWidth: _measure,
      body: LayoutBuilder(
        builder: (_, box) => box.maxWidth >= 760
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: LacquerSpacing.extraLarge,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: LacquerSpacing.large,
                      children: [account, target, about],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: LacquerSpacing.large,
                      children: [prefs, shortcuts],
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: LacquerSpacing.large,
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
    spacing: LacquerSpacing.large,
    children: [
      LacquerRadioGroup<T>(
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
        spacing: LacquerSpacing.regular,
        children: [
          LacquerDateTimePicker(
            labelText: w.starts,
            value: d.startsAt,
            firstDate: DateTime(2020),
            lastDate: DateTime(2040, 12, 31),
            currentDate: studyToday,
            errorText: errors['start'],
            onChanged: d.setStart,
          ),
          // A well as Starts is, so the two times read as a pair.
          LacquerTimeField(
            labelText: w.ends,
            value: LacquerTime(hour: d.end ~/ 60, minute: d.end % 60),
            errorText: errors['end'],
            onChanged: (v) {
              if (v != null) d.update(() => d.end = v.hour * 60 + v.minute);
            },
          ),
          LacquerSelect<String>(
            labelText: w.project,
            value: d.project,
            items: [
              for (final p in projects)
                LacquerSelectItem(value: p.id, label: Text(w.text(p.name))),
            ],
            onChanged: (v) => d.update(() => d.project = v),
          ),
          LacquerTextField(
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
