part of '../stint_hologram.dart';

const _places = [
  LucideIcons.sun,
  LucideIcons.listChecks,
  LucideIcons.folderKanban,
  LucideIcons.clock3,
  LucideIcons.settings2,
];

/// The gaps of a page: between a group's parts, and between its groups.
const double _gap = 12, _section = 24;

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => HologramToaster(child: pane));
  StintController get c => widget.model;
  StintWords get w => c.words;
  HologramThemeData get theme => HologramTheme.of(context);
  final search = TextEditingController();
  final taskNavigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();
  late final projectTree = ProjectTree(c, HologramTreeController<String>.new);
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

  bool get phone => MediaQuery.sizeOf(context).width < 600;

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
      final choice = await showHologramDialog<bool>(
        context: context,
        builder: (ctx) => HologramDialog(
          title: Text(w.dirty),
          content: Text(w.leaveMessage),
          actions: [
            HologramButton.text(
              onPressed: () => Navigator.pop(ctx),
              child: Text(w.cancel),
            ),
            // Discard throws the edits away: a key in the danger light.
            HologramButton(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(w.discard),
            ),
            HologramButton.primary(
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
      showHologramToast(notices.forDetail(context), Text(w.saved));
    }
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  void palette() {
    if (!c.signedIn || deciding || c.tourStep != null) return;
    showHologramCommandPalette(
      context,
      hintText: w.findCommand,
      emptyText: w.noMatches,
      commands: [
        for (final p in Place.values)
          HologramCommand(
            label: w.place(p),
            icon: Icon(_places[p.index]),
            onPressed: () => go(p),
          ),
        HologramCommand(
          label: w.addEntry,
          icon: const Icon(LucideIcons.plus),
          onPressed: addTime,
        ),
        HologramCommand(
          label: w.takeTour,
          icon: const Icon(LucideIcons.circleQuestionMark),
          onPressed: takeTour,
        ),
        if (c.draft != null)
          HologramCommand(
            label: w.save,
            icon: const Icon(LucideIcons.save),
            shortcut: shortcut(LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  /// A key with [glyph] on it, named by [label].
  Widget glyphKey(IconData glyph, String label, VoidCallback? action) =>
      HologramTooltip(
        message: label,
        child: HologramIconButton(
          icon: Icon(glyph),
          semanticLabel: label,
          onPressed: action,
        ),
      );

  // A phone has no keyboard to press K on: there the key shows the search
  // glyph, as the palette searches the app's commands.
  Widget get command => phone
      ? glyphKey(LucideIcons.search, w.commands, palette)
      : glyphKey(
          LucideIcons.command,
          '${w.commands}  ${shortcut(LogicalKeyboardKey.keyK)}',
          palette,
        );

  Widget dataBody(Widget Function() ready) => switch (c.state) {
    DataState.ready => ready(),
    DataState.error => HologramStatusView(
      icon: const Icon(LucideIcons.cloudOff),
      tone: HologramTone.danger,
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      actions: [
        HologramButton(
          icon: const Icon(LucideIcons.refreshCw),
          onPressed: c.refresh,
          child: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
        ),
      ],
    ),
    // Each coming row a faint plane its height, a scan passing over it.
    DataState.loading => Semantics(
      label: w.loading,
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          for (var i = 0; i < 4; i++)
            const HologramSkeleton(height: 56, radius: 10),
        ],
      ),
    ),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      if (!c.signedIn) {
        return _Screen(
          body: HologramStatusView(
            icon: const Icon(LucideIcons.logOut),
            tone: HologramTone.success,
            title: Text(w.signedOut),
            actions: [
              HologramButton.primary(
                onPressed: () => c.signIn(true),
                child: Text(w.returnToStudio),
              ),
            ],
          ),
        );
      }
      // A phone's bar is too narrow for German's 'Zeiterfassung' and
      // 'Einstellungen', and Arabic's 'الإعدادات': there they are 'Stunden'
      // and 'Optionen', and 'الضبط'.
      final bar =
          HologramScaffold.modeFor(MediaQuery.sizeOf(ctx).width) ==
          RawNavigationMode.bar;
      return HologramTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            HologramTourStep(
              target: spot,
              side: side,
              title: Text(w.tour[i].$1),
              body: Text(w.tour[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: HologramScaffold(
          destinations: [
            for (final p in Place.values)
              HologramDestination(
                icon: Icon(_places[p.index]),
                label: switch (p) {
                  Place.projects when bar => w.projectsShort,
                  Place.time when bar => w.timeShort,
                  Place.settings when bar => w.settingsShort,
                  _ => w.place(p),
                },
              ),
          ],
          selectedIndex: c.place.index,
          onDestinationSelected: (i) => go(Place.values[i]),
          showNavigation: c.draft == null && c.openedProject == null,
          header: const _StintMark(),
          // The one main action, a new time entry: a key over the rail's
          // places, a key with words in the side column. A phone's shell
          // would float it over the page, where it covers what lies under it
          // at any scroll (on Today, the week's hours). There each page has
          // its own key instead: Today its timer, Time Add entry under its
          // week, Tasks a floating New task; Settings has nothing to add.
          action: bar
              ? null
              : HologramTooltip(
                  message: w.addEntry,
                  child: HologramFloatingButton(
                    icon: const Icon(LucideIcons.plus),
                    semanticLabel: w.addEntry,
                    onPressed: addTime,
                  ),
                ),
          wideAction: HologramButton.primary(
            icon: const Icon(LucideIcons.plus),
            onPressed: addTime,
            child: Text(w.addEntry),
          ),
          footer: StintRowSemantics(
            label: '${w.account}, ${c.personName('maya')}',
            onTap: () => go(Place.settings),
            child: HologramListRow(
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

/// A place's page: its bar over [body], which scrolls in the page's
/// margins at most [maxWidth] wide, and a [footer] that stays.
class _Screen extends StatefulWidget {
  const _Screen({
    required this.body,
    this.topBar,
    this.footer,
    this.scroll = true,
    this.maxWidth = _measure,
  });

  final Widget body;
  final Widget? topBar, footer;
  final bool scroll;
  final double maxWidth;

  @override
  State<_Screen> createState() => _ScreenState();
}

class _ScreenState extends State<_Screen> {
  final scroller = ScrollController();

  @override
  void dispose() {
    scroller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final margin = narrow ? 16.0 : 24.0;
    Widget measured(Widget child) => Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.maxWidth),
        child: child,
      ),
    );
    final body = widget.scroll
        ? HologramScrollArea(
            controller: scroller,
            child: SingleChildScrollView(
              controller: scroller,
              // Room at the end for a floating key; a page with a foot strip
              // has its keys there, and none floats over it.
              padding: EdgeInsets.fromLTRB(
                margin,
                margin,
                margin,
                widget.footer == null ? 96 : margin,
              ),
              child: measured(widget.body),
            ),
          )
        : Padding(
            padding: EdgeInsets.fromLTRB(margin, margin, margin, 0),
            child: measured(widget.body),
          );
    return SafeArea(
      top: widget.topBar == null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?widget.topBar,
          Expanded(child: body),
          // The foot, a rule along its top. A toast stands above it, as a
          // Scaffold keeps a snackbar above its footer buttons.
          if (widget.footer case final footer?)
            RawToasterKeepClear(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const HologramDivider(space: 1),
                  Padding(
                    padding: EdgeInsets.fromLTRB(margin, 12, margin, 12),
                    child: measured(footer),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Stint's mark: a disc of light with a timer in it, the name beside it.
class _StintMark extends StatelessWidget {
  const _StintMark();

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return Semantics(
      label: 'Stint',
      header: true,
      excludeSemantics: true,
      child: Row(
        spacing: 12,
        children: [
          HologramSurface(
            kind: HologramSurfaceKind.control,
            states: const {WidgetState.selected},
            radius: 999,
            child: SizedBox.square(
              dimension: 36,
              child: Center(
                child: Icon(
                  LucideIcons.timer,
                  size: 18,
                  color: theme.colors.ink,
                ),
              ),
            ),
          ),
          Flexible(child: Text('Stint', style: theme.textTheme.title)),
        ],
      ),
    );
  }
}

/// A teammate's avatar: their initials in a disc of light.
class _Avatar extends StatelessWidget {
  const _Avatar({super.key, required this.id, required this.name});
  final String id, name;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: HologramAvatar(initials: _initials(name), size: 36),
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
