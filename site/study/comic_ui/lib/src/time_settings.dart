part of '../stint_comic.dart';

extension _TimeAndSettings on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    final tabs = ComicTabBar(
      semanticLabel: w.time,
      selectedIndex: view.index,
      onTap: (i) => c.showTime(TimeView.values[i]),
      tabs: [for (final v in TimeView.values) w.timeView(v)],
    );
    return ComicScaffold(
      topBar: ComicAppBar(title: Text(w.time), actions: [commands]),
      body: data(
        () => LayoutBuilder(
          builder: (_, box) {
            final wide = box.maxWidth >= 760;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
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
                    half: wide ? (box.maxWidth - 12) / 2 : null,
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
        icon(ComicGlyphs.chevronLeft, w.previousWeek, () => c.shiftWeek(-1)),
        Expanded(
          child: Semantics(
            label: range,
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (ctx, box) {
                  final style = t.type.title;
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
        icon(ComicGlyphs.chevronRight, w.nextWeek, () => c.shiftWeek(1)),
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
          spacing: 12,
          children: [
            Expanded(flex: flex.$1, child: leading),
            Expanded(flex: flex.$2, child: trailing),
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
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
    final gauge = ComicGauge(
      value: hours,
      max: full,
      semanticLabel: w.weekTotal,
      valueFormat: w.hoursFormat,
      semanticValue: w.ofTarget(total, target),
      size: 160 * scale.clamp(1, 1.6),
    );
    final goal = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(w.weekTarget, style: t.type.label),
        Text(w.duration(target), style: t.type.title),
        Text(w.toTarget(total, target), style: t.type.meta),
      ],
    );
    return ComicPanel(
      caption: Text(w.weekTotal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (scale > 1.4) ...[
            Center(child: gauge),
            goal,
          ] else
            Row(
              spacing: 12,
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
            child: ComicButton.filled(
              icon: const Icon(ComicGlyphs.add),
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
      return ComicPanel(child: ComicEmptyState(title: Text(w.noEntries)));
    }
    return ComicAccordion<DateTime>(
      expanded: c.openDays(week, all: wide),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final day in c.daysWorked(week))
          ComicDisclosure(
            value: day,
            title: Text.rich(
              TextSpan(
                text: w.dayHeading(day),
                children: [
                  TextSpan(
                    text:
                        '${large ? '\n' : w.dot}${w.duration(c.dailyMinutes(week)[day.weekday - 1])}',
                    style: TextStyle(
                      color: t.colors.textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, e)
                    in entries.where((e) => e.date == day).indexed)
                  ComicListTile(
                    title: Text(w.text(e.note)),
                    subtitle: Text(
                      '${w.clock(e.start)}–${w.clock(e.end)}${w.dot}${c.projectName(e.project)}${large ? '\n${w.duration(e.end - e.start)}' : ''}',
                    ),
                    trailing: large ? null : Text(w.duration(e.end - e.start)),
                    isFirst: i == 0,
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> addTime() async {
    final saved = await _raise<bool>(context, (_) => _Entry(c));
    if (saved == true && mounted) showComicSnackBar(context, w.entrySaved);
  }

  Widget settings() {
    final prefs = c.settings;
    return ComicScaffold(
      topBar: ComicAppBar(title: Text(w.settings), actions: [commands]),
      body: ComicSections(
        children: [
          ComicPanel(
            caption: Text(w.account),
            child: Row(
              spacing: 12,
              children: [
                ComicPerson.seeded(
                  c.personName('maya'),
                  isCurrentUser: true,
                  size: 46,
                ),
                Expanded(
                  child: ComicPanelHead(
                    StintTitle(c.personName('maya')),
                    sub: Text(w.teamName),
                  ),
                ),
              ],
            ),
          ),
          _Strip(
            first: ComicPanel(
              caption: Text(w.preferences),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  MergeSemantics(
                    child: ComicSelect(
                      labelText: w.appearance,
                      value: prefs.appearance,
                      options: [
                        for (final n in Appearance.values)
                          ComicSelectOption(n, w.appearanceName(n)),
                      ],
                      onChanged: (n) =>
                          prefs.update(() => prefs.appearance = n),
                    ),
                  ),
                  MergeSemantics(
                    child: ComicSelect<double>(
                      labelText: w.textSize,
                      value: prefs.scale ?? 0,
                      options: [
                        ComicSelectOption(0, w.system),
                        for (final n in [1.0, 1.5, 2.0])
                          ComicSelectOption(n, w.percent(n)),
                      ],
                      onChanged: (n) =>
                          prefs.update(() => prefs.scale = n == 0 ? null : n),
                    ),
                  ),
                  MergeSemantics(
                    child: ComicSelect(
                      labelText: w.languageLabel,
                      value: prefs.language,
                      options: [
                        for (final l in StintLanguage.values)
                          ComicSelectOption(l, l.nativeName),
                      ],
                      onChanged: (n) => prefs.update(() => prefs.language = n),
                    ),
                  ),
                  MergeSemantics(
                    child: ComicSelect(
                      labelText: w.density,
                      value: prefs.compact,
                      options: [
                        ComicSelectOption(false, w.standard),
                        ComicSelectOption(true, w.compact),
                      ],
                      onChanged: (n) => prefs.update(() => prefs.compact = n),
                    ),
                  ),
                ],
              ),
            ),
            second: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                ComicPanel(
                  caption: Text(w.weekTarget),
                  child: ComicRulerPicker(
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
                ),
                ComicPanel(
                  caption: Text(w.about),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      Text(w.aboutDetail, style: t.type.body),
                      ComicButton(
                        icon: Icon(ComicGlyphs.signOut),
                        onPressed: () async {
                          final yes = await showComicDialog<bool>(
                            context,
                            builder: (ctx) => ComicDialog(
                              title: Text(w.signOut),
                              message: Text(w.signOutMessage),
                              actions: [
                                ComicButton(
                                  child: Text(w.cancel),
                                  onPressed: () => Navigator.pop(ctx, false),
                                ),
                                ComicButton.filled(
                                  child: Text(w.signOut),
                                  onPressed: () => Navigator.pop(ctx, true),
                                ),
                              ],
                            ),
                          );
                          if (yes == true && mounted) c.signIn(false);
                        },
                        child: Text(w.signOut),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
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
          errors = d.submitted ? d.errors(w) : const <String, String>{};
      return _Panel(
        title: w.addEntry,
        onClose: () => Navigator.pop(ctx),
        cancel: w.cancel,
        actions: [
          ComicButton.filled(
            icon: Icon(ComicGlyphs.check),
            onPressed: () {
              if (widget.c.addEntry(d)) Navigator.pop(ctx, true);
            },
            child: Text(w.addEntry),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            ComicDateTimePicker(
              labelText: w.starts,
              value: d.startsAt,
              firstDate: DateTime(2020),
              lastDate: DateTime(2040, 12, 31),
              currentDate: studyToday,
              errorText: errors['start'],
              onChanged: d.setStart,
            ),
            _ClockLine(
              label: w.ends,
              value: d.end,
              w: w,
              onChanged: (v) => d.update(() => d.end = v),
            ),
            if (errors['end'] case final err?)
              Semantics(
                liveRegion: true,
                child: Text(err, style: ctx.comicTheme.type.title),
              ),
            MergeSemantics(
              child: ComicSelect(
                labelText: w.project,
                value: d.project,
                options: [
                  for (final p in projects)
                    ComicSelectOption(p.id, w.text(p.name)),
                ],
                onChanged: (v) => d.update(() => d.project = v),
              ),
            ),
            _RequiredField(
              multiline: true,
              submitted: d.submitted,
              label: w.note,
              hint: w.noteHint,
              error: errors['note'],
              onChanged: (v) => d.update(() => d.note = v),
            ),
          ],
        ),
      );
    },
  );
}
