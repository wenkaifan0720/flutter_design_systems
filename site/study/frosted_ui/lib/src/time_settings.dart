part of '../stint_frosted.dart';

extension _Timesheet on _WorkspaceState {
  Widget weekHeader() {
    final range = w.weekRange(c.week),
        compact = w.weekRange(c.week, compact: true);
    Widget arrow(bool previous) => SizedBox.square(
      dimension: 48,
      child: _IconAct(
        size: FrostedIconButtonSize.large,
        icon: previous
            ? LucideIcons.chevronLeftDir
            : LucideIcons.chevronRightDir,
        label: previous ? w.previousWeek : w.nextWeek,
        act: () => c.shiftWeek(previous ? -1 : 1),
      ),
    );
    return Row(
      spacing: 4,
      children: [
        arrow(true),
        Expanded(
          child: Semantics(
            label: range,
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (ctx, b) {
                  final style = glass.textTheme.titleLarge;
                  final measured = TextPainter.computeWidth(
                    text: TextSpan(text: range, style: style),
                    textDirection: Directionality.of(ctx),
                    textScaler: MediaQuery.textScalerOf(ctx),
                  );
                  return Text(
                    measured <= b.maxWidth
                        ? range
                        : compact.replaceFirst(' – ', ' –\n'),
                    textAlign: TextAlign.center,
                    style: style,
                  );
                },
              ),
            ),
          ),
        ),
        arrow(false),
      ],
    );
  }

  Widget time() {
    final view = c.timeView;
    return page(
      w.time,
      data(
        () => LayoutBuilder(
          builder: (_, box) {
            final wide = box.maxWidth >= 740;
            final tabs = FrostedTabBar(
              semanticLabel: w.time,
              selectedIndex: view.index,
              expand: !wide,
              onChanged: (i) => c.showTime(TimeView.values[i]),
              tabs: [for (final v in TimeView.values) Text(w.timeView(v))],
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                if (wide)
                  Row(
                    spacing: 16,
                    children: [
                      Expanded(child: tabs),
                      SizedBox(width: 320, child: weekHeader()),
                    ],
                  )
                else ...[
                  tabs,
                  weekHeader(),
                ],
                switch (view) {
                  TimeView.timesheet => _sides(
                    _weekReadout(),
                    _entryDays(wide: wide),
                    wide: wide,
                    flex: (5, 6),
                  ),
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

  /// The week's tile: its hours against their target, its days, and the act
  /// that logs more.
  Widget _weekReadout() {
    final days = List.generate(7, (i) => addDays(c.week, i)),
        daily = c.dailyMinutes(c.week);
    final total = c.totalMinutes(c.week), target = c.settings.weekTarget;
    final (:hours, scale: full) = c.weekProgress;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final gauge = FrostedGauge(
      value: hours,
      max: full,
      label: w.weekTotal,
      valueFormat: w.hoursFormat,
      semanticValue: w.ofTarget(total, target),
      size: 156 * scale.clamp(1, 1.6),
    );
    final goal = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(w.weekTarget, style: glass.textTheme.labelMedium),
        Text(w.duration(target), style: glass.textTheme.titleLarge),
        Text(w.toTarget(total, target), style: glass.textTheme.bodySmall),
      ],
    );
    return FrostedCard.hero(
      hue: glass.hue(1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (scale > 1.4) ...[
            Center(child: gauge),
            goal,
          ] else
            Row(
              spacing: 20,
              children: [
                gauge,
                Expanded(child: goal),
              ],
            ),
          LayoutBuilder(
            builder: (ctx, b) {
              final short =
                  b.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) < 290;
              final maximum = daily.fold<int>(0, (a, b) => a > b ? a : b);
              final ceiling = (maximum == 0 ? 1 : (maximum / 60).ceil()) * 60;
              return Semantics(
                label: [
                  w.logged,
                  for (final (i, d) in days.indexed)
                    '${w.weekday(d)} ${w.duration(daily[i])}',
                ].join(', '),
                // One instrument for the week in every language and size: the
                // package chart paints no Arabic and crowds at large text, so
                // those had the meters and the rest a gridded chart (three
                // drawings of one week with Today's).
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 5,
                    children: [
                      Text(
                        w.duration(ceiling),
                        style: glass.textTheme.labelMedium,
                        textAlign: TextAlign.end,
                      ),
                      const _Hairline(),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final (i, day) in days.indexed)
                            Expanded(
                              child: Column(
                                spacing: 7,
                                children: [
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: RotatedBox(
                                      quarterTurns: 3,
                                      child: SizedBox(
                                        width: 100,
                                        height: 14,
                                        child: FittedBox(
                                          fit: BoxFit.fill,
                                          child: SizedBox(
                                            width: 100,
                                            child: FrostedMeter(
                                              daily[i] / ceiling,
                                              hue: glass.hue(1),
                                              label: w.duration(daily[i]),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    short
                                        ? w.weekdayShort(day).substring(0, 1)
                                        : w.weekdayShort(day),
                                    style: glass.textTheme.labelMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          FrostedButton(
            icon: const Icon(LucideIcons.plus),
            onPressed: addTime,
            expand: true,
            child: Text(w.addEntry),
          ),
        ],
      ),
    );
  }

  /// The week's entries, a section for each day with its total.
  Widget _entryDays({required bool wide}) {
    final week = c.week, entries = c.entriesFor(week);
    // FrostedEmptyState is a glass face of its own: one face, not one set in
    // a card.
    if (entries.isEmpty) return FrostedEmptyState(title: Text(w.noEntries));
    return FrostedCard(
      child: FrostedAccordion<DateTime>(
        expanded: c.openDays(week, all: wide),
        onExpansionChanged: (days) => c.unfoldDays(week, days),
        children: [
          for (final day in c.daysWorked(week))
            FrostedDisclosure(
              value: day,
              title: Text(w.dayHeading(day)),
              meta: Text(w.duration(c.dailyMinutes(week)[day.weekday - 1])),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final e in entries.where((e) => e.date == day))
                    _RecordRow(
                      leading: projectMark(e.project),
                      title: w.text(e.note),
                      meta:
                          '${w.clock(e.start)}–${w.clock(e.end)}${w.dot}${c.projectName(e.project)}',
                      end: w.duration(e.end - e.start),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> addTime() async {
    final saved = await FrostedSheet.show<bool>(
      context,
      title: w.addEntry,
      builder: (_) => [_Entry(c)],
    );
    if (mounted && saved == true) {
      FrostedToast.show(context, Text(w.entrySaved));
    }
  }

  Future<void> signOut() async {
    final result = await FrostedDialog.show(
      context,
      title: w.signOutMessage,
      confirmLabel: w.signOut,
      cancelLabel: w.cancel,
      isDestructiveAction: true,
    );
    if (mounted && result == true) c.signIn(false);
  }

  Widget settings() {
    final s = c.settings;
    final preferences = FrostedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          FrostedCardHeader(Text(w.preferences)),
          FrostedSelect(
            labelText: w.appearance,
            value: s.appearance,
            options: [
              for (final a in Appearance.values)
                FrostedSelectOption(a, Text(w.appearanceName(a))),
            ],
            onChanged: (a) => s.update(() => s.appearance = a),
          ),
          FrostedSelect<double>(
            labelText: w.textSize,
            value: s.scale ?? 0,
            options: [
              FrostedSelectOption(0, Text(w.system)),
              for (final n in [1.0, 1.5, 2.0])
                FrostedSelectOption(n, Text(w.percent(n))),
            ],
            onChanged: (n) => s.update(() => s.scale = n == 0 ? null : n),
          ),
          FrostedSelect(
            labelText: w.languageLabel,
            value: s.language,
            options: [
              for (final l in StintLanguage.values)
                FrostedSelectOption(l, Text(l.nativeName)),
            ],
            onChanged: (v) => s.update(() => s.language = v),
          ),
          FrostedSelect(
            labelText: w.density,
            value: widget.density,
            options: [
              FrostedSelectOption(FrostedDensity.standard, Text(w.standard)),
              FrostedSelectOption(
                FrostedDensity.comfortable,
                Text(w.comfortable),
              ),
              FrostedSelectOption(FrostedDensity.compact, Text(w.compact)),
            ],
            onChanged: widget.chooseDensity,
          ),
        ],
      ),
    );
    final account = FrostedCard.record(
      hue: glass.hue(0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          FrostedCardHeader(Text(w.account)),
          FrostedListTile(
            leading: FrostedAvatar(w.mayaInitials, name: c.personName('maya')),
            title: Text(c.personName('maya')),
            meta: Text(w.teamName),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FrostedButton.glass(
              icon: Icon(LucideIcons.logOutDir),
              onPressed: signOut,
              child: Text(w.signOut),
            ),
          ),
        ],
      ),
    );
    final target = FrostedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          FrostedCardHeader(Text(w.weekTarget)),
          FrostedRulerPicker(
            value: s.weekTarget / 60,
            min: 5,
            max: 60,
            majorEvery: targetLabelStep(context),
            format: (hours, _) => w.duration((hours * 60).round()),
            semanticLabel: w.weekTarget,
            onChanged: (hours) =>
                s.update(() => s.weekTarget = (hours * 60).round()),
          ),
        ],
      ),
    );
    final about = FrostedSettingsGroup(
      title: Text(w.about),
      children: [Text(w.aboutDetail, style: glass.textTheme.bodyMedium)],
    );
    return page(
      w.settings,
      LayoutBuilder(
        builder: (_, b) => b.maxWidth >= 750
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 24,
                children: [
                  Expanded(flex: 6, child: preferences),
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 16,
                      children: [account, target, about],
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [account, preferences, target, about],
              ),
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
  late final draft = EntryDraft(
    widget.c.week == mondayOf(studyToday) ? studyToday : widget.c.week,
  );
  @override
  void dispose() {
    draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (ctx, _) {
      final w = widget.c.words,
          errors = draft.submitted ? draft.errors(w) : const <String, String>{};
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          FrostedDateTimePicker(
            labelText: w.starts,
            value: draft.startsAt,
            firstDate: DateTime(2020),
            lastDate: DateTime(2040, 12, 31),
            currentDate: studyToday,
            errorText: errors['start'],
            onChanged: draft.setStart,
          ),
          FrostedFormField(
            errorText: errors['end'],
            mergeSemantics: false,
            child: FrostedCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _TimeRow(
                label: w.ends,
                minute: draft.end,
                words: w,
                changed: (v) => draft.update(() => draft.end = v),
              ),
            ),
          ),
          FrostedSelect(
            labelText: w.project,
            value: draft.project,
            errorText: errors['project'],
            options: [
              for (final p in projects)
                FrostedSelectOption(p.id, Text(w.text(p.name))),
            ],
            onChanged: (v) => draft.update(() => draft.project = v),
          ),
          Semantics(
            container: true,
            child: FrostedTextArea(
              labelText: w.note,
              hintText: w.noteHint,
              errorText: errors['note'],
              minLines: 2,
              maxLines: 5,
              onChanged: (v) => draft.update(() => draft.note = v),
            ),
          ),
          _Actions([
            (w.cancel, () => Navigator.pop(ctx)),
            (
              w.addEntry,
              () {
                if (widget.c.addEntry(draft)) Navigator.pop(ctx, true);
              },
            ),
          ], primaryLast: true),
        ],
      );
    },
  );
}
