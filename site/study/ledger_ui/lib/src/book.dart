part of '../stint_ledger.dart';

const _marks = [
  LucideIcons.bookOpen,
  LucideIcons.listChecks,
  LucideIcons.folderKanban,
  LucideIcons.clock3,
  LucideIcons.slidersHorizontal,
];

class _Book extends StatefulWidget {
  const _Book({
    super.key,
    required this.controller,
    required this.density,
    required this.onDensity,
  });
  final StintController controller;
  final LedgerDensity density;
  final ValueChanged<LedgerDensity> onDensity;
  @override
  State<_Book> createState() => _BookState();
}

class _BookState extends State<_Book> {
  StintController get c => widget.controller;
  StintWords get w => c.words;
  LedgerThemeData get ink => context.ledgerTheme;
  final navigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();
  late final budget = BudgetText(c);
  final search = TextEditingController();
  // Where the search's clear key stands: over the field's end, outside it.
  final searchEnd = LayerLink();
  bool asking = false;

  // What the tour points at on Today.
  final timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      weekSpot = GlobalKey(),
      commandSpot = GlobalKey();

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
    if (asking) return false;
    asking = true;
    try {
      // LedgerDialog takes two acts, so it asks only whether to discard:
      // Save stays on the form.
      final discard = await LedgerDialog.show(
        context,
        title: w.dirty,
        body: w.discardMessage,
        type: LedgerDialogType.destructive,
        confirmLabel: w.discard,
        cancelLabel: w.keepEditing,
      );
      return mounted && discard == true;
    } finally {
      asking = false;
    }
  }

  Future<void> go(Place p) async {
    if (!await mayLeave() || !mounted) return;
    if (c.draft != null) {
      c.openTask(null);
      await WidgetsBinding.instance.endOfFrame;
    }
    if (mounted) c.navigate(p);
  }

  Future<void> open(Task t) async {
    if (c.draft?.task.id != t.id && await mayLeave() && mounted) c.openTask(t);
  }

  void save() {
    if (c.signedIn &&
        !asking &&
        c.place == Place.tasks &&
        c.draft?.dirty == true &&
        c.saveTask()) {
      releaseSaveFocus();
      LedgerToast.show(context, w.saved);
    }
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  Future<void> palette() async {
    if (!c.signedIn || asking || c.tourStep != null) return;
    await LedgerCommandPalette.show(
      context,
      hint: w.findCommand,
      commands: [
        for (final place in Place.values)
          LedgerCommand(label: w.place(place), onPressed: () => go(place)),
        LedgerCommand(label: w.addEntry, onPressed: addEntry),
        LedgerCommand(label: w.takeTour, onPressed: takeTour),
        if (c.draft != null)
          LedgerCommand(
            label: w.save,
            shortcut: shortcut(LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  Widget action(IconData icon, String label, VoidCallback? press) =>
      LedgerTooltip(
        message: label,
        child: LedgerIconButton.outlined(
          Icon(icon),
          key: ValueKey(label),
          semanticLabel: '',
          onPressed: press,
        ),
      );
  Widget wordmark({bool rail = false, bool homeLink = false}) {
    final mark = ExcludeSemantics(
      child: rail
          ? const LedgerBrandMark(size: 30)
          : LedgerWordmark(
              Text('Stint'),
              size: homeLink
                  ? LedgerWordmarkSize.large
                  : LedgerWordmarkSize.regular,
            ),
    );
    if (!homeLink) return Semantics(label: 'Stint', child: mark);
    return LedgerPressable(
      onTap: () => go(Place.today),
      role: LedgerPressRole.link,
      semanticLabel: 'Stint, ${w.today}',
      excludeChild: true,
      child: RawTapTargetPadding(child: mark),
    );
  }

  Widget sideNavigation(
    RawNavigationMode mode,
    List<LedgerNavItem> items,
    ValueChanged<int> choose,
  ) {
    final rail = mode == RawNavigationMode.rail;
    return SizedBox(
      width: rail ? LedgerSideBar.railWidth : LedgerSideBar.width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: BoxDecoration(
              color: ink.sideBarFill,
              border: BorderDirectional(end: BorderSide(color: ink.border)),
            ),
            padding: EdgeInsetsDirectional.fromSTEB(
              rail ? 0 : 32,
              0,
              rail ? 0 : 18,
              0,
            ),
            alignment: rail
                ? Alignment.topCenter
                : AlignmentDirectional.topStart,
            // On the page title's line: the head stands 40 down, its title
            // (44) under a 16 kicker and an 8 gap.
            child: StintSideName(
              middle: 40 + 16 + 8 + 44 / 2,
              child: wordmark(rail: rail, homeLink: true),
            ),
          ),
          Expanded(
            child: LedgerSideBar(
              items: items,
              selectedIndex: c.place.index,
              onDestinationSelected: choose,
              extended: !rail,
            ),
          ),
        ],
      ),
    );
  }

  Widget bar(
    String title, {
    bool refresh = false,
    VoidCallback? add,
    bool tour = false,
    String? meta,
    String? italic,
  }) => Builder(
    builder: (ctx) {
      final narrow = MediaQuery.sizeOf(ctx).width < 600;
      final strip = LedgerBarSlotScope.of(ctx) == LedgerBarSlot.strip;
      final actions = <Widget>[
        if (strip || !narrow) ...[
          if (add != null) action(LucideIcons.listPlus, w.newTask, add),
          if (refresh) action(LucideIcons.rotateCw, w.refresh, c.refresh),
          if (tour)
            action(LucideIcons.circleQuestionMark, w.takeTour, takeTour),
          // A phone has no keyboard to press K on: the key shows the search
          // glyph there, as the palette searches the app's commands.
          KeyedSubtree(
            key: tour ? commandSpot : null,
            child: narrow
                ? action(LucideIcons.search, w.commands, palette)
                : action(
                    LucideIcons.command,
                    '${w.commands}  ${shortcut(LogicalKeyboardKey.keyK)}',
                    palette,
                  ),
          ),
        ],
      ];
      if (strip && narrow) {
        return Container(
          height: 60,
          decoration: BoxDecoration(
            color: ink.topBarFill,
            border: Border(bottom: BorderSide(color: ink.hairline)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          // The keys stand apart, as the masthead's do on a desk.
          child: Row(
            children: [
              wordmark(),
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: LedgerChromeMetrics.deskToolsGap,
                children: actions,
              ),
            ],
          ),
        );
      }
      return LedgerTopBar(
        title: Text(title),
        titleItalic: stintText(italic),
        meta: Text(meta ?? w.teamName),
        actions: actions,
      );
    },
  );

  Widget load(Widget Function() content) => switch (c.state) {
    DataState.ready => content(),
    DataState.loading => Semantics(
      liveRegion: true,
      label: w.loading,
      child: const LedgerSkeleton(lines: 6),
    ),
    DataState.error => LedgerEmptyState(
      title: Text(w.loadError),
      body: Text(w.retryHelp),
      actionLabel: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
      onActionPressed: c.refresh,
    ),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      if (!c.signedIn) {
        return LedgerScreen(
          body: LedgerEmptyState(
            title: Text(w.signedOut),
            actionLabel: Text(w.returnToStudio),
            onActionPressed: () => c.signIn(true),
          ),
        );
      }
      final width = MediaQuery.sizeOf(ctx).width;
      final mode = width < LedgerAppShell.railFrom
          ? RawNavigationMode.bar
          : width < LedgerLayout.wide
          ? RawNavigationMode.rail
          : RawNavigationMode.sidebar;
      final items = [
        for (final p in Place.values)
          LedgerNavItem(Icon(_marks[p.index]), w.place(p)),
      ];
      void choose(int i) => go(Place.values[i]);
      return LedgerTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            LedgerTourStep(
              target: spot,
              side: side,
              title: w.tour[i].$1,
              description: Text(w.tour[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: RawAdaptiveShell(
          mode: mode,
          showNavigation:
              mode != RawNavigationMode.bar ||
              (c.draft == null && c.openedProject == null),
          destinations: [
            for (final item in items)
              RawNavigationDestination(label: item.label, icon: item.icon),
          ],
          selectedIndex: c.place.index,
          onDestinationSelected: choose,
          destinationBuilder: (ctx, _, d) =>
              LedgerShellDestination(index: d.index, states: d.states),
          navigationBuilder: (ctx, d) => LedgerShellDestinations(
            destinations: d.destinations,
            child: mode == RawNavigationMode.bar
                ? LedgerNavBar(
                    items: items,
                    selectedIndex: c.place.index,
                    onDestinationSelected: choose,
                  )
                : sideNavigation(mode, items, choose),
          ),
          body: Semantics(
            container: true,
            explicitChildNodes: true,
            child: LedgerSideInset(
              inset: 0,
              beside: mode != RawNavigationMode.bar,
              child: StintPane.body(
                child: switch (c.place) {
                  Place.today => today(),
                  Place.tasks => register(),
                  Place.projects => projectsPlace(),
                  Place.time => timesheet(),
                  Place.settings => preferences(),
                },
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// A row that presses, under the pointer and in every state [_reach] past the
/// list's edges at either side: its words stand on those edges, and its fill
/// round them, in the page's margin. The row that is [chosen] wears the ring
/// Ledger marks the current place with.
class _PressRow extends StatelessWidget {
  const _PressRow(
    this.row, {
    required this.onTap,
    this.semanticLabel,
    this.opensInPlace = false,
    this.chosen = false,
    this.control,
  });

  /// What the row says; it takes no press of its own.
  final LedgerRow row;
  final VoidCallback onTap;

  /// What a screen reader says for the row, when not its words.
  final String? semanticLabel;

  /// Whether [onTap] opens something over this page: a button, not a link.
  final bool opensInPlace;
  final bool chosen;

  /// A key at the row's end, on its fill, with its own press.
  final Widget? control;

  static const _reach = 12.0;

  /// The corners of its fill.
  static BorderRadius _corners(LedgerThemeData ink) => BorderRadius.all(
    Radius.circular(ink.shapeScheme.corners.radius(RawCorner.medium)),
  );

  @override
  Widget build(BuildContext context) {
    final ink = context.ledgerTheme;
    final round = _corners(ink);
    return StintRow(
      // Over the rules above and under it: its fill covers them, as in
      // Ledger's table.
      reach: const EdgeInsets.symmetric(
        horizontal: _reach,
        vertical: LedgerLayout.hairline,
      ),
      control: control,
      row: DecoratedBox(
        decoration: BoxDecoration(
          color: chosen ? ink.selectedFill : null,
          borderRadius: round,
          border: chosen ? Border.all(color: ink.selectedRing) : null,
        ),
        child: LedgerPressable(
          role: opensInPlace ? LedgerPressRole.button : LedgerPressRole.link,
          semanticLabel: semanticLabel,
          borderRadius: round,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: _reach,
              vertical: LedgerLayout.hairline,
            ),
            child: row,
          ),
        ),
      ),
    );
  }
}

class _Spread extends StatelessWidget {
  const _Spread({required this.main, required this.side});
  final Widget main, side;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (ctx, space) {
      if (space.maxWidth < 820) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 28,
          children: [main, side],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 40,
        children: [
          Expanded(flex: 3, child: main),
          Expanded(flex: 2, child: side),
        ],
      );
    },
  );
}
