part of '../stint_ledger.dart';

extension _TimesAndPreferences on _BookState {
  Widget timesheet() => LedgerScreen(
    topBar: bar(w.time),
    body: load(
      () => LayoutBuilder(
        builder: (ctx, box) {
          final view = c.timeView;
          final wide =
              box.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) >= 820;
          final tabs = LedgerTabs(
            tabs: [for (final v in TimeView.values) Text(w.timeView(v))],
            selectedIndex: view.index,
            onSelected: (i) => c.showTime(TimeView.values[i]),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24,
            children: [
              if (wide)
                Row(
                  spacing: 40,
                  children: [
                    Expanded(child: tabs),
                    SizedBox(width: 320, child: _weekSwitch()),
                  ],
                )
              else ...[
                tabs,
                _weekSwitch(),
              ],
              switch (view) {
                TimeView.timesheet => _Spread(
                  main: _weekHours(),
                  side: _entryDays(all: wide),
                ),
                TimeView.report => _report(
                  half: wide ? (box.maxWidth - 40) / 2 : null,
                ),
              },
            ],
          );
        },
      ),
    ),
  );

  Widget _weekSwitch() => Row(
    children: [
      action(LucideIcons.chevronLeft, w.previousWeek, () => c.shiftWeek(-1)),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: LayoutBuilder(
            builder: (ctx, box) => Text(
              _unbrokenDates(w.weekRange(c.week, compact: box.maxWidth < 320)),
              semanticsLabel: w.weekRange(c.week),
              textAlign: TextAlign.center,
              style: ink.barTitle,
            ),
          ),
        ),
      ),
      action(LucideIcons.chevronRight, w.nextWeek, () => c.shiftWeek(1)),
    ],
  );

  /// The week's hours on Ledger's hatched gauge against their target, its
  /// days under them, and the key that logs more.
  Widget _weekHours() {
    final total = c.totalMinutes(c.week), target = c.settings.weekTarget;
    final (:hours, :scale) = c.weekProgress;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        LedgerHead(Text(w.weekTotal)),
        ExcludeSemantics(
          child: Text(w.duration(total), style: ink.figureMedium),
        ),
        Semantics(
          label: w.weekTotal,
          value: w.ofTarget(total, target),
          excludeSemantics: true,
          child: LedgerGauge(
            ratio: hours / scale,
            startLabel: Text(w.duration(0)),
            endLabel: Text(w.duration(target)),
          ),
        ),
        Text(
          '${w.weekTarget}$_dot${w.toTarget(total, target)}',
          style: ink.bodySmall.colored(ink.textSecondary),
        ),
        _weekChart(c.week),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: LedgerButton.filled(
            Text(w.addEntry),
            icon: Icon(LucideIcons.plus),
            onPressed: addEntry,
          ),
        ),
      ],
    );
  }

  /// The week's entries, a fold for each day worked.
  Widget _entryDays({required bool all}) {
    final week = c.week, entries = c.entriesFor(week);
    final large = largeText(context);
    String logged(DateTime day) =>
        w.duration(c.dailyMinutes(week)[day.weekday - 1]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LedgerHead(Text(w.entries)),
        // The empty card keeps the 14 the week total's figure stands below
        // its head: flush, it sat on the head's words.
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: LedgerEmptyState(title: Text(w.noEntries)),
          )
        else
          LedgerAccordion<DateTime>(
            expanded: c.openDays(week, all: all),
            onExpansionChanged: (days) => c.unfoldDays(week, days),
            children: [
              for (final day in c.daysWorked(week))
                LedgerDisclosure(
                  value: day,
                  // The rule is drawn close under a line: two need room.
                  title: Padding(
                    padding: EdgeInsets.symmetric(vertical: large ? 10 : 0),
                    child: Text(
                      [w.dayHeading(day), if (large) logged(day)].join('\n'),
                    ),
                  ),
                  note: large ? null : Text(logged(day)),
                  child: LedgerRows(
                    children: [
                      for (final e in entries.where((e) => e.date == day))
                        LedgerRow(
                          title: Text(w.text(e.note)),
                          subtitle: Text(c.projectName(e.project)),
                          trailingSubtitle: Text(
                            '${w.clock(e.start)}–${w.clock(e.end)}',
                          ),
                          value: Text(
                            w.duration(e.end - e.start),
                            style: ink.amount,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Future<void> addEntry() async {
    final form = GlobalKey<_EntryFormState>();
    final yes = await LedgerSheet.show<bool>(
      context,
      title: w.addEntry,
      builder: (_) => [_EntryForm(c, key: form)],
      foot: (sheet) => [
        LedgerButton(Text(w.cancel), onPressed: () => Navigator.pop(sheet)),
        LedgerButton.filled(
          Text(w.addEntry),
          onPressed: () {
            if (form.currentState!.add()) Navigator.pop(sheet, true);
          },
        ),
      ],
    );
    if (yes == true && mounted) LedgerToast.show(context, w.entrySaved);
  }

  Widget preferences() {
    final p = c.settings;
    return LedgerScreen(
      topBar: bar(w.settings),
      body: _Spread(
        main: _FormColumn(
          children: [
            LedgerHead(Text(w.preferences)),
            LedgerField(
              labelText: w.appearance,
              child: LedgerSegmentedControl<Appearance>(
                options: Appearance.values,
                value: p.appearance,
                labelOf: w.appearanceName,
                onChanged: (v) => p.update(() => p.appearance = v),
              ),
            ),
            LedgerSelect(
              labelText: w.textSize,
              items: [
                LedgerSelectItem(value: 0.0, label: w.system),
                for (final v in {1.0, 1.5, 2.0, ?p.scale}.toList()..sort())
                  LedgerSelectItem(value: v, label: w.percent(v)),
              ],
              value: p.scale ?? 0,
              onChanged: (v) => p.update(() => p.scale = v == 0 ? null : v),
            ),
            // A select: four languages' names overflow a segmented row on a phone.
            LedgerSelect(
              labelText: w.languageLabel,
              items: [
                for (final l in StintLanguage.values)
                  LedgerSelectItem(value: l, label: l.nativeName),
              ],
              value: p.language,
              onChanged: (v) => p.update(() => p.language = v),
            ),
            LedgerSelect(
              labelText: w.density,
              value: widget.density,
              onChanged: widget.onDensity,
              items: [
                LedgerSelectItem(
                  value: LedgerDensity.standard,
                  label: w.standard,
                ),
                LedgerSelectItem(
                  value: LedgerDensity.comfortable,
                  label: w.comfortable,
                ),
                LedgerSelectItem(
                  value: LedgerDensity.compact,
                  label: w.compact,
                ),
              ],
            ),
            LedgerField(
              labelText: w.weekTarget,
              child: LedgerRulerPicker(
                value: p.weekTarget / 60,
                min: 5,
                max: 60,
                majorEvery: 5,
                valueFormat: w.hoursFormat,
                semanticLabel: w.weekTarget,
                onChanged: (hours) =>
                    p.update(() => p.weekTarget = (hours * 60).round()),
              ),
            ),
          ],
        ),
        side: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 22,
          children: [
            LedgerSlip(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  LedgerHead(Text(w.account)),
                  Text(w.text(team.first.name), style: ink.sheetTitle),
                  Text(w.teamName, style: ink.meta),
                ],
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: LedgerButton(
                Text(w.signOut),
                isDestructiveAction: true,
                icon: Icon(LucideIcons.logOutDir),
                onPressed: () async {
                  final yes = await LedgerDialog.show(
                    context,
                    title: w.signOutMessage,
                    type: LedgerDialogType.destructive,
                    confirmLabel: w.signOut,
                    cancelLabel: w.cancel,
                  );
                  if (mounted && yes == true) c.signIn(false);
                },
              ),
            ),
            LedgerSlip(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  LedgerHead(Text(w.about)),
                  Text(w.aboutDetail, style: ink.body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// [range] with a break only between its two dates, or before the month they
/// share ("16–22 Nov"). A Chinese date is whole as it is.
String _unbrokenDates(String range) => range.contains(' – ')
    ? range
          .split(' – ')
          .map((date) => date.replaceAll(' ', '\u00a0'))
          .join(' – ')
    : range.contains('日')
    ? range
    : range.replaceFirst('–', '\u2060–\u2060');

class _EntryForm extends StatefulWidget {
  const _EntryForm(this.c, {super.key});
  final StintController c;
  @override
  State<_EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<_EntryForm> {
  late final d = EntryDraft(
    widget.c.week == mondayOf(studyToday) ? studyToday : widget.c.week,
  );
  @override
  void dispose() {
    d.dispose();
    super.dispose();
  }

  /// Saves the entry, or shows what it still needs.
  bool add() => widget.c.addEntry(d);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: d,
    builder: (ctx, _) {
      final c = widget.c, w = c.words;
      final errors = d.submitted ? d.errors(w) : const <String, String>{};
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 18,
        children: [
          if (errors.isNotEmpty) _Errors(errors.values),
          LedgerDateTimePicker(
            labelText: w.starts,
            value: d.startsAt,
            firstDate: DateTime(2020),
            lastDate: DateTime(2040, 12, 31),
            currentDate: studyToday,
            use24hFormat: true,
            errorText: errors['start'],
            onChanged: d.setStart,
          ),
          _ClockLine(
            label: w.ends,
            minute: d.end,
            words: w,
            onChanged: (v) => d.update(() => d.end = v),
          ),
          if (errors['end'] case final e?)
            Semantics(
              liveRegion: true,
              child: Text(
                e,
                style: context.ledgerTheme.bodySmall.copyWith(
                  color: context.ledgerTheme.danger,
                ),
              ),
            ),
          LedgerSelect(
            labelText: w.project,
            value: d.project,
            items: [
              for (final p in projects)
                LedgerSelectItem(value: p.id, label: w.text(p.name)),
            ],
            errorText: errors['project'],
            onChanged: (v) => d.update(() => d.project = v),
          ),
          LedgerTextArea(
            labelText: w.note,
            hintText: w.noteHint,
            minLines: 2,
            maxLines: 5,
            errorText: errors['note'],
            onChanged: (v) => d.update(() => d.note = v),
          ),
        ],
      );
    },
  );
}
