part of '../stint_lacquer.dart';

const _places = [
  LucideIcons.sun,
  LucideIcons.listChecks,
  LucideIcons.folderKanban,
  LucideIcons.clock3,
  LucideIcons.settings2,
];

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => LacquerToaster(child: pane));
  StintController get c => widget.model;
  StintWords get w => c.words;
  LacquerThemeData get theme => LacquerTheme.of(context);
  final search = TextEditingController();
  late final tasksTable = _TaskTable(c);
  final taskNavigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();
  late final projectTree = ProjectTree(c, LacquerTreeController<String>.new);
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
      final choice = await showLacquerDialog<bool>(
        context: context,
        builder: (ctx) => LacquerDialog(
          title: Text(w.dirty),
          content: Text(w.leaveMessage),
          actions: [
            LacquerButton.text(
              onPressed: () => Navigator.pop(ctx),
              child: Text(w.cancel),
            ),
            // Discard throws the edits away: an outlined key in the danger
            // ink, never the fill.
            LacquerButton(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(w.discard),
            ),
            LacquerButton.primary(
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
      showLacquerToast(notices.forDetail(context), w.saved);
    }
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  void palette() {
    if (!c.signedIn || deciding || c.tourStep != null) return;
    showLacquerCommandPalette(
      context,
      hintText: w.findCommand,
      commands: [
        for (final p in Place.values)
          LacquerCommand(label: Text(w.place(p)), onPressed: () => go(p)),
        LacquerCommand(label: Text(w.addEntry), onPressed: addTime),
        LacquerCommand(label: Text(w.takeTour), onPressed: takeTour),
        if (c.draft != null)
          LacquerCommand(
            label: Text(w.save),
            shortcut: shortcut(LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  /// A square key with [glyph] on it, named by [label].
  Widget glyphKey(IconData glyph, String label, VoidCallback? action) =>
      LacquerTooltip(
        message: label,
        child: LacquerIconButton(
          icon: Icon(glyph),
          semanticLabel: label,
          onPressed: action,
        ),
      );

  // A phone has no keyboard to press K on: there the key shows the search
  // glyph, as the palette searches the app's commands.
  Widget get command => MediaQuery.sizeOf(context).width < 600
      ? glyphKey(LucideIcons.search, w.commands, palette)
      : glyphKey(
          LucideIcons.command,
          '${w.commands}  ${shortcut(LogicalKeyboardKey.keyK)}',
          palette,
        );

  Widget dataBody(Widget Function() ready) => switch (c.state) {
    DataState.ready => ready(),
    DataState.error => LacquerStatusView(
      status: LacquerStatus.error,
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      actions: [
        LacquerButton(
          icon: const Icon(LucideIcons.refreshCw),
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
        spacing: LacquerSpacing.small,
        children: [
          for (var i = 0; i < 4; i++) const LacquerSkeleton(height: _rowHeight),
        ],
      ),
    ),
  };

  /// The words of a phone's bar in large text: at the largest size that keeps
  /// the longest place whole in its fifth, one size for all five.
  TextStyle? _barWords(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 600) return null;
    const size = 11.5;
    final style = LacquerTheme.of(context).textTheme.body.copyWith(
      fontSize: size,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.3,
    );
    final longest = Place.values
        .map((p) => textWidth(context, w.place(p), style))
        .reduce(math.max);
    final room = width / Place.values.length - 9;
    return longest <= room
        ? null
        : TextStyle(fontSize: size * room / longest, letterSpacing: 0);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      final places = _barWords(ctx);
      if (!c.signedIn) {
        return LacquerScreen(
          body: LacquerStatusView(
            status: LacquerStatus.success,
            title: Text(w.signedOut),
            actions: [
              LacquerButton.primary(
                onPressed: () => c.signIn(true),
                child: Text(w.returnToStudio),
              ),
            ],
          ),
        );
      }
      return LacquerTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            LacquerTourStep(
              target: spot,
              side: side,
              title: w.tour[i].$1,
              description: Text(w.tour[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: LacquerScaffold(
          destinations: [
            for (final p in Place.values)
              LacquerDestination(
                icon: Icon(_places[p.index]),
                label: Text(w.place(p), style: places),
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
            child: LacquerListTile(
              leading: _Avatar(id: 'maya', name: c.personName('maya')),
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

/// Stint's mark: a lacquer plaque with a brass rim and a timer on it, the
/// name in capitals beside it.
class _StintMark extends StatelessWidget {
  const _StintMark();

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final colors = theme.colors;
    return Semantics(
      label: 'Stint',
      header: true,
      excludeSemantics: true,
      child: Row(
        spacing: LacquerSpacing.medium,
        children: [
          SizedBox.square(
            dimension: 36,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.lacquer,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: colors.metal),
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                ),
              ),
              child: Center(
                child: Icon(
                  LucideIcons.timer,
                  size: 18,
                  color: colors.onLacquer,
                ),
              ),
            ),
          ),
          Flexible(child: Text('STINT', style: theme.textTheme.title)),
        ],
      ),
    );
  }
}

/// A teammate's avatar: Lacquer's own, with their initials.
class _Avatar extends StatelessWidget {
  const _Avatar({super.key, required this.id, required this.name});
  final String id, name;

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: LacquerAvatar(name: name, size: 36));
}

/// From this width a short sheet opens as a dialog in the middle of the
/// window, and the task opens beside the list.
const double _tabletWidth = 600;

/// A coming row's height while the data loads.
const double _rowHeight = 56;
