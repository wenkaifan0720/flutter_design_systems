part of '../stint_cyberdeck.dart';

const _places = [
  LucideIcons.sun,
  LucideIcons.listChecks,
  LucideIcons.folderKanban,
  LucideIcons.clock3,
  LucideIcons.settings2,
];

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => CyberdeckToaster(child: pane));
  StintController get c => widget.model;
  StintWords get w => c.words;
  CyberdeckThemeData get theme => CyberdeckTheme.of(context);
  final search = TextEditingController();
  final taskNavigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();
  late final projectTree = ProjectTree(c, RawTreeController<String>.new);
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
    projectTree.dispose();
    budget.dispose();
    super.dispose();
  }

  Future<bool> mayLeave() async {
    if (c.draft?.dirty != true) return true;
    if (deciding) return false;
    deciding = true;
    try {
      final choice = await showCyberdeckDialog<bool>(
        context: context,
        builder: (ctx) => CyberdeckDialog(
          title: Text(w.dirty),
          content: Text(w.leaveMessage),
          actions: [
            CyberdeckButton.text(
              onPressed: () => Navigator.pop(ctx),
              child: Text(w.cancel),
            ),
            // Discard throws the edits away: an outlined key in the danger
            // ink, never the fill.
            CyberdeckButton(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(w.discard),
            ),
            CyberdeckButton.primary(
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
      showCyberdeckToast(notices.forDetail(context), Text(w.saved));
    }
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  void palette() {
    if (!c.signedIn || deciding || c.tourStep != null) return;
    showCyberdeckCommandPalette(
      context: context,
      hintText: w.findCommand,
      commands: [
        for (final p in Place.values)
          RawCommand(label: w.place(p), onPressed: () => go(p)),
        RawCommand(label: w.addEntry, onPressed: addTime),
        RawCommand(label: w.takeTour, onPressed: takeTour),
        if (c.draft != null)
          RawCommand(
            label: w.save,
            shortcut: shortcut(LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  /// A square key with [glyph] on it, named by [label].
  Widget glyphKey(IconData glyph, String label, VoidCallback? action) =>
      CyberdeckTooltip(
        message: label,
        child: CyberdeckIconButton(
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
    DataState.error => CyberdeckStatusView(
      kind: CyberdeckStatusKind.error,
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      action: CyberdeckButton(
        icon: const Icon(LucideIcons.refreshCw),
        onPressed: c.refresh,
        child: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
      ),
    ),
    // Each coming row a flat block its height, cut as the row will be.
    DataState.loading => Semantics(
      label: w.loading,
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CyberdeckSpacing.small,
        children: [
          for (var i = 0; i < 4; i++)
            const CyberdeckSkeleton(height: CyberdeckMetrics.rowHeight),
        ],
      ),
    ),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      if (!c.signedIn) {
        return CyberdeckScreen(
          body: CyberdeckStatusView(
            kind: CyberdeckStatusKind.success,
            title: Text(w.signedOut),
            action: CyberdeckButton.primary(
              onPressed: () => c.signIn(true),
              child: Text(w.returnToStudio),
            ),
          ),
        );
      }
      return CyberdeckTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            CyberdeckTourStep(
              target: spot,
              side: side,
              title: w.tour[i].$1,
              body: w.tour[i].$2,
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: CyberdeckScaffold(
          destinations: [
            for (final p in Place.values)
              CyberdeckDestination(
                icon: Icon(_places[p.index]),
                // In capitals as the look sets a plain text's, and all five
                // names of one size: in a bar or a rail the longest decides.
                label: StintFit(
                  names: [for (final p in Place.values) w.place(p)],
                  letters:
                      MediaQuery.sizeOf(ctx).width <
                          CyberdeckMetrics.desktopWidth
                      ? 6
                      : 12,
                  child: StintTitle(
                    CyberdeckTheme.of(ctx).textTheme.lettering.capitals
                        ? upperCaseFor(
                            w.place(p),
                            Localizations.maybeLocaleOf(ctx),
                          )
                        : w.place(p),
                  ),
                ),
                semanticLabel: w.place(p),
              ),
          ],
          selectedIndex: c.place.index,
          onDestinationSelected: (i) => go(Place.values[i]),
          showNavigation: c.draft == null && c.openedProject == null,
          header: const _StintMark(),
          // Cyberdeck's one main action is its fill key: a new time entry,
          // from any place. Over the rail a square key, in the side column a
          // key with words.
          action: LayoutBuilder(
            builder: (_, box) => box.maxWidth < 120
                ? CyberdeckTooltip(
                    message: w.addEntry,
                    child: CyberdeckIconButton(
                      outlined: true,
                      icon: const Icon(LucideIcons.plus),
                      semanticLabel: w.addEntry,
                      onPressed: addTime,
                    ),
                  )
                : StintFit(
                    names: [w.addEntry],
                    letters: 10,
                    child: CyberdeckButton.primary(
                      icon: const Icon(LucideIcons.plus),
                      onPressed: addTime,
                      child: Text(w.addEntry),
                    ),
                  ),
          ),
          // The side column's foot: the account.
          sideFooter: StintRowSemantics(
            label: '${w.account}, ${c.personName('maya')}',
            onTap: () => go(Place.settings),
            // The avatar where the places' glyphs start (36, the tile sets
            // its leading at 32) and the name where their words do (68, the
            // tile keeps 12 before its words).
            child: CyberdeckListTile(
              leading: StintSideAvatar(
                start: 4,
                width: 20,
                child: _Avatar(
                  id: 'maya',
                  name: c.personName('maya'),
                  size: 24,
                ),
              ),
              title: Text(c.personName('maya')),
              subtitle: Text(w.teamName),
              showRule: false,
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

/// Stint's mark: a block of the fill ink cut at its corners with a timer
/// on it, the name in condensed capitals beside it.
class _StintMark extends StatelessWidget {
  const _StintMark();

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final colors = theme.colors;
    return Semantics(
      label: 'Stint',
      header: true,
      excludeSemantics: true,
      // The mark where the places' glyphs start, the name where their words
      // do: the mark's room 20 past the head's start, 32 to the words.
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 20),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 24,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: colors.fill,
                  shape: const BeveledRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(6)),
                  ),
                ),
                child: Center(
                  child: Icon(
                    LucideIcons.timer,
                    size: 14,
                    color: colors.onFill,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(child: Text('STINT', style: theme.textTheme.title)),
          ],
        ),
      ),
    );
  }
}

/// A teammate's avatar: a cut tile with their initials.
class _Avatar extends StatelessWidget {
  const _Avatar({
    super.key,
    required this.id,
    required this.name,
    this.size = 36,
  });
  final String id, name;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CyberdeckAvatar(initials: _initials(name), size: size),
  );
}

/// The first letter of a name's first and last words.
String _initials(String name) {
  final words = name.trim().split(RegExp(r'\s+'));
  if (words.isEmpty || words.first.isEmpty) return '';
  final first = String.fromCharCode(words.first.runes.first);
  if (words.length == 1) return first;
  return first + String.fromCharCode(words.last.runes.first);
}
