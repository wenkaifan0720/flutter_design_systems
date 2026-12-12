part of '../stint_civic.dart';

extension _HoursAndSettings on _ServiceState {
  Widget timePage() {
    final view = c.timeView;
    return Padding(
      padding: EdgeInsetsDirectional.only(end: _frameEnd),
      child: CivicPageBody(
        title: Text(w.time),
        maxWidth: CivicLayout.maxContentWidth,
        children: [
          load(
            () => LayoutBuilder(
              builder: (ctx, box) {
                final wide =
                    box.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) >= 680;
                final tabs = CivicTabBar(
                  selectedIndex: view.index,
                  onTap: (i) => c.showTime(TimeView.values[i]),
                  tabs: [
                    for (final v in TimeView.values)
                      CivicTab(label: Text(w.timeView(v))),
                  ],
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 24,
                  children: [
                    if (wide)
                      Row(
                        spacing: 24,
                        children: [
                          Expanded(child: tabs),
                          SizedBox(width: 340, child: _weekSwitch()),
                        ],
                      )
                    else ...[
                      tabs,
                      _weekSwitch(),
                    ],
                    switch (view) {
                      TimeView.timesheet => _sides(
                        _weekCard(),
                        _entryDays(wide: wide),
                        wide: wide,
                      ),
                      TimeView.report => _report(),
                    },
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// [leading] and [trailing] side by side where the page is [wide], else one
  /// under the other.
  Widget _sides(Widget leading, Widget trailing, {required bool wide}) => wide
      ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 24,
          children: [
            Expanded(child: leading),
            Expanded(child: trailing),
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 24,
          children: [leading, trailing],
        );

  Widget _weekSwitch() => LayoutBuilder(
    builder: (ctx, box) {
      final visible = w
          .weekRange(c.week, compact: box.maxWidth < 530)
          .split(' – ')
          .map((date) => date.replaceAll(' ', '\u00a0'))
          .join(' – ');
      return Row(
        children: [
          icon(
            w.arabic ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
            w.previousWeek,
            () => c.shiftWeek(-1),
          ),
          Expanded(
            child: Text(
              visible,
              semanticsLabel: w.weekRange(c.week),
              textAlign: TextAlign.center,
              style: ctx.civicText.headingM,
            ),
          ),
          icon(
            w.arabic ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
            w.nextWeek,
            () => c.shiftWeek(1),
          ),
        ],
      );
    },
  );

  /// The week's hours against their target, its days, and the button that logs
  /// more.
  Widget _weekCard() {
    final total = c.totalMinutes(c.week), target = c.settings.weekTarget;
    final (:hours, scale: full) = c.weekProgress;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final text = context.civicText;
    final gauge = CivicGauge(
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
        Text(w.weekTarget, style: text.bodySmall),
        Text(w.duration(target), style: text.headingM),
        Text(w.toTarget(total, target), style: text.bodySmall),
      ],
    );
    return CivicSummaryCard(
      title: Text(w.weekTotal),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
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
            chart(c.week),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: CivicButton(
                icon: const Icon(LucideIcons.plus),
                onPressed: newEntry,
                child: Text(w.addEntry),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The week's entries, a section for each day with its total.
  Widget _entryDays({required bool wide}) {
    final week = c.week, entries = c.entriesFor(week);
    final days = c.daysWorked(week).toList();
    final open = c.openDays(week, all: wide);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CivicSectionHeader(title: Text(w.entries)),
        if (days.isEmpty)
          CivicEmptyState(title: Text(w.noEntries))
        else
          CivicAccordion(
            showAllLabel: w.showAllDays,
            hideAllLabel: w.hideAllDays,
            expanded: {
              for (final (i, day) in days.indexed)
                if (open.contains(day)) i,
            },
            onExpandedChanged: (sections) =>
                c.unfoldDays(week, {for (final i in sections) days[i]}),
            sections: [
              for (final day in days)
                CivicAccordionSection(
                  title: w.dayHeading(day),
                  summary: w.duration(c.dailyMinutes(week)[day.weekday - 1]),
                  child: CivicListGroup(
                    children: [
                      for (final e in entries.where((e) => e.date == day))
                        CivicListRow(
                          title: Text(w.text(e.note)),
                          subtitle: Text(
                            '${c.projectName(e.project)}${w.dot}${w.clock(e.start)}–${w.clock(e.end)}',
                          ),
                          trailing: Text(w.duration(e.end - e.start)),
                          showChevron: false,
                        ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Future<void> newEntry() async {
    if (!c.signedIn) return;
    final saved = await Navigator.of(context, rootNavigator: true).push(
      CivicSheetPage<bool>(child: _EntryPage(controller: c))
          .createRoute(context),
    );
    if (saved == true && mounted) CivicToast.show(context, w.entrySaved);
  }

  Widget settingsPage() {
    final p = c.settings;
    return CivicPageBody(
      title: Text(w.settings),
      children: [
        CivicSectionHeader(title: Text(w.preferences)),
        CivicRadioGroup<Appearance>(
          labelText: w.appearance,
          groupValue: p.appearance,
          onChanged: (v) {
            if (v != null) p.update(() => p.appearance = v);
          },
          children: [
            for (final a in Appearance.values)
              CivicRadio(value: a, labelText: w.appearanceName(a)),
          ],
        ),
        const SizedBox(height: 24),
        CivicSelect<double>(
          labelText: w.textSize,
          value: p.scale ?? 0,
          items: [
            CivicSelectItem(value: 0, label: w.system),
            for (final s in {1.0, 1.5, 2.0, ?p.scale}.toList()..sort())
              CivicSelectItem(value: s, label: w.percent(s)),
          ],
          onChanged: (s) => p.update(() => p.scale = s == 0 ? null : s),
        ),
        const SizedBox(height: 24),
        CivicRadioGroup<StintLanguage>(
          labelText: w.languageLabel,
          groupValue: p.language,
          onChanged: (v) {
            if (v != null) p.update(() => p.language = v);
          },
          children: [
            for (final l in StintLanguage.values)
              CivicRadio(value: l, labelText: l.nativeName),
          ],
        ),
        const SizedBox(height: 24),
        CivicFieldset(
          labelText: w.weekTarget,
          children: [
            CivicRulerPicker(
              value: p.weekTarget / 60,
              min: 5,
              max: 60,
              majorEvery: 5,
              format: (hours, _) => w.duration((hours * 60).round()),
              semanticLabel: w.weekTarget,
              onChanged: (hours) =>
                  p.update(() => p.weekTarget = (hours * 60).round()),
            ),
          ],
        ),
        const SizedBox(height: 32),
        CivicSummaryCard(
          title: Text(w.about),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(w.aboutDetail),
              CivicSummaryList(
                rows: [
                  CivicSummaryRow(
                    label: w.account,
                    value: Text(c.personName(team.first.id)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: CivicLink(onPressed: signOut, child: Text(w.signOut)),
        ),
      ],
    );
  }

  Future<void> signOut() async {
    final yes = await showCivicDialog<bool>(
      context: context,
      builder: (ctx) => CivicDialog(
        title: Text(w.signOut),
        content: Text(w.signOutMessage),
        actions: [
          CivicButton(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(w.signOut),
          ),
          CivicLink(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(w.cancel),
          ),
        ],
      ),
    );
    if (yes == true && mounted) c.signIn(false);
  }
}

class _EntryPage extends StatefulWidget {
  const _EntryPage({required this.controller});
  final StintController controller;
  @override
  State<_EntryPage> createState() => _EntryPageState();
}

class _EntryPageState extends State<_EntryPage> {
  late final entry = EntryDraft(
    widget.controller.week == mondayOf(studyToday)
        ? studyToday
        : widget.controller.week,
  );
  final anchors = {
    for (final label in ['start', 'end', 'project', 'note']) label: GlobalKey(),
  };
  final noteFocus = FocusNode();
  @override
  void dispose() {
    entry.dispose();
    noteFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: entry,
    builder: (ctx, _) {
      final c = widget.controller, w = c.words;
      final errors = entry.submitted
          ? entry.errors(w)
          : const <String, String>{};
      return CivicScaffold(
        // The service's header, and the question page's back link above
        // the question (a back arrow beside the service's name read as
        // "Back to Stint"), as the task form has it.
        topBar: const CivicTopBar(
          title: Text('Stint'),
          emblem: Icon(LucideIcons.clipboardList),
        ),
        body: CivicPageBody(
          backLink: CivicBackLink(
            label: Text(w.back),
            onPressed: () => Navigator.pop(ctx),
          ),
          title: Text(w.addEntry),
          errorSummary: errors.isEmpty
              ? null
              : CivicErrorSummary(
                  title: Text(_problem(w)),
                  errors: [
                    for (final e in errors.entries)
                      CivicErrorSummaryItem(
                        text: e.value,
                        onPressed: () {
                          final target = anchors[e.key]?.currentContext;
                          if (target != null) {
                            Scrollable.ensureVisible(target, alignment: .25);
                          }
                          if (e.key == 'note') noteFocus.requestFocus();
                        },
                      ),
                  ],
                ),
          action: CivicButton(
            onPressed: () {
              if (c.addEntry(entry)) Navigator.pop(ctx, true);
            },
            child: Text(w.addEntry),
          ),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: [
                CivicDateTimePicker(
                  key: anchors['start'],
                  labelText: w.starts,
                  value: entry.startsAt,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2040, 12, 31),
                  currentDate: studyToday,
                  errorText: errors['start'],
                  onChanged: entry.setStart,
                ),
                _TimeAnswer(
                  key: anchors['end'],
                  label: w.ends,
                  minute: entry.end,
                  error: errors['end'],
                  change: (v) => entry.update(() => entry.end = v),
                ),
                CivicSelect(
                  key: anchors['project'],
                  labelText: w.project,
                  value: entry.project,
                  errorText: errors['project'],
                  items: [
                    for (final p in projects)
                      CivicSelectItem(value: p.id, label: w.text(p.name)),
                  ],
                  onChanged: (v) => entry.update(() => entry.project = v),
                ),
                CivicTextField(
                  key: anchors['note'],
                  labelText: w.note,
                  focusNode: noteFocus,
                  hintText: w.noteHint,
                  errorText: errors['note'],
                  minLines: 2,
                  maxLines: 5,
                  onChanged: (v) => entry.update(() => entry.note = v),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}
