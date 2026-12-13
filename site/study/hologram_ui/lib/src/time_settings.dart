part of '../stint_hologram.dart';

extension _TimeAndSettings on _WorkspaceState {
  /// A titled group of rows: its heading, then the rows on one plane.
  Widget _group(String header, List<Widget> rows) =>
      HologramListGroup(header: Text(header), children: rows);

  Widget time() {
    final view = c.timeView;
    final tabs = HologramTabs(
      semanticLabel: w.time,
      // Large text scrolls the tabs rather than cut their words.
      isScrollable: MediaQuery.textScalerOf(context).scale(1) > 1.4,
      selectedIndex: view.index,
      onChanged: (i) => c.showTime(TimeView.values[i]),
      tabs: [for (final v in TimeView.values) Text(w.timeView(v))],
    );
    return _Screen(
      topBar: HologramAppBar(title: Text(w.time), actions: [command]),
      maxWidth: _measure,
      body: dataBody(
        () => LayoutBuilder(
          builder: (_, box) {
            final wide = box.maxWidth >= 760;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _section,
              children: [
                if (wide)
                  Row(
                    spacing: 32,
                    children: [
                      Expanded(child: tabs),
                      SizedBox(width: 280, child: _weekSwitcher()),
                    ],
                  )
                else ...[
                  tabs,
                  _weekSwitcher(),
                ],
                switch (view) {
                  TimeView.timesheet => _timesheet(wide: wide),
                  TimeView.report => _report(
                    half: wide ? (box.maxWidth - _section) / 2 : null,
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
          spacing: _section,
          children: [
            Expanded(flex: flex.$1, child: leading),
            Expanded(flex: flex.$2, child: trailing),
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _section,
          children: [leading, trailing],
        );

  Widget _timesheet({required bool wide}) => _sides(
    _weekReadout(),
    _entryDays(wide: wide),
    wide: wide,
    flex: (2, 3),
  );

  /// The week's readout: its hours against their target, its chart, and the
  /// deck's fill key to log more.
  Widget _weekReadout() {
    final type = theme.textTheme, colors = theme.colors;
    final total = c.totalMinutes(c.week), target = c.settings.weekTarget;
    final (:hours, scale: full) = c.weekProgress;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final gauge = HologramGauge(
      value: hours,
      max: full,
      label: w.weekTotal,
      valueFormat: w.hoursFormat,
      semanticValue: w.ofTarget(total, target),
      size: 160 * scale.clamp(1, 1.6),
    );
    final goal = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(w.weekTarget, style: type.label.copyWith(color: colors.inkMuted)),
        Text(w.duration(target), style: type.heading),
        Text(w.toTarget(total, target), style: type.secondary),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        if (scale > 1.4) ...[
          Center(child: gauge),
          goal,
        ] else
          Row(
            spacing: _section,
            children: [
              gauge,
              Expanded(child: goal),
            ],
          ),
        // An empty week has nothing to chart; the empty state beside it
        // says so instead.
        if (total > 0) weekChart(c.week),
        HologramButton.primary(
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
    if (entries.isEmpty) {
      return HologramStatusView(
        icon: const Icon(LucideIcons.clock),
        title: Text(w.noEntries),
      );
    }
    return HologramAccordion<DateTime>(
      expanded: c.openDays(week, all: wide),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final day in c.daysWorked(week))
          HologramDisclosure(
            value: day,
            title: Text.rich(
              TextSpan(
                text: w.dayHeading(day),
                children: [
                  TextSpan(
                    text:
                        '${w.dot}${w.duration(c.dailyMinutes(week)[day.weekday - 1])}',
                    style: TextStyle(
                      color: colors.inkMuted,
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
                  HologramListRow(
                    leading: _Lead(child: _ProjectMark(project: e.project)),
                    title: Text(w.text(e.note)),
                    subtitle: Text(
                      '${w.clock(e.start)}–${w.clock(e.end)}${w.dot}${c.projectName(e.project)}',
                      maxLines: 2,
                    ),
                    trailing: Text(
                      w.duration(e.end - e.start),
                      style: type.body.copyWith(
                        color: colors.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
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
        child: HologramBarChart(
          labels: [for (final day in days) w.weekdayShort(day)],
          series: [
            HologramChartSeries(w.logged, [for (final m in minutes) m / 60]),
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
        HologramButton.primary(
          icon: const Icon(LucideIcons.plus),
          onPressed: () {
            if (entry.currentState?.add() ?? false) close(true);
          },
          child: Text(w.addEntry),
        ),
      ],
    );
    if (saved == true && mounted) {
      showHologramToast(context, Text(w.entrySaved));
    }
  }

  Future<void> signOut() async {
    final yes = await showHologramDialog<bool>(
      context: context,
      isAlert: true,
      builder: (ctx) => HologramDialog(
        title: Text(w.signOutMessage),
        actions: [
          HologramButton.text(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(w.cancel),
          ),
          HologramButton.primary(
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
  Widget _choice<T>({
    required String label,
    required T value,
    required List<T> options,
    required String Function(T) labelOf,
    required ValueChanged<T> onChanged,
  }) => Semantics(
    button: true,
    label: label,
    value: labelOf(value),
    excludeSemantics: true,
    child: HologramListRow(
      title: Text(label),
      trailing: Text(labelOf(value), style: theme.textTheme.secondary),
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
            HologramButton.primary(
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
      HologramListRow(
        leading: _Avatar(id: 'maya', name: c.personName('maya')),
        title: Text(c.personName('maya')),
        subtitle: Text(w.teamName),
      ),
      // It asks first; it opens no page.
      Semantics(
        button: true,
        label: w.signOut,
        excludeSemantics: true,
        child: HologramListRow(
          leading: _Lead(child: Icon(LucideIcons.logOutDir, color: danger)),
          title: Text(w.signOut, style: TextStyle(color: danger)),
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
    ]);
    final target = HologramListGroup(
      header: Text(w.weekTarget),
      children: [
        _Padded(
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: HologramSlider(
                  value: p.weekTarget / 60,
                  min: 5,
                  max: 60,
                  divisions: 55,
                  semanticLabel: w.weekTarget,
                  onChanged: (hours) =>
                      p.update(() => p.weekTarget = (hours * 60).round()),
                ),
              ),
              ExcludeSemantics(
                child: Text(
                  w.duration(p.weekTarget),
                  style: theme.textTheme.bodyStrong.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final mac = stintCommandKey;
    Widget keys(LogicalKeyboardKey key) => HologramKbd.shortcut(
      context,
      SingleActivator(key, meta: mac, control: !mac),
    );
    final shortcuts = _group(w.commands, [
      HologramListRow(
        title: Text(w.findCommand),
        trailing: keys(LogicalKeyboardKey.keyK),
      ),
      HologramListRow(
        title: Text(w.save),
        trailing: keys(LogicalKeyboardKey.keyS),
      ),
    ]);
    final about = _group(w.about, [
      HologramListRow(
        title: Text(w.aboutDetail, maxLines: 8),
        leading: const _Lead(child: Icon(LucideIcons.info)),
      ),
    ]);
    return _Screen(
      topBar: HologramAppBar(title: Text(w.settings), actions: [command]),
      maxWidth: _measure,
      body: LayoutBuilder(
        builder: (_, box) => box.maxWidth >= 760
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 32,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: _section,
                      children: [account, target, about],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: _section,
                      children: [prefs, shortcuts],
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _section,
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
    spacing: _section,
    children: [
      HologramRadioGroup<T>(
        semanticLabel: widget.label,
        options: [
          for (final o in widget.options)
            HologramRadioOption(value: o, label: widget.labelOf(o)),
        ],
        groupValue: chosen,
        onChanged: (v) {
          if (v == null) return;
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
        spacing: 16,
        children: [
          HologramField(
            labelText: w.starts,
            errorText: errors['start'],
            child: RawDateTimeField(
              value: d.startsAt,
              firstDate: DateTime(2020),
              lastDate: DateTime(2040, 12, 31),
              alwaysUse24HourFormat: true,
              semanticLabel: w.starts,
              runSpacing: 8,
              segmentBuilder: _segment,
              frameBuilder: _segmentFrame,
              onChanged: d.setStart,
            ),
          ),
          HologramField(
            errorText: errors['end'],
            child: _ClockField(
              label: w.ends,
              minute: d.end,
              onChanged: (v) => d.update(() => d.end = v),
            ),
          ),
          HologramSelect<String>(
            labelText: w.project,
            value: d.project,
            items: [
              for (final p in projects)
                HologramSelectItem(value: p.id, label: w.text(p.name)),
            ],
            onChanged: (v) => d.update(() => d.project = v),
          ),
          HologramTextField(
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
