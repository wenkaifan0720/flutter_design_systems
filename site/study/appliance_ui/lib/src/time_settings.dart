part of '../stint_appliance.dart';

extension _TimesheetAndSettings on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    return ApplianceScreen(
      topBar: ApplianceAppBar(title: Text(w.time), actions: [commandKey]),
      body: dataBody(
        () => LayoutBuilder(
          builder: (_, box) {
            final wide = box.maxWidth >= 740;
            final tabs = ApplianceTabBar(
              semanticLabel: w.time,
              value: view,
              expand: !wide,
              onChanged: c.showTime,
              tabs: [
                for (final v in TimeView.values)
                  ApplianceSegment(value: v, label: Text(w.timeView(v))),
              ],
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                if (wide)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      tabs,
                      SizedBox(width: 300, child: _weekSwitch()),
                    ],
                  )
                else ...[
                  tabs,
                  _weekSwitch(),
                ],
                switch (view) {
                  TimeView.timesheet => _sides(
                    _weekPanel(),
                    _entryDays(wide: wide),
                    wide: wide,
                    flex: (5, 6),
                  ),
                  TimeView.report => _report(
                    half: wide ? (box.maxWidth - 20) / 2 : null,
                  ),
                },
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _weekSwitch() {
    Widget key(IconData glyph, String label, int delta) => SizedBox.fromSize(
      size: RawTapTargets.fallback.touch,
      child: keyButton(glyph, label, () => c.shiftWeek(delta)),
    );
    return Row(
      spacing: 8,
      children: [
        key(LucideIcons.chevronLeftDir, w.previousWeek, -1),
        Expanded(
          child: Text(
            w.weekRange(c.week, compact: true),
            style: theme.textTheme.label,
            textAlign: TextAlign.center,
          ),
        ),
        key(LucideIcons.chevronRightDir, w.nextWeek, 1),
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
          spacing: 20,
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

  /// The week's panel: its hours against their target, its days, and the key
  /// that logs more.
  Widget _weekPanel() {
    final week = c.week, entries = c.entriesFor(week);
    final days = List.generate(7, (i) => addDays(week, i));
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    final (:hours, scale: full) = c.weekProgress;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final type = theme.textTheme;
    // The gauge grows to 1.6 times its size at most, its words no further.
    final gauge = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.6,
      child: ApplianceGauge(
        value: hours,
        max: full,
        label: w.weekTotal,
        valueFormat: w.hoursFormat,
        semanticValue: w.ofTarget(total, target),
        size: 160 * scale.clamp(1, 1.6),
      ),
    );
    final goal = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(w.weekTarget, style: type.legend),
        Text(w.duration(target), style: type.heading),
        Text(w.toTarget(total, target), style: type.secondary),
      ],
    );
    return AppliancePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (scale > 1.4) ...[
            Center(child: gauge),
            goal,
          ] else
            Row(
              spacing: 18,
              children: [
                gauge,
                Expanded(child: goal),
              ],
            ),
          // An empty week is the chart's idle window, which says so:
          // seven zero readings drew full bars on a scale from -1h.
          ApplianceBarChart(
            labels: [for (final day in days) w.weekdayShort(day)],
            series: [
              ApplianceChartSeries(w.logged, [
                if (entries.isNotEmpty)
                  for (final n in c.dailyMinutes(week)) n / 60,
              ]),
            ],
            emptyLabel: w.noEntries,
            semanticLabel: w.logged,
            valueText: (v) => w.duration((v * 60).round()),
            // The window grows with the reader's text, so the empty
            // week's words fit at 200%.
            height:
                154 +
                24 *
                    (MediaQuery.textScalerOf(context).scale(1) - 1).clamp(
                      0.0,
                      1.0,
                    ),
          ),
          ApplianceButton.filled(
            icon: const Icon(LucideIcons.plus, size: 16),
            onPressed: addTime,
            child: Text(w.addEntry),
          ),
        ],
      ),
    );
  }

  /// The week's entries, a section for each day with its total.
  Widget _entryDays({required bool wide}) {
    final week = c.week, entries = c.entriesFor(week);
    final large = largeText(context);
    if (entries.isEmpty) return ApplianceEmptyState(title: Text(w.noEntries));
    return ApplianceAccordion<DateTime>(
      expanded: c.openDays(week, all: wide),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final day in c.daysWorked(week))
          ApplianceDisclosure(
            value: day,
            title: Text(w.dayHeading(day)),
            subtitle: Text(w.duration(c.dailyMinutes(week)[day.weekday - 1])),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in entries.where((e) => e.date == day))
                  ApplianceListTile(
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
      context: context,
      title: w.addEntry,
      cancel: w.cancel,
      builder: (_) => _EntryForm(c, key: entry),
      actions: (close) => [
        ApplianceButton.filled(
          child: Text(w.addEntry),
          onPressed: () {
            if (entry.currentState?.add() ?? false) close(true);
          },
        ),
      ],
    );
    if (saved == true && mounted) showApplianceToast(context, w.entrySaved);
  }

  Widget settings() {
    final p = c.settings;
    return ApplianceScreen(
      topBar: ApplianceAppBar(title: Text(w.settings), actions: [commandKey]),
      // The settings' measure on the page's start line, under the title, as
      // Today's, Tasks' and Time's content (centred, it began at 500).
      body: Align(
        alignment: AlignmentDirectional.topStart,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 15,
            children: [
              ApplianceListGroup(
                header: Text(w.account),
                children: [
                  ApplianceListTile(
                    leading: ApplianceAvatar(
                      name: c.personName('maya'),
                      size: 30,
                    ),
                    title: Text(c.personName('maya')),
                    subtitle: Text(w.teamName),
                  ),
                  // Signing out is the account's act, so it stands with the
                  // account, not under About.
                  ApplianceListTile(
                    title: Text(w.signOut),
                    leading: const Icon(LucideIcons.logOutDir),
                    isDestructiveAction: true,
                    // It asks first; it opens no page.
                    showChevron: false,
                    onTap: () async {
                      final yes = await showApplianceDialog<bool>(
                        context: context,
                        builder: (ctx) => ApplianceDialog(
                          title: Text(w.signOut),
                          content: Text(w.signOutMessage),
                          actions: [
                            ApplianceButton(
                              child: Text(w.cancel),
                              onPressed: () => Navigator.pop(ctx, false),
                            ),
                            ApplianceButton(
                              isDestructiveAction: true,
                              onPressed: () => Navigator.pop(ctx, true),
                              child: Text(w.signOut),
                            ),
                          ],
                        ),
                      );
                      if (yes == true && mounted) c.signIn(false);
                    },
                  ),
                ],
              ),
              AppliancePanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    if (MediaQuery.sizeOf(context).width < 600 &&
                        MediaQuery.textScalerOf(context).scale(1) > 1.4)
                      ApplianceSelect(
                        labelText: w.appearance,
                        value: p.appearance,
                        items: [
                          for (final a in Appearance.values)
                            ApplianceSelectItem(
                              value: a,
                              label: Text(w.appearanceName(a)),
                            ),
                        ],
                        onChanged: (v) => p.update(() => p.appearance = v),
                      )
                    else ...[
                      ApplianceFieldLabel(Text(w.appearance)),
                      ApplianceSegmentedButton(
                        value: p.appearance,
                        semanticLabel: w.appearance,
                        segments: [
                          for (final a in Appearance.values)
                            ApplianceSegment(
                              value: a,
                              label: Text(w.appearanceName(a)),
                            ),
                        ],
                        onChanged: (v) => p.update(() => p.appearance = v),
                      ),
                    ],
                    ApplianceSelect<double>(
                      labelText: w.textSize,
                      value: p.scale ?? 0,
                      items: [
                        ApplianceSelectItem(value: 0, label: Text(w.system)),
                        for (final n in [1.0, 1.5, 2.0])
                          ApplianceSelectItem(
                            value: n,
                            label: Text(w.percent(n)),
                          ),
                      ],
                      onChanged: (v) =>
                          p.update(() => p.scale = v == 0 ? null : v),
                    ),
                    ApplianceSelect(
                      labelText: w.languageLabel,
                      value: p.language,
                      items: [
                        for (final l in StintLanguage.values)
                          ApplianceSelectItem(
                            value: l,
                            label: Text(l.nativeName),
                          ),
                      ],
                      onChanged: (v) => p.update(() => p.language = v),
                    ),
                    ApplianceFieldLabel(Text(w.density)),
                    ApplianceSegmentedButton(
                      semanticLabel: w.density,
                      value: p.compact,
                      segments: [
                        ApplianceSegment(value: false, label: Text(w.standard)),
                        ApplianceSegment(value: true, label: Text(w.compact)),
                      ],
                      onChanged: (v) => p.update(() => p.compact = v),
                    ),
                  ],
                ),
              ),
              AppliancePanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    ApplianceFieldLabel(Text(w.weekTarget)),
                    Center(
                      child: ApplianceDialPicker(
                        value: p.weekTarget / 60,
                        min: 5,
                        max: 60,
                        format: (hours, _) => w.duration((hours * 60).round()),
                        semanticLabel: w.weekTarget,
                        onChanged: (hours) =>
                            p.update(() => p.weekTarget = (hours * 60).round()),
                      ),
                    ),
                  ],
                ),
              ),
              ApplianceListGroup(
                header: Text(w.about),
                children: [ApplianceListTile(title: Text(w.aboutDetail))],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EntryForm extends StatefulWidget {
  const _EntryForm(this.model, {super.key});
  final StintController model;
  @override
  State<_EntryForm> createState() => _EntryState();
}

class _EntryState extends State<_EntryForm> {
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
    builder: (context, _) {
      final c = widget.model,
          w = c.words,
          errors = d.submitted ? d.errors(w) : const <String, String>{};
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          ApplianceDateTimePicker(
            labelText: w.starts,
            value: d.startsAt,
            firstDate: DateTime(2020),
            lastDate: DateTime(2040, 12, 31),
            currentDate: studyToday,
            errorText: errors['start'],
            onChanged: d.setStart,
          ),
          ApplianceField(
            errorText: errors['end'],
            child: _TimeWell(
              label: w.ends,
              minute: d.end,
              onChanged: (v) => d.update(() => d.end = v),
            ),
          ),
          ApplianceSelect(
            labelText: w.project,
            value: d.project,
            items: [
              for (final project in projects)
                ApplianceSelectItem(
                  value: project.id,
                  label: Text(w.text(project.name)),
                ),
            ],
            onChanged: (v) => d.update(() => d.project = v),
          ),
          ApplianceTextField(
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
