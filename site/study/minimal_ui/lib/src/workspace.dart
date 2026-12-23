part of '../stint_minimal.dart';

const _icons = [
  LucideIcons.calendarDays,
  LucideIcons.listChecks,
  LucideIcons.folderKanban,
  LucideIcons.clock3,
  LucideIcons.settings2,
];

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => MinimalToaster(child: pane));
  StintController get c => widget.model;
  StintWords get w => c.words;
  final taskNavigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();
  late final budget = BudgetText(c);
  final search = TextEditingController();
  bool deciding = false;

  // What the tour points at on Today.
  final timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      weekSpot = GlobalKey(),
      commandSpot = GlobalKey();

  /// The day of a week whose bar was pressed, read out over the chart.
  (DateTime, int)? bar;
  void readBar(DateTime week, int day) => setState(() => bar = (week, day));

  /// [key] held with the platform's shortcut key: "⌘ S" on macOS and iOS,
  /// "Ctrl+S" elsewhere.
  String shortcut(LogicalKeyboardKey key) => stintShortcut(context, key);

  @override
  void dispose() {
    search.dispose();
    budget.dispose();
    super.dispose();
  }

  Future<bool> mayLeave() async {
    if (c.draft?.dirty != true) return true;
    if (deciding) return false;
    deciding = true;
    try {
      final choice = await showMinimalDialog<bool>(
        context,
        builder: (ctx) => MinimalDialog(
          title: Text(w.dirty),
          message: Text(w.leaveMessage),
          actions: [
            RawDialogAction(
              label: w.cancel,
              onPressed: () => Navigator.pop(ctx),
            ),
            // Discard throws the edits away, in the destructive fill.
            RawDialogAction(
              label: w.discard,
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, false),
            ),
            RawDialogAction(
              label: w.save,
              isDefaultAction: true,
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      );
      return mounted && choice != null && (!choice || c.saveTask());
    } finally {
      deciding = false;
    }
  }

  Future<void> go(Place place) async {
    if (!await mayLeave() || !mounted) return;
    if (c.draft != null) {
      c.openTask(null);
      await WidgetsBinding.instance.endOfFrame;
    }
    if (mounted) c.navigate(place);
  }

  Future<void> open(Task t) async {
    if (c.draft?.task.id == t.id) return;
    if (await mayLeave() && mounted) c.openTask(t);
  }

  void saveShortcut() {
    if (c.signedIn &&
        c.place == Place.tasks &&
        c.draft?.dirty == true &&
        c.saveTask()) {
      releaseSaveFocus();
      showMinimalSnackBar(notices.forDetail(context), w.saved);
    }
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  void palette() {
    if (!c.signedIn || deciding || c.tourStep != null) return;
    MinimalCommand.show(
      context,
      title: w.commands,
      hintText: w.findCommand,
      emptyTitle: Text(w.noCommands),
      actions: [
        for (final p in Place.values)
          MinimalCommandItem(
            w.place(p),
            icon: Icon(_icons[p.index]),
            onSelected: () => go(p),
          ),
        MinimalCommandItem(
          w.addEntry,
          icon: Icon(LucideIcons.timer),
          onSelected: addTime,
        ),
        MinimalCommandItem(
          w.takeTour,
          icon: Icon(LucideIcons.circleQuestionMark),
          onSelected: takeTour,
        ),
        if (c.draft != null)
          MinimalCommandItem(
            w.save,
            shortcut: shortcut(LogicalKeyboardKey.keyS),
            onSelected: saveShortcut,
          ),
      ],
    );
  }

  MinimalIconButton icon(IconData glyph, String label, VoidCallback? action) =>
      MinimalIconButton(
        Icon(glyph),
        semanticLabel: label,
        onPressed: action,
        variant: MinimalIconButtonVariant.ghost,
      );
  // A phone has no keyboard to press K on: the key shows the look's search
  // glyph there, as the palette searches the app's commands.
  Widget get commandKey => MediaQuery.sizeOf(context).width < 600
      ? MinimalTooltip(
          message: w.commands,
          child: icon(LucideIcons.search, w.commands, palette),
        )
      : MinimalTooltip(
          message: '${w.commands}  ${shortcut(LogicalKeyboardKey.keyK)}',
          child: icon(LucideIcons.command, w.commands, palette),
        );
  Widget get brand => Builder(
    builder: (context) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const MinimalIconTile(Icon(LucideIcons.timer), size: 30),
        const SizedBox(width: 10),
        Flexible(child: Text('Stint', style: context.minimalTheme.h2)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) {
      final t = context.minimalTheme;
      if (!c.signedIn) {
        return MinimalScaffold(
          body: MinimalEmptyState(
            icon: Icon(LucideIcons.logOutDir),
            title: Text(w.signedOut),
            actionLabel: Text(w.returnToStudio),
            onAction: () => c.signIn(true),
          ),
        );
      }
      return MinimalTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            MinimalTourStep(
              target: spot,
              side: side,
              title: w.tour[i].$1,
              description: Text(w.tour[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: ColoredBox(
          color: t.background,
          child: RawAdaptiveShell(
            showNavigation: c.draft == null && c.openedProject == null,
            destinations: [
              for (final p in Place.values)
                RawNavigationDestination(
                  label: w.place(p),
                  icon: Icon(_icons[p.index]),
                ),
            ],
            selectedIndex: c.place.index,
            onDestinationSelected: (i) => go(Place.values[i]),
            destinationBuilder: (ctx, item, details) {
              final selected = details.states.contains(WidgetState.selected);
              final focused = details.states.contains(WidgetState.focused);
              final side = details.mode == RawNavigationMode.sidebar;
              final ink = selected ? t.foreground : t.mutedForeground;
              final glyph = IconTheme(
                data: IconThemeData(size: 18, color: ink),
                child: item.icon,
              );
              final style = (side ? t.body : t.caption).copyWith(
                color: ink,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              );
              final text = LayoutBuilder(
                builder: (ctx, box) {
                  // A tab too narrow for German's 'Zeiterfassung' on one line
                  // (a phone at a large text size) names it 'Stunden'; its
                  // spoken name stays whole.
                  final short =
                      !side &&
                      item.label == w.time &&
                      textWidth(
                            ctx,
                            w.time,
                            style.copyWith(fontWeight: FontWeight.w600),
                          ) >
                          box.maxWidth;
                  return Text(
                    short ? w.timeShort : item.label,
                    style: style,
                    textAlign: side ? TextAlign.start : TextAlign.center,
                  );
                },
              );
              return Container(
                alignment: side ? AlignmentDirectional.centerStart : null,
                constraints: BoxConstraints(minHeight: side ? 44 : 54),
                padding: EdgeInsets.symmetric(
                  horizontal: side ? 12 : 2,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: selected ? t.muted : null,
                  border: Border.all(
                    color: focused ? t.ring : t.background.withValues(alpha: 0),
                  ),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: side
                    ? Row(
                        children: [
                          glyph,
                          const SizedBox(width: 11),
                          Expanded(child: text),
                        ],
                      )
                    : details.mode == RawNavigationMode.bar
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [glyph, const SizedBox(height: 2), text],
                      )
                    : Center(child: glyph),
              );
            },
            navigationBuilder: (ctx, nav) {
              final bar = nav.mode == RawNavigationMode.bar,
                  side = nav.mode == RawNavigationMode.sidebar;
              final destinations = nav.destinations;
              final scaler = MediaQuery.textScalerOf(ctx);
              int tabFlex(Place place) {
                if (scaler.scale(1) <= 1.4) return 1;
                final labelWidth = TextPainter.computeWidth(
                  text: TextSpan(
                    text: w.place(place),
                    style: t.caption.copyWith(fontWeight: FontWeight.w600),
                  ),
                  textDirection: Directionality.of(ctx),
                  textScaler: scaler,
                );
                return (labelWidth + 8).ceil();
              }

              return Container(
                width: bar
                    ? null
                    : side
                    ? 214 *
                          MediaQuery.textScalerOf(ctx).scale(1).clamp(1.0, 1.4)
                    : 64,
                decoration: BoxDecoration(
                  color: t.card,
                  border: bar
                      ? Border(top: t.rule)
                      : BorderDirectional(end: t.rule),
                ),
                child: SafeArea(
                  child: bar
                      ? Row(
                          children: [
                            for (final place in Place.values)
                              Expanded(
                                flex: tabFlex(place),
                                child: destinations[place.index],
                              ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                side ? 18 : 8,
                                0,
                                side ? 18 : 8,
                                22,
                              ),
                              // On the page title's line, the middle of the
                              // 52 bar.
                              child: StintSideName(
                                middle: 52 / 2,
                                child: side
                                    ? brand
                                    : const MinimalIconTile(
                                        Icon(LucideIcons.timer),
                                      ),
                              ),
                            ),
                            if (side)
                              Padding(
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                  18,
                                  14,
                                  12,
                                  8,
                                ),
                                child: Text(
                                  w.teamName,
                                  style: t.caption.copyWith(
                                    color: t.mutedForeground,
                                  ),
                                ),
                              ),
                            for (final d in destinations)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                ),
                                child: d,
                              ),
                          ],
                        ),
                ),
              );
            },
            body: Semantics(
              container: true,
              child: StintPane.body(
                child: switch (c.place) {
                  Place.today => today(),
                  Place.tasks => tasks(),
                  Place.projects => projectsPlace(),
                  Place.time => time(),
                  Place.settings => settings(),
                },
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget dataBody(Widget Function() ready) => switch (c.state) {
    DataState.ready => ready(),
    DataState.loading => Semantics(
      label: w.loading,
      liveRegion: true,
      child: const MinimalSkeleton.text(lines: 6),
    ),
    DataState.error => MinimalErrorState(
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      onRetry: c.refresh,
    ),
  };
}

/// Rows that press, one under another on the page's own lines, a rule between
/// them. Each row's wash runs 12 past them at either side, as a disclosure's
/// does, and covers the rules above and under it. A row pads itself with
/// [_washPadding].
class _WashRows extends StatelessWidget {
  const _WashRows(this.rows);
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final rule = context.minimalTheme.rule;
    return MinimalListSection(
      gutter: false,
      dividers: const MinimalDividers.none(),
      children: [
        for (final (i, row) in rows.indexed)
          DecoratedBox(
            decoration: BoxDecoration(
              border: i == rows.length - 1 ? null : Border(bottom: rule),
            ),
            child: StintRow(
              reach: EdgeInsets.fromLTRB(
                MinimalSpacing.s12,
                rule.width,
                MinimalSpacing.s12,
                0,
              ),
              row: row,
            ),
          ),
      ],
    );
  }
}

/// The padding of a row among [_WashRows]: the words on the page's lines.
EdgeInsets _washPadding(BuildContext context) => EdgeInsets.fromLTRB(
  MinimalSpacing.s12,
  MinimalSpacing.s8 + context.minimalTheme.rule.width,
  MinimalSpacing.s12,
  MinimalSpacing.s8,
);

/// A tile's style with [_washPadding].
MinimalStyle _washed(BuildContext context) =>
    MinimalStyle(padding: WidgetStatePropertyAll(_washPadding(context)));
