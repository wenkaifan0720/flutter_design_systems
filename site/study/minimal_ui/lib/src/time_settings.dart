part of '../stint_minimal.dart';

extension _TimeAndPreferences on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    return MinimalScaffold(
      topBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MinimalAppBar(title: w.time, actions: [commandKey]),
          MinimalTabBar(
            tabs: [for (final v in TimeView.values) Text(w.timeView(v))],
            selectedIndex: view.index,
            onChanged: (i) => c.showTime(TimeView.values[i]),
            padding: MinimalInsets.gutter,
          ),
        ],
      ),
      body: dataBody(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: 7,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _weekKeys(),
                if (view == TimeView.timesheet)
                  MinimalButton(
                    icon: Icon(LucideIcons.plus),
                    onPressed: addTime,
                    child: Text(w.addEntry),
                  ),
              ],
            ),
            LayoutBuilder(
              builder: (ctx, box) {
                final width =
                    box.maxWidth / MediaQuery.textScalerOf(ctx).scale(1);
                return switch (view) {
                  TimeView.timesheet => _timesheet(wide: width >= 800),
                  TimeView.report => _report(
                    half: width >= 680 ? (box.maxWidth - 20) / 2 : null,
                  ),
                };
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _weekKeys() => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      // The arrows point away from the week: Lucide's glyphs don't turn with
      // the text, so right to left they swap.
      icon(
        w.arabic ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
        w.previousWeek,
        () => c.shiftWeek(-1),
      ),
      Text(
        '${w.shortDate(c.week)} – ${w.shortDate(addDays(c.week, 6))}',
        style: context.minimalTheme.h3,
      ),
      icon(
        w.arabic ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
        w.nextWeek,
        () => c.shiftWeek(1),
      ),
    ],
  );

  /// [leading] and [trailing] side by side where the page is wide, else one
  /// under the other.
  Widget _halves(
    Widget leading,
    Widget trailing, {
    required bool wide,
    (int, int) flex = (1, 1),
  }) => wide
      ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 20,
          children: [
            Expanded(flex: flex.$1, child: leading),
            Expanded(flex: flex.$2, child: trailing),
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [leading, trailing],
        );

  Widget _timesheet({required bool wide}) => _halves(
    _weekCard(),
    _entryDays(wide: wide),
    wide: wide,
    flex: (2, 3),
  );

  /// The week's hours against their target, over each day's.
  Widget _weekCard() {
    final t = context.minimalTheme;
    final week = c.week, daily = c.dailyMinutes(week);
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    final pressed = bar?.$1 == week ? bar!.$2 : null;
    final today = week == mondayOf(studyToday) ? studyToday.weekday - 1 : null;
    final lit =
        pressed ??
        today ??
        daily.indexOf(daily.reduce((a, b) => a > b ? a : b));
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final (:hours, scale: full) = c.weekProgress;
    final gauge = MinimalGauge(
      value: hours,
      max: full,
      label: w.weekTotal,
      valueFormat: w.hoursFormat,
      semanticValue: w.ofTarget(total, target),
      size: 148 * scale.clamp(1, 1.6),
    );
    final goal = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(w.weekTarget, style: t.label),
        Text(w.duration(target), style: t.h2),
        Text(
          w.toTarget(total, target),
          style: t.bodySmall.copyWith(color: t.mutedForeground),
        ),
      ],
    );
    return MinimalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          if (scale > 1.4) ...[
            gauge,
            goal,
          ] else
            Row(
              spacing: 20,
              children: [
                gauge,
                Expanded(child: goal),
              ],
            ),
          // One day's figure, on a line of its own at any text size: the
          // bar pressed, else today's, else the week's longest.
          Text(
            '${w.weekday(addDays(week, lit))}${w.dot}${w.duration(daily[lit])}',
            style: t.label.copyWith(color: t.mutedForeground),
          ),
          MinimalBarChart(
            [for (final n in daily) n / 60],
            labels: [
              for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i)),
            ],
            semanticLabel: w.logged,
            format: (hours) => w.duration((hours * 60).round()),
            highlight: lit,
            onBarPressed: (i) => readBar(week, i),
          ),
        ],
      ),
    );
  }

  /// The week's entries, a section for each day with its total.
  Widget _entryDays({required bool wide}) {
    final t = context.minimalTheme;
    final week = c.week, entries = c.entriesFor(week);
    return MinimalSection(
      title: w.entries,
      child: entries.isEmpty
          ? MinimalEmptyState(
              icon: Icon(LucideIcons.timer),
              title: Text(w.noEntries),
            )
          : MinimalAccordion<DateTime>(
              expanded: c.openDays(week, all: wide),
              onExpansionChanged: (days) => c.unfoldDays(week, days),
              children: [
                for (final day in c.daysWorked(week))
                  MinimalDisclosure(
                    value: day,
                    title: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: w.dayHeading(day)),
                          TextSpan(
                            text:
                                '${w.dot}${w.duration(c.dailyMinutes(week)[day.weekday - 1])}',
                            style: TextStyle(
                              color: t.mutedForeground,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    child: MinimalListSection(
                      gutter: false,
                      children: [
                        for (final e in entries.where((e) => e.date == day))
                          MinimalListTile(
                            title: Text(w.text(e.note)),
                            subtitle: Text(
                              '${w.clock(e.start)}–${w.clock(e.end)}${w.dot}${c.projectName(e.project)}',
                            ),
                            meta: Text(w.duration(e.end - e.start)),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  Future<void> addTime() async {
    final saved = await _raise<bool>(
      context,
      title: w.addEntry,
      builder: (_) => SingleChildScrollView(child: _EntryForm(c)),
    );
    if (saved == true && mounted) showMinimalSnackBar(context, w.entrySaved);
  }

  Widget settings() {
    final prefs = c.settings, t = context.minimalTheme;
    return MinimalScaffold(
      topBar: MinimalAppBar(title: w.settings, actions: [commandKey]),
      // On the page's start line, as the task form stands.
      body: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 22,
            children: [
              MinimalListSection(
                gutter: false,
                children: [
                  MinimalListTile(
                    leading: MinimalAvatar(c.personName('maya'), size: 36),
                    title: Text(c.personName('maya')),
                    subtitle: Text(w.teamName),
                  ),
                ],
              ),
              MinimalSection(
                title: w.preferences,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    MinimalSelect(
                      labelText: w.appearance,
                      value: prefs.appearance,
                      options: [
                        for (final a in Appearance.values)
                          MinimalSelectOption(a, w.appearanceName(a)),
                      ],
                      onChanged: (v) =>
                          prefs.update(() => prefs.appearance = v),
                    ),
                    MinimalSelect<double>(
                      labelText: w.textSize,
                      value: prefs.scale ?? 0,
                      options: [
                        MinimalSelectOption(0, w.system),
                        for (final n in [1.0, 1.5, 2.0])
                          MinimalSelectOption(n, w.percent(n)),
                      ],
                      onChanged: (v) =>
                          prefs.update(() => prefs.scale = v == 0 ? null : v),
                    ),
                    // A select, as every other preference in the group.
                    MinimalSelect(
                      labelText: w.languageLabel,
                      value: prefs.language,
                      options: [
                        for (final l in StintLanguage.values)
                          MinimalSelectOption(l, l.nativeName),
                      ],
                      onChanged: (v) => prefs.update(() => prefs.language = v),
                    ),
                    MinimalSelect(
                      labelText: w.density,
                      value: prefs.compact,
                      options: [
                        MinimalSelectOption(false, w.standard),
                        MinimalSelectOption(true, w.compact),
                      ],
                      onChanged: (v) => prefs.update(() => prefs.compact = v),
                    ),
                  ],
                ),
              ),
              MinimalSection(
                title: w.weekTarget,
                child: MinimalRulerPicker(
                  value: prefs.weekTarget / 60,
                  min: 5,
                  max: 60,
                  majorEvery: targetLabelStep(context),
                  valueFormat: w.hoursFormat,
                  semanticLabel: w.weekTarget,
                  onChanged: (hours) => prefs.update(
                    () => prefs.weekTarget = (hours * 60).round(),
                  ),
                ),
              ),
              MinimalSection(
                title: w.about,
                child: Text(w.aboutDetail, style: t.body),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: MinimalButton(
                  icon: Icon(LucideIcons.logOutDir),
                  variant: MinimalButtonVariant.secondary,
                  onPressed: () async {
                    final yes = await showMinimalDialog<bool>(
                      context,
                      builder: (_) => MinimalDialog(
                        title: Text(w.signOutMessage),
                        confirmLabel: Text(w.signOut),
                        cancelLabel: Text(w.cancel),
                        destructive: true,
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

class _EntryForm extends StatefulWidget {
  const _EntryForm(this.model);
  final StintController model;
  @override
  State<_EntryForm> createState() => _EntryState();
}

class _EntryState extends State<_EntryForm> {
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
    builder: (context, _) {
      final c = widget.model,
          w = c.words,
          errors = d.submitted ? d.errors(w) : const <String, String>{};
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: MinimalDateTimePicker(
              labelText: w.starts,
              value: d.startsAt,
              firstDate: DateTime(2020),
              lastDate: DateTime(2040, 12, 31),
              currentDate: studyToday,
              errorText: errors['start'],
              onChanged: d.setStart,
            ),
          ),
          MinimalTimePicker(
            labelText: w.ends,
            value: atMinute(d.date, d.end),
            onChanged: (v) => d.update(() => d.end = minuteOfDay(v)),
          ),
          if (errors['end'] case final error?)
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: context.minimalTheme.body.copyWith(
                  color: context.minimalTheme.destructive,
                ),
              ),
            ),
          MinimalSelect(
            labelText: w.project,
            value: d.project,
            options: [
              for (final p in projects)
                MinimalSelectOption(p.id, w.text(p.name)),
            ],
            onChanged: (v) => d.update(() => d.project = v),
          ),
          MinimalTextArea(
            labelText: w.note,
            hintText: w.noteHint,
            errorText: errors['note'],
            onChanged: (v) => d.update(() => d.note = v),
          ),
          MinimalButton(
            child: Text(w.addEntry),
            onPressed: () {
              if (c.addEntry(d)) Navigator.pop(context, true);
            },
          ),
        ],
      );
    },
  );
}
