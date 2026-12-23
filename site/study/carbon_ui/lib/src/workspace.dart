part of '../stint_carbon.dart';

const _places = [
  CarbonIcons.light,
  CarbonIcons.listChecked,
  CarbonIcons.folder,
  CarbonIcons.time,
  CarbonIcons.settings,
];

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => CarbonToaster(child: pane));
  StintController get c => widget.model;
  StintWords get w => c.words;
  CarbonThemeData get theme => CarbonTheme.of(context);
  final search = TextEditingController();
  late final tasksTable = _TaskTable(c);
  final taskNavigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();
  late final projectTree = ProjectTree(c, CarbonTreeController<String>.new);
  late final budget = BudgetText(c);
  bool deciding = false;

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

  Future<bool> mayLeave() async {
    if (c.draft?.dirty != true) return true;
    if (deciding) return false;
    deciding = true;
    try {
      final choice = await showCarbonDialog<bool>(
        context: context,
        builder: (ctx) => CarbonDialog(
          title: Text(w.dirty),
          content: Text(w.leaveMessage),
          actions: [
            CarbonButton.text(
              onPressed: () => Navigator.pop(ctx),
              child: Text(w.cancel),
            ),
            // Discard throws the edits away: an outlined key in the danger
            // ink, never the fill.
            CarbonButton(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(w.discard),
            ),
            CarbonButton.primary(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(w.save),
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

  Future<void> open(Task task) async {
    if (c.draft?.task.id != task.id && await mayLeave() && mounted) {
      c.openTask(task);
    }
  }

  void save() {
    if (c.signedIn &&
        !deciding &&
        c.place == Place.tasks &&
        c.draft?.dirty == true &&
        c.saveTask()) {
      releaseSaveFocus();
      showCarbonToast(notices.forDetail(context), w.saved);
    }
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  void palette() {
    if (!c.signedIn || deciding || c.tourStep != null) return;
    showCarbonCommandPalette(
      context,
      hintText: w.findCommand,
      commands: [
        for (final p in Place.values)
          CarbonCommand(label: w.place(p), onPressed: () => go(p)),
        CarbonCommand(label: w.addEntry, onPressed: addTime),
        CarbonCommand(label: w.takeTour, onPressed: takeTour),
        if (c.draft != null)
          CarbonCommand(
            label: w.save,
            shortcut: shortcut(LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  /// A square key with [glyph] on it, named by [label].
  Widget glyphKey(IconData glyph, String label, VoidCallback? action) =>
      CarbonTooltip(
        message: label,
        child: CarbonIconButton(
          icon: Icon(glyph),
          semanticLabel: label,
          onPressed: action,
        ),
      );

  // A phone has no keyboard to press K on: there the key shows the search
  // glyph, as the palette searches the app's commands.
  Widget get command => MediaQuery.sizeOf(context).width < 600
      ? glyphKey(CarbonIcons.search, w.commands, palette)
      : glyphKey(
          CarbonIcons.keyboard,
          '${w.commands}  ${shortcut(LogicalKeyboardKey.keyK)}',
          palette,
        );

  Widget dataBody(Widget Function() ready) => switch (c.state) {
    DataState.ready => ready(),
    DataState.error => CarbonStatusView(
      status: CarbonStatus.error,
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      actions: [
        CarbonButton(
          icon: const Icon(CarbonIcons.renew),
          onPressed: c.refresh,
          child: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
        ),
      ],
    ),
    // Each coming row a block its height.
    DataState.loading => Semantics(
      label: w.loading,
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CarbonSpacing.spacing03,
        children: [
          for (var i = 0; i < 4; i++) const CarbonSkeleton(height: _rowHeight),
        ],
      ),
    ),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      if (!c.signedIn) {
        return CarbonScreen(
          body: CarbonStatusView(
            status: CarbonStatus.success,
            title: Text(w.signedOut),
            actions: [
              CarbonButton.primary(
                onPressed: () => c.signIn(true),
                child: Text(w.returnToStudio),
              ),
            ],
          ),
        );
      }
      return CarbonTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            CarbonTourStep(
              target: spot,
              side: side,
              title: w.tour[i].$1,
              body: w.tour[i].$2,
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: CarbonScaffold(
          destinations: [
            for (final p in Place.values)
              CarbonDestination(
                icon: Icon(_places[p.index]),
                label: w.place(p),
              ),
          ],
          selectedIndex: c.place.index,
          onDestinationSelected: (i) => go(Place.values[i]),
          showNavigation: c.draft == null && c.openedProject == null,
          header: const _StintMark(),
          // The side column's foot: the account.
          sideFooter: StintRowSemantics(
            label: '${w.account}, ${c.personName('maya')}',
            onTap: () => go(Place.settings),
            child: CarbonListTile(
              // The avatar on the places' glyphs, the name on their names.
              style: const CarbonStyle(
                padding: WidgetStatePropertyAll(
                  EdgeInsetsDirectional.only(
                    end: CarbonSpacing.spacing04,
                    top: 6,
                    bottom: 6,
                  ),
                ),
              ),
              leading: SizedBox(
                width: 26,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _Avatar(
                    id: 'maya',
                    name: c.personName('maya'),
                    size: 24,
                  ),
                ),
              ),
              title: Text(c.personName('maya')),
              subtitle: Text(w.teamName),
              onTap: () => go(Place.settings),
            ),
          ),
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
}

/// Stint's mark as Carbon's UI shell names a product: a 32 square in the
/// interactive colour with the timer glyph, the name in heading-compact-02.
class _StintMark extends StatelessWidget {
  const _StintMark();

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final colors = theme.colors;
    return Semantics(
      label: 'Stint',
      header: true,
      excludeSemantics: true,
      child: Row(
        spacing: CarbonSpacing.spacing04,
        children: [
          SizedBox.square(
            dimension: 32,
            child: ColoredBox(
              color: colors.interactive,
              child: Center(
                child: Icon(
                  CarbonIcons.timer,
                  size: 20,
                  color: colors.iconOnColor,
                ),
              ),
            ),
          ),
          Flexible(
            child: Text('Stint', style: theme.textTheme.headingCompact02),
          ),
        ],
      ),
    );
  }
}

/// A teammate's avatar: Carbon's own, with their initials.
class _Avatar extends StatelessWidget {
  const _Avatar({
    super.key,
    required this.id,
    required this.name,
    this.size = 36,
    this.onChosen = false,
  });
  final String id, name;
  final double size;

  /// Whether it stands on a chosen row: Carbon fills a chosen row and an
  /// avatar with the same grey, so there it takes the page's ground.
  final bool onChosen;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CarbonAvatar(
      name: name,
      size: size,
      style: onChosen
          ? CarbonStyle(
              backgroundColor: WidgetStatePropertyAll(
                CarbonTheme.of(context).colors.background,
              ),
            )
          : null,
    ),
  );
}

/// From this width a short sheet opens as a dialog in the middle of the
/// window, and the task opens beside the list.
const double _tabletWidth = 600;

/// A coming row's height while the data loads.
const double _rowHeight = 56;

/// An error under a group of rows, set in the danger ink as a field sets
/// its own message.
class _FieldError extends StatelessWidget {
  const _FieldError(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: CarbonSpacing.spacing03),
        child: Text(
          text,
          style: theme.textTheme.bodyCompact01.copyWith(
            color: theme.colors.supportError,
          ),
        ),
      ),
    );
  }
}
