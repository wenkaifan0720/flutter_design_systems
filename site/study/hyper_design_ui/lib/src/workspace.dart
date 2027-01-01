part of '../stint_hyper_design.dart';

extension _Look on BuildContext {
  /// The app round the page, as HyperOS has it.
  _WorkspaceState get workspace => host as _WorkspaceState;
  HyperThemeData get look => HyperTheme.of(this);
  HyperColors get colors => look.colors;

  /// The app's one colour; white on the sky.
  Color get accent =>
      colors.isScene ? colors.accent : look.feel.accent ?? colors.accent;

  /// How far the theme's corners are from the standard ones.
  double get corners => look.feel.corners ?? HyperFeel.standard.corners!;
}

/// Today is the phone's weather page: the running time stands in the sky as its
/// one large figure, and what the day holds lies on glass under it. Every other
/// place is white groups on grey. On the documentation's drawn phone the island
/// says there what runs.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _HyperKit();

  final _page = GlobalKey();

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      commandSpot = GlobalKey();

  double get _width => MediaQuery.sizeOf(context).width;

  /// Whether the window is a phone's: one page, its main action beside the bar.
  bool get phone => _width < 600;

  /// Whether the places stand at the window's side.
  bool get wide => _width >= hyperWideWidth;

  /// Whether the projects and the chats stand there too.
  @override
  bool get beside => _width >= 1180 + 272 * ((_scale - 1).clamp(0, .35));

  double get _scale => MediaQuery.textScalerOf(context).scale(16) / 16;

  /// Search, over any page.
  void openSearch() {
    if (!maySearch) return;
    showHyperCommandPalette(
      context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          HyperCommand(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            shortcut: command.label == w.save
                ? stintShortcut(context, LogicalKeyboardKey.keyS)
                : null,
            icon: command.leading,
            onPressed: command.run,
          ),
      ],
    );
  }

  @override
  Widget? get searchAct => beside ? null : _search;

  Widget get _search => _Tool(
    HyperIcons.search,
    label: w.searchOrAsk,
    // A phone has no keys to press.
    hint: wide ? stintSearchTip(context, w, between: '  ') : null,
    onPressed: openSearch,
  );

  /// What a phone's button beside the bar begins: what the open place is made
  /// of, and on Today any of them.
  Widget get _begin {
    final (label, act) = switch (c.place) {
      Place.tasks => (w.newTask, create),
      Place.projects => (w.newProject, newProject),
      Place.time => (w.addEntry, addTime),
      Place.chats => (w.newChat, newChat),
      _ => (w.startNew, null),
    };
    return Builder(
      builder: (anchor) => HyperFloatingActionButton(
        icon: const HyperIcon(HyperIcons.add),
        semanticLabel: label,
        onPressed: act ?? () => startNew(anchor),
      ),
    );
  }

  /// The button that begins what a place is made of: in words where there is
  /// room.
  Widget _begins(String label, VoidCallback act) => Builder(
    builder: (context) => context.isPhone
        ? _Tool(HyperIcons.add, label: label, onPressed: act)
        : kit.button(context, label, act, sign: kit.sign(StudioSign.add)),
  );

  Widget _place() => switch (c.place) {
    Place.today => today(),
    Place.tasks => TasksPlace(host: this),
    // It is built like Today, and a page of its own.
    Place.time => KeyedSubtree(key: const ValueKey(Place.time), child: time()),
    Place.settings => SettingsPage(told: told),
    Place.projects => roomsPlace(this, overview: overview),
    _ => chatsPlace(this),
  };

  /// The open page, and over it the grown island where the documentation draws a
  /// phone round the app. Every other window has none, and no room for it.
  Widget _under(Widget page) => Builder(
    builder: (context) {
      final island = StintIsland.maybeOf(context)?.place;
      return Stack(
        fit: StackFit.expand,
        children: [
          page,
          if (island != null)
            _Island(place: island, shows: _Island.hasFor(this)),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) return _signedOut();
      const places = Place.tabs;
      // Under one key, it keeps what is open as the window changes.
      final body = KeyedSubtree(
        key: _page,
        child: Semantics(
          container: true,
          child: StintPane.body(
            notch: StintNotch.atBoth,
            centred: true,
            child: _place(),
          ),
        ),
      );
      // Among the projects and chats at the side the open one is marked itself.
      final within = switch (c.place) {
        Place.projects => c.openedProject != null,
        Place.chats => c.openedChat != null,
        _ => false,
      };
      final look = HyperTheme.of(context);
      return HyperTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            HyperTourStep(
              target: spot,
              side: side,
              title: Text(w.tourSteps[i].$1),
              body: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: HyperTheme(
          data: c.place == Place.today ? _onSky(look) : look,
          child: HyperScaffold(
            // A tablet's Settings has no way back of its own.
            showNavigation:
                wide || !opened || (!phone && c.place == Place.settings),
            backdrop: c.place == Place.today
                ? _skyOf(look, c.settings.accent)
                : null,
            destinations: [
              for (final place in places)
                HyperDestination(
                  icon: HyperIcon(_placeIcons[place]!),
                  label: w.nameOf(place),
                  badge: waitingIn(place) > 0
                      ? w.number(waitingIn(place))
                      : null,
                  badgeLabel: waitingWords(place),
                ),
            ],
            selectedIndex: beside && within ? -1 : places.indexOf(c.place),
            onDestinationSelected: (i) => go(places[i]),
            floatingAction: phone ? _begin : null,
            sideActions: [
              KeyedSubtree(key: beside ? commandSpot : null, child: _search),
              Builder(
                builder: (anchor) => _Tool(
                  HyperIcons.add,
                  label: w.startNew,
                  onPressed: () => startNew(anchor),
                ),
              ),
              _Tool(
                HyperIcons.settingsOutline,
                label: w.settings,
                onPressed: () => go(Place.settings),
              ),
            ],
            sideChildren: beside ? _side() : const [],
            body: _under(body),
          ),
        ),
      );
    },
  );

  Widget _signedOut() => SafeArea(
    child: Center(
      child: HyperStatusView(
        icon: const HyperIcon(HyperIcons.user),
        title: Text(w.signedOut),
        message: Text(w.teamName),
        actions: [
          HyperButton.primary(
            onPressed: () => c.signIn(true),
            child: Text(w.returnToStudio),
          ),
        ],
      ),
    ),
  );
}

/// The places' icons, filled as the phone's own bar has them.
const _placeIcons = {
  Place.today: HyperIcons.home,
  Place.tasks: HyperIcons.checklist,
  Place.projects: HyperIcons.folder,
  Place.time: HyperIcons.clockFilled,
  Place.chats: HyperIcons.chat,
};
