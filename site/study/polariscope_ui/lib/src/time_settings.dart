part of '../stint_polariscope.dart';

extension _TimeAndSettings on _WorkspaceState {
  Widget time() => screen(
    w.time,
    actions: [command],
    scrolled((width) {
      final wide = width >= 760;
      final tabs = PolariscopeTabBar(
        semanticLabel: w.time,
        tabs: [
          for (final v in TimeView.values) PolariscopeTab(label: w.timeView(v)),
        ],
        selectedIndex: c.timeView.index,
        onChanged: (i) => c.showTime(TimeView.values[i]),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (wide)
            Row(
              children: [
                Expanded(child: tabs),
                const SizedBox(width: 24),
                SizedBox(width: 320.0, child: _weekSwitch()),
              ],
            )
          else ...[
            tabs,
            const SizedBox(height: 12),
            _weekSwitch(),
          ],
          const SizedBox(height: 12),
          dataBody(
            () => switch (c.timeView) {
              TimeView.report => _report(width, wide: wide),
              TimeView.timesheet when wide => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: _loggedCard()),
                  const SizedBox(width: 16),
                  Expanded(flex: 3, child: _entryDays(all: true)),
                ],
              ),
              TimeView.timesheet => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _loggedCard(),
                  const SizedBox(height: 16),
                  _entryDays(all: false),
                ],
              ),
            },
          ),
        ],
      );
    }),
  );

  Widget _weekSwitch() {
    final range = w.weekRange(c.week);
    return Row(
      children: [
        glyphKey(
          PolariscopeIcons.chevronStart,
          w.previousWeek,
          () => c.shiftWeek(-1),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Semantics(
            label: range,
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (ctx, box) {
                  final style = theme.textTheme.label.copyWith(
                    color: theme.colors.ink,
                  );
                  final compact = w.weekRange(c.week, compact: true);
                  return Text(
                    textWidth(ctx, range, style) <= box.maxWidth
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
        const SizedBox(width: 6),
        glyphKey(PolariscopeIcons.chevronEnd, w.nextWeek, () => c.shiftWeek(1)),
      ],
    );
  }

  /// The week's hours against their target, its days, and the key that logs
  /// more.
  Widget _loggedCard() {
    final week = c.week, total = c.totalMinutes(c.week);
    final target = c.settings.weekTarget;
    final (:hours, :scale) = c.weekProgress;
    final type = theme.textTheme, colors = theme.colors;
    final gauge = PolariscopeGauge(
      value: hours,
      max: scale,
      // Large enough for an hours reading to read inside its ticks.
      size: 160,
      valueFormat: w.hoursFormat,
      semanticLabel: w.weekTotal,
      semanticValue: w.ofTarget(total, target),
    );
    final goal = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(w.weekTarget, style: type.caption.copyWith(color: colors.inkSoft)),
        const SizedBox(height: 2),
        Text(w.duration(target), style: type.title.copyWith(color: colors.ink)),
        const SizedBox(height: 4),
        Text(
          w.toTarget(total, target),
          style: type.caption.copyWith(color: colors.inkSoft),
        ),
      ],
    );
    return PolariscopeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (large) ...[
            Center(child: gauge),
            const SizedBox(height: 8),
            goal,
          ] else
            Row(
              children: [
                gauge,
                const SizedBox(width: 16),
                Expanded(child: goal),
              ],
            ),
          // An empty week has nothing to chart; the days beside it say so
          // instead.
          if (c.entriesFor(week).isNotEmpty) ...[
            const SizedBox(height: 10),
            const PolariscopeDivider(),
            const SizedBox(height: 10),
            weekChart(week),
          ],
          const SizedBox(height: 12),
          PolariscopeButton.primary(
            icon: const PolariscopeIcon(PolariscopeIcons.plus),
            onPressed: addTime,
            child: Text(w.addEntry),
          ),
        ],
      ),
    );
  }

  /// The week's entries, a fold for each day worked.
  Widget _entryDays({required bool all}) {
    final week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) {
      return PolariscopeStatusView(
        icon: const PolariscopeIcon(PolariscopeIcons.clock),
        title: Text(w.noEntries),
      );
    }
    // Large text gives each length, a day's and an entry's, its own line.
    String logged(DateTime day) =>
        w.duration(c.dailyMinutes(week)[day.weekday - 1]);
    return PolariscopeAccordion<DateTime>(
      multiple: true,
      expanded: c.openDays(week, all: all),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final day in c.daysWorked(week))
          PolariscopeDisclosure(
            value: day,
            title: Text(
              large
                  ? '${w.dayHeading(day)}\n${logged(day)}'
                  : w.dayHeading(day),
            ),
            trailing: large
                ? null
                : Text(
                    logged(day),
                    style: theme.textTheme.label.copyWith(
                      color: theme.colors.inkSoft,
                    ),
                  ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in entries.where((e) => e.date == day))
                  PolariscopeListTile(
                    leading: _Lead(child: _ProjectCap(project: e.project)),
                    title: Text(w.text(e.note)),
                    subtitle: Text(
                      '${w.clock(e.start)}–${w.clock(e.end)}${w.dot}${c.projectName(e.project)}${large ? '\n${w.duration(e.end - e.start)}' : ''}',
                    ),
                    // On the day's total: the header's chevron (a gap and the
                    // glyph) less the row's deeper inset, so the lengths read
                    // as a column.
                    trailing: large
                        ? null
                        : Padding(
                            padding: const EdgeInsetsDirectional.only(end: 12),
                            child: Text(w.duration(e.end - e.start)),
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
    return Semantics(
      label: w.logged,
      value: values.join(w.listSeparator),
      child: ExcludeSemantics(
        child: PolariscopeBarChart(
          categories: [for (final day in days) w.weekdayShort(day)],
          series: [
            PolariscopeChartSeries(
              label: w.logged,
              points: [
                for (final (i, m) in minutes.indexed)
                  PolariscopeChartPoint(i.toDouble(), m / 60),
              ],
            ),
          ],
          formatY: (hours) => w.duration((hours * 60).round()),
          semanticLabel: w.logged,
          // The chart grows taller only to keep its plot as the labels grow.
          height: 160 * em.clamp(1.0, 1.6),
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
        PolariscopeButton.primary(
          icon: const PolariscopeIcon(PolariscopeIcons.plus),
          onPressed: () {
            if (entry.currentState?.add() ?? false) close(true);
          },
          child: Text(w.addEntry),
        ),
      ],
    );
    if (saved == true && mounted) {
      showPolariscopeToast(context, Text(w.entrySaved));
    }
  }

  Future<void> signOut() async {
    final yes = await showPolariscopeDialog<bool>(
      context: context,
      builder: (ctx) => PolariscopeDialog(
        title: Text(w.signOutMessage),
        actions: [
          PolariscopeButton.text(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(w.cancel),
          ),
          PolariscopeButton.primary(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(w.signOut),
          ),
        ],
      ),
    );
    if (yes == true && mounted) c.signIn(false);
  }

  /// A preference row: its value at the end; pressed, the choices as radio
  /// buttons in a sheet (a dialog from 600), committed with Apply.
  Widget _choice<T>({
    required String label,
    required T value,
    required List<T> options,
    required String Function(T) labelOf,
    required ValueChanged<T> onChanged,
  }) => PolariscopeListTile(
    title: Text(label),
    subtitle: large ? Text(labelOf(value)) : null,
    trailing: large
        ? null
        : Text(
            labelOf(value),
            style: theme.textTheme.label.copyWith(color: theme.colors.inkSoft),
          ),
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
          PolariscopeButton.primary(
            onPressed: () => close(picked),
            child: Text(w.apply),
          ),
        ],
      );
      if (chosen != null && mounted) onChanged(chosen);
    },
  );

  Widget settings() {
    final p = c.settings, colors = theme.colors;
    final me = c.personName('maya');
    final account = _Group(
      header: w.account,
      rows: [
        PolariscopeListTile(
          leading: _Lead(
            size: 24,
            child: PolariscopeAvatar(initials: _initials(me)),
          ),
          title: Text(me),
          subtitle: Text(w.teamName),
        ),
        // It asks first; it opens no page.
        PolariscopeListTile(
          leading: _Lead(
            size: 24,
            child: PolariscopeIcon(
              PolariscopeIcons.logOut,
              color: colors.danger,
            ),
          ),
          title: Text(w.signOut, style: TextStyle(color: colors.danger)),
          onTap: signOut,
        ),
      ],
    );
    final prefs = _Group(
      header: w.preferences,
      rows: [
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
      ],
    );
    final target = _Group(
      header: w.weekTarget,
      rows: [
        Padding(
          padding: EdgeInsets.all(8.0),
          child: PolariscopeRulerPicker(
            value: p.weekTarget / 60,
            min: 5,
            max: 60,
            // In larger text every other number, so that none meets the
            // next.
            majorEvery: MediaQuery.textScalerOf(context).scale(1) > 1.15
                ? 10
                : 5,
            format: (hours, _) => w.duration((hours * 60).round()),
            semanticLabel: w.weekTarget,
            onChanged: (hours) =>
                p.update(() => p.weekTarget = (hours * 60).round()),
          ),
        ),
      ],
    );
    final shortcuts = _Group(
      header: w.commands,
      rows: [
        for (final (label, key) in [
          (w.findCommand, LogicalKeyboardKey.keyK),
          (w.save, LogicalKeyboardKey.keyS),
        ])
          PolariscopeListTile(
            title: Text(label),
            // Each key its own cap: the platform's command key, then the
            // letter; heard as the whole shortcut.
            trailing: Semantics(
              label: shortcut(key),
              excludeSemantics: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  PolariscopeKbd(stintCommandKey ? '\u2318' : 'Ctrl'),
                  PolariscopeKbd(key.keyLabel),
                ],
              ),
            ),
          ),
      ],
    );
    final about = _Group(
      header: w.about,
      rows: [
        Padding(
          padding: EdgeInsets.all(6.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PolariscopeIcon(PolariscopeIcons.info),
              const SizedBox(width: 8),
              Expanded(child: Text(w.aboutDetail)),
            ],
          ),
        ),
      ],
    );
    Widget column(List<Widget> groups) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, group) in groups.indexed) ...[
          if (i > 0) const SizedBox(height: 16),
          group,
        ],
      ],
    );
    return screen(
      w.settings,
      actions: [command],
      scrolled(
        (width) => width >= 760
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: column([account, about])),
                  const SizedBox(width: 24),
                  Expanded(child: column([prefs, target, shortcuts])),
                ],
              )
            // A phone has no keyboard to press the shortcuts on.
            : column([account, prefs, target, if (!phone) shortcuts, about]),
      ),
    );
  }
}

