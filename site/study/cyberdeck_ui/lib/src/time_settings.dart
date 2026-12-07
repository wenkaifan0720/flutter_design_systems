part of '../stint_cyberdeck.dart';

extension _TimeAndSettings on _WorkspaceState {
  /// A titled group of rows: its heading, then the rows in one data frame.
  Widget _group(String header, List<Widget Function(bool rule)> rows) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CyberdeckSectionHeader(title: Text(header)),
      CyberdeckDataFrame(
        children: [
          for (final (i, row) in rows.indexed) row(i < rows.length - 1),
        ],
      ),
    ],
  );

  Widget time() {
    final week = c.week;
    final days = List.generate(7, (i) => addDays(week, i));
    final entries = c.entriesFor(week);
    final range = w.weekRange(week);
    final type = theme.textTheme, colors = theme.colors;
    // The week's readout: its switcher, its total in big figures, its chart
    // in a cut tile, and the deck's fill key to log more.
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CyberdeckSpacing.medium,
      children: [
        Row(
          spacing: CyberdeckSpacing.small,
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
                      final style = type.label;
                      final width = TextPainter.computeWidth(
                        text: TextSpan(text: range, style: style),
                        textDirection: Directionality.of(ctx),
                        textScaler: MediaQuery.textScalerOf(ctx),
                      );
                      final compact = w.weekRange(week, compact: true);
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
            glyphKey(
              LucideIcons.chevronRightDir,
              w.nextWeek,
              () => c.shiftWeek(1),
            ),
          ],
        ),
        const CyberdeckDivider(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CyberdeckSpacing.tight,
          children: [
            Text(
              w.weekTotal.toUpperCase(),
              style: type.caption.copyWith(color: colors.textMuted),
            ),
            Text(
              w.duration(c.totalMinutes(week)),
              style: type.display.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        // An empty week has nothing to chart; the empty state beside it
        // says so instead.
        if (entries.isNotEmpty) weekChart(week),
        CyberdeckButton.primary(
          icon: const Icon(LucideIcons.plus),
          onPressed: addTime,
          child: Text(w.addEntry),
        ),
      ],
    );
    final ledger = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CyberdeckSpacing.large,
      children: [
        if (entries.isEmpty)
          CyberdeckEmptyState(
            icon: Icon(LucideIcons.clock),
            title: Text(w.noEntries),
          ),
        for (final day in days.reversed)
          if (entries.where((e) => e.date == day).toList() case final list
              when list.isNotEmpty)
            _group('${w.weekday(day)}${w.dot}${w.shortDate(day)}', [
              for (final e in list)
                (rule) => CyberdeckListTile(
                  leading: _Lead(child: _ProjectMark(project: e.project)),
                  title: Text(w.text(e.note)),
                  subtitle: Text(
                    '${w.clock(e.start)}–${w.clock(e.end)}${w.dot}${c.projectName(e.project)}',
                    maxLines: 2,
                  ),
                  trailing: Text(
                    w.duration(e.end - e.start),
                    style: type.mono.copyWith(color: colors.text),
                  ),
                  showRule: rule,
                ),
            ]),
      ],
    );
    return CyberdeckScreen(
      topBar: CyberdeckAppBar(title: Text(w.time), actions: [command]),
      maxWidth: _measure,
      body: dataBody(
        () => LayoutBuilder(
          builder: (_, box) => box.maxWidth >= 760
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: CyberdeckSpacing.extraLarge,
                  children: [
                    Expanded(flex: 2, child: summary),
                    Expanded(flex: 3, child: ledger),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: CyberdeckSpacing.large,
                  children: [summary, ledger],
                ),
        ),
      ),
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
        child: CyberdeckBarChart(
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
    final saved = await _raise<bool>(
      context: context,
      cancel: w.cancel,
      title: w.addEntry,
      builder: (_) => _EntrySheet(c),
    );
    if (saved == true && mounted) {
      showCyberdeckToast(context, Text(w.entrySaved));
    }
  }

  Future<void> signOut() async {
    final yes = await showCyberdeckDialog<bool>(
      context: context,
      builder: (ctx) => CyberdeckDialog(
        title: Text(w.signOutMessage),
        isDestructiveAction: true,
        actions: [
          CyberdeckButton.text(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(w.cancel),
          ),
          CyberdeckButton.primary(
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
        child: CyberdeckListTile(
          title: Text(label),
          trailing: Text(labelOf(value), style: theme.textTheme.secondary),
          showRule: rule,
          onTap: () async {
            final chosen = await _raise<T>(
              context: context,
              cancel: w.cancel,
              title: label,
              builder: (_) => _Pick<T>(
                label: label,
                apply: w.apply,
                options: options,
                labelOf: labelOf,
                initial: value,
              ),
            );
            if (chosen != null && mounted) onChanged(chosen);
          },
        ),
      );

  Widget settings() {
    final p = c.settings;
    final danger = theme.colors.danger;
    final account = _group(w.account, [
      (rule) => CyberdeckListTile(
        leading: _Avatar(id: 'maya', name: c.personName('maya')),
        title: Text(c.personName('maya')),
        subtitle: Text(w.teamName),
        showRule: rule,
      ),
      // It asks first; it opens no page.
      (rule) => Semantics(
        button: true,
        label: w.signOut,
        excludeSemantics: true,
        child: CyberdeckListTile(
          leading: _Lead(child: Icon(LucideIcons.logOutDir, color: danger)),
          title: Text(w.signOut, style: TextStyle(color: danger)),
          showRule: rule,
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
    final mac = modifier == '⌘';
    Widget keys(String key) => Semantics(
      label: mac ? 'Command $key' : 'Control $key',
      excludeSemantics: true,
      child: CyberdeckKbd(keys: [mac ? 'Cmd' : 'Ctrl', key]),
    );
    final shortcuts = _group(w.commands, [
      (rule) => CyberdeckListTile(
        title: Text(w.findCommand),
        trailing: keys('K'),
        showRule: rule,
      ),
      (rule) => CyberdeckListTile(
        title: Text(w.save),
        trailing: keys('S'),
        showRule: rule,
      ),
    ]);
    final about = _group(w.about, [
      (rule) => CyberdeckListTile(
        title: Text(w.aboutDetail, maxLines: 4),
        leading: const _Lead(child: Icon(LucideIcons.info)),
        showRule: rule,
      ),
    ]);
    return CyberdeckScreen(
      topBar: CyberdeckAppBar(title: Text(w.settings), actions: [command]),
      maxWidth: _measure,
      body: LayoutBuilder(
        builder: (_, box) => box.maxWidth >= 760
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CyberdeckSpacing.extraLarge,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: CyberdeckSpacing.large,
                      children: [account, about],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: CyberdeckSpacing.large,
                      children: [prefs, shortcuts],
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CyberdeckSpacing.large,
                children: [
                  account,
                  prefs,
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
    required this.apply,
    required this.options,
    required this.labelOf,
    required this.initial,
  });
  final String label, apply;
  final List<T> options;
  final String Function(T) labelOf;
  final T initial;

  @override
  State<_Pick<T>> createState() => _PickState<T>();
}

class _PickState<T> extends State<_Pick<T>> {
  late T chosen = widget.initial;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CyberdeckSpacing.large,
    children: [
      CyberdeckRadioGroup<T>(
        semanticLabel: widget.label,
        options: widget.options,
        groupValue: chosen,
        labelOf: widget.labelOf,
        onChanged: (v) => setState(() => chosen = v),
      ),
      CyberdeckButton.primary(
        onPressed: () => Navigator.pop(context, chosen),
        child: Text(widget.apply),
      ),
    ],
  );
}

class _EntrySheet extends StatefulWidget {
  const _EntrySheet(this.model);
  final StintController model;
  @override
  State<_EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends State<_EntrySheet> {
  late final d = EntryDraft(
    widget.model.week == mondayOf(studyToday) ? studyToday : widget.model.week,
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
      final c = widget.model,
          w = c.words,
          errors = d.submitted ? d.errors(w) : const <String, String>{};
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CyberdeckSpacing.regular,
        children: [
          CyberdeckDatePicker(
            labelText: w.date,
            value: d.date,
            firstDate: DateTime(2020),
            lastDate: DateTime(2040, 12, 31),
            onChanged: (v) {
              if (v != null) d.update(() => d.date = calendarDay(v));
            },
          ),
          CyberdeckDataFrame(
            children: [
              _ClockRow(
                words: w,
                label: w.start,
                minute: d.start,
                onChanged: (v) => d.update(() => d.start = v),
              ),
              _ClockRow(
                words: w,
                label: w.end,
                minute: d.end,
                rule: false,
                onChanged: (v) => d.update(() => d.end = v),
              ),
            ],
          ),
          if (errors['end'] case final error?)
            CyberdeckFieldMessage(errorText: error),
          CyberdeckSelect<String>(
            labelText: w.project,
            value: d.project,
            items: [
              for (final p in projects)
                CyberdeckSelectItem(value: p.id, label: Text(w.text(p.name))),
            ],
            onChanged: (v) => d.update(() => d.project = v),
          ),
          CyberdeckTextField(
            labelText: w.note,
            hintText: w.noteHint,
            errorText: errors['note'],
            minLines: 2,
            maxLines: 5,
            onChanged: (v) => d.update(() => d.note = v),
          ),
          CyberdeckButton.primary(
            icon: const Icon(LucideIcons.plus),
            onPressed: () {
              if (c.addEntry(d)) Navigator.pop(ctx, true);
            },
            child: Text(w.addEntry),
          ),
        ],
      );
    },
  );
}
