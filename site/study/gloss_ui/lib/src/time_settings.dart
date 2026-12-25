part of '../stint_gloss.dart';

extension _TimeAndSettings on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    final tabs = GlossTabBar(
      selectedIndex: view.index,
      onTap: (i) => c.showTime(TimeView.values[i]),
      tabs: [for (final v in TimeView.values) Text(w.timeView(v))],
    );
    return GlossScreen(
      topBar: GlossTopBar(title: Text(w.time), actions: [command]),
      // On a desk, Today's margins: the page starts on the strip title's
      // line (the screen's own column began 28 px past it).
      fullBleed: _desk,
      body: _underStrip(
        dataBody(
          () => LayoutBuilder(
            builder: (_, box) {
              final wide = box.maxWidth >= 760;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: GlossSpacing.large,
                children: [
                  if (wide)
                    Row(
                      spacing: GlossSpacing.extraLarge,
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
                          ? (box.maxWidth - GlossSpacing.large) / 2
                          : null,
                    ),
                  },
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _weekSwitcher() {
    final range = w.weekRange(c.week);
    return Row(
      spacing: GlossSpacing.small,
      children: [
        GlossIconButton(
          tooltip: w.previousWeek,
          icon: const Icon(LucideIcons.chevronLeftDir),
          onPressed: () => c.shiftWeek(-1),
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
        GlossIconButton(
          tooltip: w.nextWeek,
          icon: const Icon(LucideIcons.chevronRightDir),
          onPressed: () => c.shiftWeek(1),
        ),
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
          spacing: GlossSpacing.large,
          children: [
            Expanded(flex: flex.$1, child: leading),
            Expanded(flex: flex.$2, child: trailing),
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: GlossSpacing.large,
          children: [leading, trailing],
        );

  Widget _timesheet({required bool wide}) => _sides(
    _weekReadout(),
    _entryDays(wide: wide),
    wide: wide,
    flex: (2, 3),
  );

  /// The week's readout: its hours against their target, its chart, and the
  /// jade key to log more.
  Widget _weekReadout() {
    final type = theme.textTheme;
    final total = c.totalMinutes(c.week), target = c.settings.weekTarget;
    final (:hours, scale: full) = c.weekProgress;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final gauge = GlossGauge(
      value: hours,
      max: full,
      label: w.weekTotal,
      valueFormat: w.hoursFormat,
      semanticValue: w.ofTarget(total, target),
      size: 160 * scale.clamp(1, 1.6),
    );
    final goal = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: GlossSpacing.tight,
      children: [
        Text(w.weekTarget, style: type.label),
        Text(w.duration(target), style: type.title),
        Text(w.toTarget(total, target), style: type.secondary),
      ],
    );
    return GlossCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: GlossSpacing.medium,
        children: [
          if (scale > 1.4) ...[
            Center(child: gauge),
            goal,
          ] else
            Row(
              spacing: GlossSpacing.large,
              children: [
                gauge,
                Expanded(child: goal),
              ],
            ),
          // An empty week has nothing to chart; the empty state beside it
          // says so instead.
          if (total > 0) weekChart(c.week),
          GlossButton.filled(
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
    final colors = theme.colors;
    final week = c.week, entries = c.entriesFor(week);
    final large = largeText(context);
    if (entries.isEmpty) {
      return GlossStateView(
        state: GlossState.empty,
        icon: const Icon(LucideIcons.clock),
        title: Text(w.noEntries),
      );
    }
    return GlossAccordion<DateTime>(
      expanded: c.openDays(week, all: wide),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final day in c.daysWorked(week))
          GlossDisclosure(
            value: day,
            title: Text.rich(
              TextSpan(
                text: w.dayHeading(day),
                children: [
                  TextSpan(
                    text:
                        '${large ? '\n' : w.dot}${w.duration(c.dailyMinutes(week)[day.weekday - 1])}',
                    style: TextStyle(
                      color: colors.textSecondary,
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
                  GlossListTile(
                    title: Text(w.text(e.note)),
                    subtitle: Text(
                      '${w.clock(e.start)}–${w.clock(e.end)}${w.dot}${c.projectName(e.project)}${large ? '\n${w.duration(e.end - e.start)}' : ''}',
                    ),
                    value: large ? null : Text(w.duration(e.end - e.start)),
                  ),
              ],
            ),
          ),
      ],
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
        (
          label: w.addEntry,
          run: () {
            if (entry.currentState?.add() ?? false) close(true);
          },
        ),
      ],
    );
    if (saved == true && mounted) showGlossToast(context, Text(w.entrySaved));
  }

  Future<void> signOut() async {
    final yes = await showGlossDialog<bool>(
      context: context,
      builder: (ctx) => GlossDialog(
        title: Text(w.signOutMessage),
        actions: [
          GlossDialogAction(
            label: Text(w.cancel),
            onPressed: () => Navigator.pop(ctx, false),
          ),
          GlossDialogAction(
            label: Text(w.signOut),
            isDefaultAction: true,
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
    if (yes == true && mounted) c.signIn(false);
  }

  Widget settings() {
    final p = c.settings;
    Widget field(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: child,
    );
    final account = GlossWell(
      header: w.account,
      children: [
        GlossListTile(
          leading: GlossAvatar(name: c.personName('maya'), size: 32),
          title: Text(c.personName('maya')),
          subtitle: Text(w.teamName),
        ),
        GlossListTile(
          leading: const Icon(LucideIcons.logOutDir),
          title: Text(w.signOut),
          isDestructiveAction: true,
          // It asks first; it opens no page.
          showChevron: false,
          onTap: signOut,
        ),
      ],
    );
    final prefs = GlossWell(
      header: w.preferences,
      dividerIndent: 0,
      children: [
        field(
          GlossSelect(
            labelText: w.appearance,
            value: p.appearance,
            items: [
              for (final a in Appearance.values)
                GlossSelectItem(value: a, label: Text(w.appearanceName(a))),
            ],
            onChanged: (v) => p.update(() => p.appearance = v),
          ),
        ),
        field(
          GlossSelect<double>(
            labelText: w.textSize,
            value: p.scale ?? 0,
            items: [
              GlossSelectItem(value: 0, label: Text(w.system)),
              for (final n in [1.0, 1.5, 2.0])
                GlossSelectItem(value: n, label: Text(w.percent(n))),
            ],
            onChanged: (v) => p.update(() => p.scale = v == 0 ? null : v),
          ),
        ),
        field(
          GlossSelect(
            labelText: w.languageLabel,
            value: p.language,
            items: [
              for (final l in StintLanguage.values)
                GlossSelectItem(value: l, label: Text(l.nativeName)),
            ],
            onChanged: (v) => p.update(() => p.language = v),
          ),
        ),
        field(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 5,
            children: [
              GlossFieldLabel(w.density),
              GlossSegmentedButton(
                selected: p.compact,
                expanded: true,
                semanticLabel: w.density,
                segments: [
                  GlossSegment(value: false, label: Text(w.standard)),
                  GlossSegment(value: true, label: Text(w.compact)),
                ],
                onChanged: (v) => p.update(() => p.compact = v),
              ),
            ],
          ),
        ),
      ],
    );
    final target = GlossWell(
      header: w.weekTarget,
      children: [
        field(
          GlossRulerPicker(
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
    final about = GlossWell(
      header: w.about,
      children: [
        GlossListTile(
          title: Text(w.aboutDetail),
          leading: const Icon(LucideIcons.info),
        ),
      ],
    );
    return GlossScreen(
      topBar: GlossTopBar(title: Text(w.settings), actions: [command]),
      fullBleed: _desk,
      body: _underStrip(
        LayoutBuilder(
          builder: (_, box) => box.maxWidth >= 760
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 24,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 18,
                        children: [account, target, about],
                      ),
                    ),
                    Expanded(flex: 3, child: prefs),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 18,
                  children: [account, prefs, target, about],
                ),
        ),
      ),
    );
  }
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          GlossDateTimePicker(
            labelText: w.starts,
            value: d.startsAt,
            firstDate: DateTime(2020),
            lastDate: DateTime(2040, 12, 31),
            currentDate: studyToday,
            errorText: errors['start'],
            onChanged: d.setStart,
          ),
          GlossWell(
            dividerIndent: 0,
            children: [
              _ClockRow(
                words: w,
                label: w.ends,
                minute: d.end,
                onChanged: (v) => d.update(() => d.end = v),
              ),
            ],
          ),
          if (errors['end'] case final error?)
            GlossFieldMessage(errorText: error),
          GlossSelect(
            labelText: w.project,
            value: d.project,
            items: [
              for (final p in projects)
                GlossSelectItem(value: p.id, label: Text(w.text(p.name))),
            ],
            onChanged: (v) => d.update(() => d.project = v),
          ),
          GlossTextArea(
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
