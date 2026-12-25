part of '../stint_pixel_art.dart';

extension _TimeAndSettings on _WorkspaceState {
  Widget time() => screen(
    w.time,
    actions: [command],
    scrolled((width) {
      final wide = grid.art(width) >= 760;
      final tabs = PixelTabBar(
        semanticLabel: w.time,
        expand: true,
        tabs: [
          for (final v in TimeView.values) PixelTab(label: Text(w.timeView(v))),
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
                const PixelGapX(12),
                SizedBox(
                  width: grid.art(large ? 215 : 160),
                  child: _weekSwitch(),
                ),
              ],
            )
          else ...[
            tabs,
            const PixelGapY(6),
            _weekSwitch(),
          ],
          const PixelGapY(6),
          dataBody(
            () => switch (c.timeView) {
              TimeView.report => _report(width, wide: wide),
              TimeView.timesheet when wide => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: _loggedCard()),
                  const PixelGapX(8),
                  Expanded(flex: 3, child: _entryDays(all: true)),
                ],
              ),
              TimeView.timesheet => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _loggedCard(),
                  const PixelGapY(8),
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
          PixelIcons.chevronStart,
          w.previousWeek,
          () => c.shiftWeek(-1),
        ),
        const PixelGapX(3),
        Expanded(
          child: Semantics(
            label: range,
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (ctx, box) {
                  final style = theme.textTheme.label.copyWith(
                    color: theme.colors.text,
                  );
                  final compact = w.weekRange(c.week, compact: true);
                  return PixelText(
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
        const PixelGapX(3),
        glyphKey(PixelIcons.chevronEnd, w.nextWeek, () => c.shiftWeek(1)),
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
    final gauge = PixelGauge(
      value: hours,
      max: scale,
      size: large ? 84 : 64,
      valueFormat: w.hoursFormat,
      semanticLabel: w.weekTotal,
      semanticValue: w.ofTarget(total, target),
    );
    final goal = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PixelText(
          w.weekTarget,
          style: type.caption.copyWith(color: colors.textMuted),
        ),
        const PixelGapY(1),
        PixelText(
          w.duration(target),
          style: type.title.copyWith(color: colors.text),
        ),
        const PixelGapY(2),
        PixelText(
          w.toTarget(total, target),
          style: type.caption.copyWith(color: colors.textMuted),
        ),
      ],
    );
    return PixelCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (large) ...[
            Center(child: gauge),
            const PixelGapY(4),
            goal,
          ] else
            Row(
              children: [
                gauge,
                const PixelGapX(8),
                Expanded(child: goal),
              ],
            ),
          // An empty week has nothing to chart; the days beside it say so
          // instead.
          if (c.entriesFor(week).isNotEmpty) ...[
            const PixelGapY(5),
            const PixelDivider(),
            const PixelGapY(5),
            weekChart(week),
          ],
          const PixelGapY(6),
          PixelTheme.withClampedTextScaling(
            maxScaleFactor: StintFit.scaleFor([w.addEntry], letters: 10),
            child: PixelButton.primary(
              icon: const PixelIcon(PixelIcons.add),
              onPressed: addTime,
              child: Text(w.addEntry),
            ),
          ),
        ],
      ),
    );
  }

  /// The week's entries, a fold for each day worked.
  Widget _entryDays({required bool all}) {
    final week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) {
      return PixelStatusView(icon: PixelIcons.clock, title: Text(w.noEntries));
    }
    // Large text gives each length, a day's and an entry's, its own line.
    String logged(DateTime day) =>
        w.duration(c.dailyMinutes(week)[day.weekday - 1]);
    return PixelAccordion<DateTime>(
      expanded: c.openDays(week, all: all),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final day in c.daysWorked(week))
          PixelDisclosure(
            value: day,
            title: Text(
              large
                  ? '${w.dayHeading(day)}\n${logged(day)}'
                  : w.dayHeading(day),
            ),
            trailing: large
                ? null
                : PixelText(
                    logged(day),
                    style: theme.textTheme.label.copyWith(
                      color: theme.colors.textMuted,
                    ),
                  ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in entries.where((e) => e.date == day))
                  PixelListTile(
                    leading: _Lead(child: _ProjectCap(project: e.project)),
                    title: Text(w.text(e.note)),
                    subtitle: Text(
                      '${w.clock(e.start)}–${w.clock(e.end)}${w.dot}${c.projectName(e.project)}${large ? '\n${w.duration(e.end - e.start)}' : ''}',
                    ),
                    // Chinese fills its lines to the end: clear of the
                    // project's name beside it.
                    trailing: large
                        ? null
                        : Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: w.language == StintLanguage.zh ? 8 : 0,
                            ),
                            child: PixelText(w.duration(e.end - e.start)),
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
        child: PixelBarChart(
          labels: [
            for (final day in days)
              large ? w.weekdayNarrow(day) : w.weekdayShort(day),
          ],
          series: [
            PixelChartSeries(w.logged, [for (final m in minutes) m / 60]),
          ],
          valueFormat: RawChartValueFormat.custom(
            (hours, _, _) => w.duration((hours * 60).round()),
          ),
          semanticLabel: w.logged,
          // The chart grows taller only to keep its plot as the labels grow.
          height: (80 * em.clamp(1.0, 1.6)).round(),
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
        PixelButton.primary(
          icon: const PixelIcon(PixelIcons.add),
          onPressed: () {
            if (entry.currentState?.add() ?? false) close(true);
          },
          child: Text(w.addEntry),
        ),
      ],
    );
    if (saved == true && mounted) showPixelToast(context, Text(w.entrySaved));
  }

  Future<void> signOut() async {
    final yes = await showPixelDialog<bool>(
      context: context,
      builder: (ctx) => PixelDialog(
        title: Text(w.signOutMessage),
        actions: [
          PixelButton.text(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(w.cancel),
          ),
          PixelButton.primary(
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
  }) => PixelListTile(
    title: Text(label),
    subtitle: large ? Text(labelOf(value)) : null,
    trailing: large
        ? null
        : PixelText(
            labelOf(value),
            style: theme.textTheme.label.copyWith(
              color: theme.colors.textMuted,
            ),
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
          PixelButton.primary(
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
    final mac = stintCommandKey;
    final account = _Group(
      header: w.account,
      rows: [
        PixelListTile(
          leading: _Lead(
            size: 24,
            child: PixelAvatar(initials: _initials(me), tone: _tone('maya')),
          ),
          title: Text(me),
          subtitle: Text(w.teamName),
        ),
        // It asks first; it opens no page.
        PixelListTile(
          leading: _Lead(
            size: 24,
            child: PixelIcon(PixelIcons.logOut, color: colors.dangerText),
          ),
          title: Text(w.signOut, style: TextStyle(color: colors.dangerText)),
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
          padding: EdgeInsets.all(grid.art(4)),
          child: PixelRulerPicker(
            value: p.weekTarget / 60,
            min: 5,
            max: 60,
            majorEvery: 5,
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
          PixelListTile(
            title: Text(label),
            trailing: PixelKbd.shortcut(
              context,
              SingleActivator(key, meta: mac, control: !mac),
            ),
          ),
      ],
    );
    final about = _Group(
      header: w.about,
      rows: [
        Padding(
          padding: EdgeInsets.all(grid.art(3)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PixelIcon(PixelIcons.info),
              const PixelGapX(4),
              Expanded(child: PixelText(w.aboutDetail)),
            ],
          ),
        ),
      ],
    );
    Widget column(List<Widget> groups) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, group) in groups.indexed) ...[
          if (i > 0) const PixelGapY(8),
          group,
        ],
      ],
    );
    return screen(
      w.settings,
      actions: [command],
      scrolled(
        (width) => grid.art(width) >= 760
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: column([account, about])),
                  const PixelGapX(12),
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
          if (i > 0) const PixelGapY(3),
          PixelRadio<T>(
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
          PixelDateTimePicker(
            labelText: w.starts,
            value: d.startsAt,
            firstDate: DateTime(2020),
            lastDate: DateTime(2040, 12, 31),
            currentDate: studyToday,
            errorText: errors['start'],
            onChanged: d.setStart,
          ),
          const PixelGapY(5),
          PixelTimeField(
            labelText: w.ends,
            value: PixelTime(hour: d.end ~/ 60, minute: d.end % 60),
            errorText: errors['end'],
            onChanged: (v) {
              if (v != null) d.update(() => d.end = v.hour * 60 + v.minute);
            },
          ),
          const PixelGapY(5),
          PixelSelect<String>(
            labelText: w.project,
            value: d.project,
            items: [
              for (final p in projects)
                PixelSelectItem(value: p.id, label: w.text(p.name)),
            ],
            onChanged: (v) => d.update(() => d.project = v),
          ),
          const PixelGapY(5),
          PixelTextField(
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
