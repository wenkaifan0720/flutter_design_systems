part of '../stint_material_expressive.dart';

extension _TimeAndSettings on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    final tabs = ExpressiveTabBar(
      selectedIndex: view.index,
      onChanged: (i) => c.showTime(TimeView.values[i]),
      tabs: [
        for (final v in TimeView.values)
          ExpressiveTab(label: Text(w.timeView(v))),
      ],
    );
    return ExpressiveScaffold(
      topBar: ExpressiveAppBar(title: Text(w.time), actions: [commandKey]),
      body: data(
        () => LayoutBuilder(
          builder: (_, box) {
            final wide = box.maxWidth >= 760;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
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
                    half: wide ? (box.maxWidth - 16) / 2 : null,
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
        icon(
          ExpressiveSymbols.chevronLeft,
          w.previousWeek,
          () => c.shiftWeek(-1),
        ),
        Expanded(
          child: Semantics(
            label: range,
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (ctx, box) {
                  final style = theme.type.titleMedium;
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
        icon(ExpressiveSymbols.chevronRight, w.nextWeek, () => c.shiftWeek(1)),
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
          spacing: 16,
          children: [
            Expanded(flex: flex.$1, child: leading),
            Expanded(flex: flex.$2, child: trailing),
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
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
    final gauge = ExpressiveGauge(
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
        Text(
          w.weekTarget,
          style: theme.type.labelLarge.copyWith(
            color: theme.colors.onSurfaceVariant,
          ),
        ),
        Text(w.duration(target), style: theme.type.titleLargeEmphasized),
        Text(
          w.toTarget(total, target),
          style: theme.type.bodySmall.copyWith(
            color: theme.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
    return ExpressiveCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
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
          // An empty week has nothing to chart; the empty state beside it
          // says so instead.
          if (total > 0) chart(c.week),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ExpressiveFilledButton(
              icon: const Icon(ExpressiveSymbols.add),
              onPressed: addTime,
              child: Text(w.addEntry),
            ),
          ),
        ],
      ),
    );
  }

  /// The week's entries, a section for each day with its total.
  Widget _entryDays({required bool wide}) {
    final week = c.week, entries = c.entriesFor(week);
    final large = largeText(context);
    if (entries.isEmpty) {
      return ExpressiveEmptyState(
        icon: const Icon(ExpressiveSymbols.schedule),
        title: Text(w.noEntries),
      );
    }
    return ExpressiveAccordion<DateTime>(
      expanded: c.openDays(week, all: wide),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final day in c.daysWorked(week))
          ExpressiveDisclosure(
            value: day,
            title: Text(w.dayHeading(day)),
            subtitle: Text(w.duration(c.dailyMinutes(week)[day.weekday - 1])),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in entries.where((e) => e.date == day))
                  ExpressiveListTile(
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
    final entry = GlobalKey<_EntryState>();
    final saved = await _raise<bool>(
      context,
      (_, keys) => _Entry(c, key: entry, keys: keys),
      cancel: w.cancel,
      actions: (close) => [
        (
          label: w.addEntry,
          run: () {
            if (entry.currentState?.add() ?? false) close(true);
          },
        ),
      ],
    );
    if (saved == true && mounted) showExpressiveSnackBar(context, w.entrySaved);
  }

  Widget settings() {
    final prefs = c.settings;
    return ExpressiveScaffold(
      topBar: ExpressiveAppBar(title: Text(w.settings), actions: [commandKey]),
      body: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 2 * _settingsColumn + 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 18,
            children: [
              ExpressiveListSection(
                children: [
                  ExpressiveListTile(
                    title: Text(c.personName('maya')),
                    subtitle: Text(w.teamName),
                    leading: ExpressiveAvatar(name: c.personName('maya')),
                  ),
                ],
              ),
              _Heading(w.preferences),
              _Columns(
                breakpoint: 2 * _settingsColumn + 16,
                first: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    ExpressiveSelect(
                      labelText: w.appearance,
                      value: prefs.appearance,
                      options: [
                        for (final a in Appearance.values)
                          ExpressiveSelectOption(a, w.appearanceName(a)),
                      ],
                      onChanged: (v) =>
                          prefs.update(() => prefs.appearance = v),
                    ),
                    ExpressiveSelect<double>(
                      labelText: w.textSize,
                      value: prefs.scale ?? 0,
                      options: [
                        ExpressiveSelectOption(0, w.system),
                        for (final n in [1.0, 1.5, 2.0])
                          ExpressiveSelectOption(n, w.percent(n)),
                      ],
                      onChanged: (v) =>
                          prefs.update(() => prefs.scale = v == 0 ? null : v),
                    ),
                  ],
                ),
                second: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    ExpressiveSelect(
                      labelText: w.languageLabel,
                      value: prefs.language,
                      options: [
                        for (final l in StintLanguage.values)
                          ExpressiveSelectOption(l, l.nativeName),
                      ],
                      onChanged: (v) => prefs.update(() => prefs.language = v),
                    ),
                    ExpressiveSelect(
                      labelText: w.density,
                      value: prefs.compact,
                      options: [
                        ExpressiveSelectOption(false, w.standard),
                        ExpressiveSelectOption(true, w.compact),
                      ],
                      onChanged: (v) => prefs.update(() => prefs.compact = v),
                    ),
                  ],
                ),
              ),
              _Heading(w.weekTarget),
              ExpressiveRulerPicker(
                value: prefs.weekTarget / 60,
                min: 5,
                max: 60,
                majorEvery: 5,
                valueFormat: w.hoursFormat,
                semanticLabel: w.weekTarget,
                onChanged: (hours) =>
                    prefs.update(() => prefs.weekTarget = (hours * 60).round()),
              ),
              ExpressiveListSection(
                children: [
                  ExpressiveListTile(
                    title: Text(w.about),
                    subtitle: Text(w.aboutDetail),
                    leading: const ExpressiveIcon(ExpressiveSymbols.info),
                  ),
                ],
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ExpressiveOutlinedButton(
                  icon: Icon(ExpressiveSymbols.logout),
                  onPressed: () async {
                    final yes = await showExpressiveDialog<bool>(
                      context: context,
                      builder: (_) => ExpressiveDialog(
                        icon: Icon(ExpressiveSymbols.logout),
                        title: Text(w.signOut),
                        text: Text(w.signOutMessage),
                        actions: [
                          ExpressiveDialogAction(Text(w.cancel), value: false),
                          ExpressiveDialogAction(
                            Text(w.signOut),
                            value: true,
                            filled: true,
                          ),
                        ],
                      ),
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
  const _Entry(this.c, {super.key, this.keys});
  final StintController c;
  final Widget? keys;
  @override
  State<_Entry> createState() => _EntryState();
}

class _EntryState extends State<_Entry> {
  late final d = EntryDraft(
    widget.c.week == mondayOf(studyToday) ? studyToday : widget.c.week,
  );

  /// Saves the entry, or shows what it still needs.
  bool add() => widget.c.addEntry(d);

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
      return _Sheet(
        title: w.addEntry,
        children: [
          ExpressiveDateTimePicker(
            label: w.starts,
            value: d.startsAt,
            firstDate: DateTime(2020),
            lastDate: DateTime(2040, 12, 31),
            currentDate: studyToday,
            errorText: errors['start'],
            onChanged: d.setStart,
          ),
          ExpressiveListSection(
            children: [
              _ClockLine(
                label: w.ends,
                value: d.end,
                words: w,
                onChanged: (v) => d.update(() => d.end = v),
              ),
            ],
          ),
          if (errors['end'] case final error?)
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: TextStyle(color: ctx.expressiveTheme.colors.error),
              ),
            ),
          ExpressiveSelect(
            labelText: w.project,
            value: d.project,
            options: [
              for (final p in projects)
                ExpressiveSelectOption(p.id, w.text(p.name)),
            ],
            onChanged: (v) => d.update(() => d.project = v),
          ),
          ExpressiveTextArea(
            labelText: w.note,
            hintText: w.noteHint,
            errorText: errors['note'],
            onChanged: (v) => d.update(() => d.note = v),
          ),
          ?widget.keys,
        ],
      );
    },
  );
}

// A settings column: two of them, 16 apart, stand side by side.
const double _settingsColumn = 320;