/// A preference's choices as radio buttons; Apply stands in the sheet's
/// footer or the dialog's actions.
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
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: widget.label,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, option) in widget.options.indexed) ...[
          if (i > 0) const SizedBox(height: 6),
          PolariscopeRadio<T>(
            value: option,
            groupValue: chosen,
            label: Text(widget.labelOf(option)),
            onChanged: (v) {
              if (v == null) return;
              setState(() => chosen = v);
              widget.onChanged(v);
            },
          ),
        ],
      ],
    ),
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

  @override
  void dispose() {
    d.dispose();
    super.dispose();
  }

  /// Adds the entry when it is whole; else its errors show.
  bool add() => widget.model.addEntry(d);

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
        children: [
          PolariscopeDateTimePicker(
            label: w.starts,
            value: d.startsAt,
            firstDate: DateTime(2020),
            lastDate: DateTime(2040, 12, 31),
            currentDate: studyToday,
            errorText: errors['start'],
            onChanged: d.setStart,
          ),
          const SizedBox(height: 10),
          PolariscopeTimeField(
            label: w.ends,
            value: PolariscopeTimeOfDay(hour: d.end ~/ 60, minute: d.end % 60),
            errorText: errors['end'],
            onChanged: (v) {
              if (v != null) d.update(() => d.end = v.hour * 60 + v.minute);
            },
          ),
          const SizedBox(height: 10),
          PolariscopeSelect<String>(
            label: w.project,
            value: d.project,
            items: [
              for (final p in projects)
                PolariscopeSelectItem(value: p.id, label: w.text(p.name)),
            ],
            onChanged: (v) => d.update(() => d.project = v),
          ),
          const SizedBox(height: 10),
          PolariscopeTextField(
            label: w.note,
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
