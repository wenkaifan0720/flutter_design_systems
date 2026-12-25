part of '../stint_brutal.dart';

extension _Timesheet on _StudioState {
  Widget time() {
    final view = c.timeView;
    return BrutalScreen(
      topBar: bar(w.time),
      body: loaded(
        () => LayoutBuilder(
          builder: (ctx, box) {
            final wide = _Columns.abreast(ctx, box.maxWidth);
            final tabs = BrutalTabBar(
              selectedIndex: view.index,
              onTap: (i) => c.showTime(TimeView.values[i]),
              tabs: [for (final v in TimeView.values) Text(w.timeView(v))],
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 24,
              children: [
                if (wide)
                  Row(
                    spacing: _Columns.gap,
                    children: [
                      Expanded(child: tabs),
                      // Wide enough for the range at any text size.
                      SizedBox(
                        width: 200 + MediaQuery.textScalerOf(ctx).scale(120),
                        child: _weekSwitch(),
                      ),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [tabs, _weekSwitch()],
                  ),
                switch (view) {
                  TimeView.timesheet => _Columns(
                    first: _weekFigure(),
                    second: _entryDays(wide: wide),
                  ),
                  TimeView.report => _report(
                    half: wide ? (box.maxWidth - _Columns.gap) / 2 : null,
                  ),
                },
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _weekSwitch() => Row(
    children: [
      BrutalIconButton(
        icon: Icon(w.arabic ? LucideIcons.arrowRight : LucideIcons.arrowLeft),
        tooltip: w.previousWeek,
        onPressed: () => c.shiftWeek(-1),
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: LayoutBuilder(
            builder: (ctx, box) {
              final range = w.weekRange(
                c.week,
                compact: box.maxWidth < MediaQuery.textScalerOf(ctx).scale(320),
              );
              return Text(
                range
                    .split(' – ')
                    .map((date) => date.replaceAll(' ', '\u00a0'))
                    .join(' – '),
                semanticsLabel: w.weekRange(c.week),
                textAlign: TextAlign.center,
                style: context.brutalTheme.textTheme.title,
              );
            },
          ),
        ),
      ),
      BrutalIconButton(
        icon: Icon(w.arabic ? LucideIcons.arrowLeft : LucideIcons.arrowRight),
        tooltip: w.nextWeek,
        onPressed: () => c.shiftWeek(1),
      ),
    ],
  );

  /// The week's hours against their target, its days, and the key that logs
  /// more.
  Widget _weekFigure() {
    final total = c.totalMinutes(c.week), target = c.settings.weekTarget;
    final (:hours, scale: full) = c.weekProgress;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final type = context.brutalTheme.textTheme;
    final gauge = BrutalGauge(
      value: hours,
      max: full,
      label: largeText(context) ? w.weekTotalShort : w.weekTotal,
      valueFormat: w.hoursFormat,
      semanticValue: w.ofTarget(total, target),
      size: 168 * scale.clamp(1, 1.6),
    );
    final goal = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(w.weekTarget.toUpperCase(), style: type.caption),
        Text(w.duration(target), style: type.headline),
        Text(w.toTarget(total, target), style: type.secondary),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        BrutalBlock(
          child: scale > 1.4
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    Center(child: gauge),
                    goal,
                  ],
                )
              : Row(
                  spacing: 16,
                  children: [
                    gauge,
                    Expanded(child: goal),
                  ],
                ),
        ),
        // An empty week has nothing to chart: Brutal's axes would count 0.0
        // to 1.0 with no unit. The empty state beside it says so instead.
        if (total > 0) weekChart(c.week),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: BrutalButton.filled(
            icon: const Icon(LucideIcons.plus),
            onPressed: addEntry,
            child: Text(w.addEntry),
          ),
        ),
      ],
    );
  }

  /// The week's entries, a section for each day with its total.
  Widget _entryDays({required bool wide}) {
    final week = c.week, entries = c.entriesFor(week);
    final large = largeText(context);
    if (entries.isEmpty) {
      return BrutalStateView(
        state: BrutalState.empty,
        title: Text(w.noEntries),
      );
    }
    return BrutalAccordion<DateTime>(
      expanded: c.openDays(week, all: wide),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final day in c.daysWorked(week))
          BrutalDisclosure(
            value: day,
            title: Text(w.dayHeading(day)),
            subtitle: Text(w.duration(c.dailyMinutes(week)[day.weekday - 1])),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in entries.where((e) => e.date == day))
                  BrutalListTile(
                    // The section's own padding is the row's inset.
                    style: const BrutalStyle(
                      padding: WidgetStatePropertyAll(
                        EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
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

  Future<void> addEntry() async {
    final saved = await _raise<bool>(
      context,
      (ctx) => BrutalSheet(
        title: Text(w.addEntry),
        closeLabel: w.cancel,
        onClose: () => Navigator.pop(ctx),
        child: _Entry(c),
      ),
    );
    if (mounted && saved == true) showBrutalToast(context, w.entrySaved);
  }

  Widget settings() {
    final p = c.settings,
        theme = context.brutalTheme,
        name = w.text(team.first.name);
    return BrutalScreen(
      topBar: bar(w.settings),
      body: _Columns(
        secondFirstOnPhone: true,
        first: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            BrutalBlock(
              lead: true,
              color: theme.colors.violet,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text(
                    w.account.toUpperCase(),
                    style: theme.textTheme.caption.copyWith(
                      color: theme.colors.onBlock,
                    ),
                  ),
                  Text(
                    name,
                    style: theme.textTheme.headline.copyWith(
                      color: theme.colors.onBlock,
                    ),
                  ),
                  Text(
                    w.teamName,
                    style: theme.textTheme.body.copyWith(
                      color: theme.colors.onBlock,
                    ),
                  ),
                ],
              ),
            ),
            BrutalListGroup(
              header: Text(w.about),
              children: [
                BrutalListTile(
                  title: Text('Stint'),
                  subtitle: Text(w.aboutDetail),
                ),
              ],
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: BrutalButton(
                isDestructiveAction: true,
                icon: const Icon(LucideIcons.logOutDir),
                onPressed: () async {
                  final yes = await confirm(
                    w.signOutMessage,
                    w.signOut,
                    w.cancel,
                    destructive: true,
                  );
                  if (yes == true && mounted) c.signIn(false);
                },
                child: Text(w.signOut),
              ),
            ),
          ],
        ),
        second: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            BrutalSectionHeader(Text(w.preferences)),
            BrutalFormField(
              labelText: w.appearance,
              child: BrutalSegmentedButton(
                semanticLabel: w.appearance,
                value: p.appearance,
                segments: [
                  for (final v in Appearance.values)
                    BrutalSegment(value: v, label: Text(w.appearanceName(v))),
                ],
                onChanged: (v) => p.update(() => p.appearance = v),
              ),
            ),
            BrutalSelect(
              labelText: w.textSize,
              value: p.scale ?? 0.0,
              items: [
                BrutalSelectItem(value: 0.0, label: Text(w.system)),
                for (final n in {1.0, 1.5, 2.0, ?p.scale}.toList()..sort())
                  BrutalSelectItem(value: n, label: Text(w.percent(n))),
              ],
              onChanged: (v) => p.update(() => p.scale = v == 0 ? null : v),
            ),
            // A select: four languages' names overflow a segmented row on a phone.
            BrutalSelect(
              labelText: w.languageLabel,
              value: p.language,
              items: [
                for (final l in StintLanguage.values)
                  BrutalSelectItem(value: l, label: Text(l.nativeName)),
              ],
              onChanged: (v) => p.update(() => p.language = v),
            ),
            BrutalSelect(
              labelText: w.density,
              value: widget.density,
              items: [
                BrutalSelectItem(
                  value: BrutalDensity.standard,
                  label: Text(w.standard),
                ),
                BrutalSelectItem(
                  value: BrutalDensity.comfortable,
                  label: Text(w.comfortable),
                ),
                BrutalSelectItem(
                  value: BrutalDensity.compact,
                  label: Text(w.compact),
                ),
              ],
              onChanged: widget.onDensity,
            ),
            BrutalFormField(
              labelText: w.weekTarget,
              child: BrutalRulerPicker(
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
      final c = widget.c,
          w = c.words,
          errors = d.submitted ? d.errors(w) : const <String, String>{};
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          BrutalDateTimePicker(
            labelText: w.starts,
            value: d.startsAt,
            firstDate: DateTime(2020),
            lastDate: DateTime(2040, 12, 31),
            currentDate: studyToday,
            errorText: errors['start'],
            onChanged: d.setStart,
          ),
          BrutalListGroup(
            children: [
              _TimeCell(
                label: w.ends,
                minute: d.end,
                words: w,
                onChanged: (v) => d.update(() => d.end = v),
              ),
            ],
          ),
          if (errors['end'] case final e?) BrutalFieldMessage(errorText: e),
          BrutalSelect(
            labelText: w.project,
            value: d.project,
            items: [
              for (final p in projects)
                BrutalSelectItem(value: p.id, label: Text(w.text(p.name))),
            ],
            onChanged: (v) => d.update(() => d.project = v),
            errorText: errors['project'],
          ),
          BrutalTextField(
            labelText: w.note,
            hintText: w.noteHint,
            minLines: 2,
            maxLines: 4,
            errorText: errors['note'],
            onChanged: (v) => d.update(() => d.note = v),
          ),
          BrutalButton.filled(
            child: Text(w.addEntry),
            onPressed: () {
              if (c.addEntry(d)) Navigator.pop(ctx, true);
            },
          ),
        ],
      );
    },
  );
}
