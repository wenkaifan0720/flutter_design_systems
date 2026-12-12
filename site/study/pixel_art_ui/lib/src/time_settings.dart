part of '../stint_pixel_art.dart';

extension _TimeAndSettings on _WorkspaceState {
  Widget time() {
    final week = c.week;
    final days = List.generate(7, (i) => addDays(week, i));
    final entries = c.entriesFor(week);
    final range = w.weekRange(week);
    // The days with entries, the latest first.
    final logged = [
      for (final day in days.reversed)
        if (entries.any((e) => e.date == day)) day,
    ];
    final type = theme.textTheme, colors = theme.colors;
    final large = em >= 1.2;
    final summary = PixelCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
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
                        final style = type.label.copyWith(color: colors.text);
                        final compact = w.weekRange(week, compact: true);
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
          ),
          const PixelGapY(5),
          const PixelDivider(),
          const PixelGapY(5),
          PixelText(
            w.weekTotal,
            style: type.caption.copyWith(color: colors.textMuted),
          ),
          const PixelGapY(1),
          PixelText(
            w.duration(c.totalMinutes(week)),
            style: type.display.copyWith(color: colors.text),
          ),
          // An empty week has nothing to chart; the ledger beside it says
          // so instead.
          if (entries.isNotEmpty) ...[const PixelGapY(5), weekChart(week)],
          const PixelGapY(6),
          PixelButton.primary(
            icon: const PixelIcon(PixelIcons.add),
            onPressed: addTime,
            child: Text(w.addEntry),
          ),
        ],
      ),
    );
    final ledger = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (entries.isEmpty)
          PixelStatusView(icon: PixelIcons.clock, title: Text(w.noEntries)),
        for (final (i, day) in logged.indexed) ...[
          if (i > 0) const PixelGapY(8),
          _Group(
            header: '${w.weekday(day)}${w.dot}${w.shortDate(day)}',
            rows: [
              for (final e in entries.where((e) => e.date == day))
                PixelListTile(
                  leading: _Lead(child: _ProjectCap(project: e.project)),
                  title: Text(w.text(e.note)),
                  // Large text gives the duration its own line.
                  subtitle: Text(
                    '${w.clock(e.start)}–${w.clock(e.end)}${w.dot}${c.projectName(e.project)}${large ? '\n${w.duration(e.end - e.start)}' : ''}',
                  ),
                  trailing: large
                      ? null
                      : PixelText(w.duration(e.end - e.start)),
                ),
            ],
          ),
        ],
      ],
    );
    return screen(
      w.time,
      actions: [command],
      scrolled(
        (width) => dataBody(
          () => grid.art(width) >= 760
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: summary),
                    const PixelGapX(12),
                    Expanded(flex: 3, child: ledger),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [summary, const PixelGapY(8), ledger],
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
    return Semantics(
      label: w.logged,
      value: values.join(w.listSeparator),
      child: ExcludeSemantics(
        child: PixelBarChart(
          labels: [for (final day in days) w.weekdayShort(day)],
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
    trailing: PixelText(
      labelOf(value),
      style: theme.textTheme.label.copyWith(color: theme.colors.textMuted),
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
                  Expanded(child: column([prefs, shortcuts])),
                ],
              )
            // A phone has no keyboard to press the shortcuts on.
            : column([account, prefs, if (!phone) shortcuts, about]),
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
      final grid = PixelGrid.of(ctx);
      PixelTime time(int minute) =>
          PixelTime(hour: minute ~/ 60, minute: minute % 60);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PixelDatePicker(
            labelText: w.date,
            value: d.date,
            firstDate: DateTime(2020),
            lastDate: DateTime(2040, 12, 31),
            currentDate: studyToday,
            onChanged: (v) {
              if (v != null) d.update(() => d.date = calendarDay(v));
            },
          ),
          const PixelGapY(5),
          LayoutBuilder(
            builder: (ctx, box) {
              final gap = grid.art(5);
              final width = box.maxWidth >= grid.art(200)
                  ? (box.maxWidth - gap) / 2
                  : box.maxWidth;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  SizedBox(
                    width: width,
                    child: PixelTimeField(
                      labelText: w.start,
                      value: time(d.start),
                      onChanged: (v) {
                        if (v != null) {
                          d.update(() => d.start = v.hour * 60 + v.minute);
                        }
                      },
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: PixelTimeField(
                      labelText: w.end,
                      value: time(d.end),
                      errorText: errors['end'],
                      onChanged: (v) {
                        if (v != null) {
                          d.update(() => d.end = v.hour * 60 + v.minute);
                        }
                      },
                    ),
                  ),
                ],
              );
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
