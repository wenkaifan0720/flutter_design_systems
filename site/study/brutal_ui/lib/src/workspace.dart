part of '../stint_brutal.dart';

const _places = [
  LucideIcons.calendarDays,
  LucideIcons.listChecks,
  LucideIcons.folderKanban,
  LucideIcons.clock3,
  LucideIcons.settings2,
];

class _Studio extends StatefulWidget {
  const _Studio({
    super.key,
    required this.controller,
    required this.density,
    required this.onDensity,
  });
  final StintController controller;
  final BrutalDensity density;
  final ValueChanged<BrutalDensity> onDensity;
  @override
  State<_Studio> createState() => _StudioState();
}

class _StudioState extends State<_Studio> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => BrutalToaster(child: pane));
  StintController get c => widget.controller;
  StintWords get w => c.words;
  final navigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();
  late final projectTree = ProjectTree(c, BrutalTreeController<String>.new);
  late final budget = BudgetText(c);
  final search = TextEditingController();
  late final tasksTable = _TaskTable(c);
  bool prompting = false;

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
    tasksTable.dispose();
    projectTree.dispose();
    budget.dispose();
    super.dispose();
  }

  Future<bool?> confirm(
    String question,
    String accept,
    String decline, {
    String? message,
    bool destructive = false,
  }) => showBrutalDialog<bool>(
    context: context,
    builder: (ctx) => BrutalDialog(
      title: Text(question),
      content: message == null ? null : Text(message),
      actions: [
        BrutalDialogAction(
          label: Text(decline),
          onPressed: () => Navigator.pop(ctx, false),
        ),
        BrutalDialogAction(
          label: Text(accept),
          isDefaultAction: true,
          isDestructiveAction: destructive,
          onPressed: () => Navigator.pop(ctx, true),
        ),
      ],
    ),
  );

  Future<bool> mayLeave() async {
    if (c.draft?.dirty != true) return true;
    if (prompting) return false;
    prompting = true;
    try {
      // Three cells, the main one last: Discard throws the edits away, in
      // the danger colour.
      final choice = await showBrutalDialog<bool>(
        context: context,
        builder: (ctx) => BrutalDialog(
          title: Text(w.dirty),
          content: Text(w.leaveMessage),
          actions: [
            BrutalDialogAction(
              label: Text(w.cancel),
              onPressed: () => Navigator.pop(ctx),
            ),
            BrutalDialogAction(
              label: Text(w.discard),
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, false),
            ),
            BrutalDialogAction(
              label: Text(w.save),
              isDefaultAction: true,
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      );
      return mounted && choice != null && (!choice || c.saveTask());
    } finally {
      prompting = false;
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
    if (c.draft?.task.id != t.id && await mayLeave() && mounted) c.openTask(t);
  }

  void save() {
    if (c.signedIn &&
        !prompting &&
        c.place == Place.tasks &&
        c.draft?.dirty == true &&
        c.saveTask()) {
      releaseSaveFocus();
      showBrutalToast(notices.forDetail(context), w.saved);
    }
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  Future<void> palette() async {
    if (!c.signedIn || prompting || c.tourStep != null) return;
    final selected = await showBrutalDialog<BrutalCommand>(
      context: context,
      builder: (ctx) => Semantics(
        namesRoute: true,
        label: w.commands,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 460),
          child: BrutalCommandPalette(
            autofocus: true,
            hintText: w.findCommand,
            emptyText: w.noCommands,
            onSelected: (command) => Navigator.pop(ctx, command),
            commands: [
              for (final p in Place.values)
                BrutalCommand(
                  label: w.place(p),
                  icon: Icon(_places[p.index]),
                  onPressed: () => go(p),
                ),
              BrutalCommand(
                label: w.addEntry,
                icon: Icon(LucideIcons.timer),
                onPressed: addEntry,
              ),
              BrutalCommand(
                label: w.takeTour,
                icon: Icon(LucideIcons.circleQuestionMark),
                onPressed: takeTour,
              ),
              if (c.draft != null)
                BrutalCommand(
                  label: w.save,
                  shortcut: shortcut(LogicalKeyboardKey.keyS),
                  onPressed: save,
                ),
            ],
          ),
        ),
      ),
    );
    if (mounted) selected?.onPressed?.call();
  }

  Widget bar(String title, {bool refresh = false, bool tour = false}) =>
      BrutalAppBar(
        title: Text(title),
        actions: [
          if (refresh)
            BrutalAppBarAction(
              icon: const Icon(LucideIcons.refreshCw),
              semanticLabel: w.refresh,
              onPressed: c.refresh,
            ),
          if (tour)
            BrutalAppBarAction(
              icon: const Icon(LucideIcons.circleQuestionMark),
              semanticLabel: w.takeTour,
              onPressed: takeTour,
            ),
          // Commands in words on every page, as Today says it: a ⌘ glyph
          // elsewhere, and on a phone, named a key the reader may not have.
          // Where the words would push the page's own title off a phone (large
          // text), the cell takes the search glyph and keeps the name to speak.
          KeyedSubtree(
            key: tour ? commandSpot : null,
            child: _roomForWords
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: BrutalButton.text(
                      onPressed: palette,
                      child: Text(w.commands),
                    ),
                  )
                : BrutalAppBarAction(
                    icon: const Icon(LucideIcons.search),
                    semanticLabel: w.commands,
                    onPressed: palette,
                  ),
          ),
        ],
      );

  bool get _roomForWords =>
      MediaQuery.sizeOf(context).width /
          MediaQuery.textScalerOf(context).scale(1) >=
      240;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      if (!c.signedIn) {
        return BrutalScreen(
          body: BrutalStateView(
            state: BrutalState.success,
            title: Text(w.signedOut),
            actions: [
              BrutalButton.filled(
                child: Text(w.returnToStudio),
                onPressed: () => c.signIn(true),
              ),
            ],
          ),
        );
      }
      return BrutalTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            BrutalTourStep(
              target: spot,
              side: side,
              title: w.tour[i].$1,
              body: w.tour[i].$2,
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: BrutalScaffold(
          // The name on the places' glyph edge, where the brand's room starts.
          brand: LayoutBuilder(
            builder: (ctx, box) => Padding(
              padding: EdgeInsets.symmetric(
                horizontal: box.maxWidth < 100 ? 12 : 0,
              ),
              child: Align(
                alignment: box.maxWidth < 100
                    ? Alignment.center
                    : AlignmentDirectional.centerStart,
                child: Semantics(
                  header: true,
                  label: 'Stint',
                  excludeSemantics: true,
                  child: Text(
                    box.maxWidth < 100 ? 'S' : 'Stint',
                    style: ctx.brutalTheme.textTheme.title,
                  ),
                ),
              ),
            ),
          ),
          destinations: [
            for (final p in Place.values)
              BrutalDestination(
                icon: Icon(_places[p.index]),
                label: Text(w.place(p)),
              ),
          ],
          showNavigation: c.draft == null && c.openedProject == null,
          selectedIndex: c.place.index,
          onDestinationSelected: (i) => go(Place.values[i]),
          body: StintPane.body(
            child: switch (c.place) {
              Place.today => today(),
              Place.tasks => tasks(),
              Place.projects => projectsPlace(),
              Place.time => time(),
              Place.settings => settings(),
            },
          ),
        ),
      );
    },
  );

  Widget loaded(Widget Function() ready) => switch (c.state) {
    DataState.ready => ready(),
    DataState.loading => Semantics(
      liveRegion: true,
      label: w.loading,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          BrutalSkeleton(height: 54),
          BrutalSkeleton(height: 64),
          BrutalSkeleton(height: 64),
          BrutalSkeleton(height: 64),
        ],
      ),
    ),
    DataState.error => BrutalStateView(
      state: BrutalState.error,
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      actions: [
        BrutalButton.filled(
          onPressed: c.refresh,
          child: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
        ),
      ],
    ),
  };

  Widget weekChart(DateTime week) => BrutalBarChart(
    labels: [for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i))],
    series: [
      BrutalSeries(w.logged, [
        for (final n in c.dailyMinutes(week)) n / 60,
      ], color: context.brutalTheme.colors.foreground),
    ],
    // Hours as the week reads them everywhere (4h, 30m), never a bare or
    // decimal figure.
    valueFormat: RawChartValueFormat.custom(
      (hours, _, _) => w.duration((hours * 60).round()),
    ),
    semanticLabel: w.logged,
    // Its axis counts grow with the reader's text: so does the chart, or
    // at 200% they stand on one another.
    height:
        132 + 56 * (MediaQuery.textScalerOf(context).scale(1) - 1).clamp(0, 1),
  );
}

class _Columns extends StatelessWidget {
  const _Columns({
    required this.first,
    required this.second,
    this.secondFirstOnPhone = false,
  });
  final bool secondFirstOnPhone;
  final Widget first, second;
  static const double gap = 32;

  /// Whether a page this wide holds the two side by side.
  static bool abreast(BuildContext context, double width) =>
      width >= 780 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (ctx, box) {
      if (abreast(ctx, box.maxWidth)) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap,
          children: [
            Expanded(child: first),
            Expanded(child: second),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: secondFirstOnPhone ? [second, first] : [first, second],
      );
    },
  );
}
