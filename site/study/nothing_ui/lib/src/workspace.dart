part of '../stint_nothing.dart';

extension _Look on BuildContext {
  /// The app round the page, as Nothing has it.
  _WorkspaceState get workspace => host as _WorkspaceState;
  NothingThemeData get look => NothingTheme.of(this);
  NothingColors get colors => look.colors;
}

/// A home screen: the day lies on it as squares and circles of one grid, and an
/// agent is a glyph of dots that plays while it works. A phone and a tablet have
/// the places in a pill over the page's foot, a wide window has everything there
/// is to open beside the page.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _NothingKit();

  final _page = GlobalKey();

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      commandSpot = GlobalKey();

  /// Search, over any page.
  void openSearch() {
    if (!maySearch) return;
    showNothingCommandPalette(
      context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          NothingCommand(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            icon: command.leading,
            onPressed: command.run,
          ),
      ],
    );
  }

  @override
  bool get beside => MediaQuery.sizeOf(context).width >= 1000;

  @override
  Widget? get searchAct => beside
      ? null
      : _Tool(NothingIcons.search, label: w.searchOrAsk, onPressed: openSearch);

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
            child: switch (c.place) {
              Place.today => today(),
              Place.tasks => TasksPlace(host: this),
              Place.projects => roomsPlace(this, overview: overview),
              // It is built like Today, and a page of its own.
              Place.time => KeyedSubtree(
                key: const ValueKey(Place.time),
                child: time(),
              ),
              Place.settings => SettingsPage(told: told),
              _ => chatsPlace(this),
            },
          ),
        ),
      );
      return NothingTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            NothingTourStep(
              target: spot,
              side: side,
              title: Text(w.tourSteps[i].$1),
              body: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: ColoredBox(
          color: context.colors.page,
          child: beside
              ? RawAboveKeyboard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // A notice stands in the middle of the page beside it.
                      const StintSide(child: _SideList()),
                      Expanded(child: body),
                    ],
                  ),
                )
              : NothingScaffold(
                  modeForWidth: (_) => RawNavigationMode.bar,
                  // A tablet's Settings has no way back of its own.
                  showNavigation:
                      !opened ||
                      (!context.isPhone && c.place == Place.settings),
                  destinations: [
                    for (final place in places)
                      NothingDestination(
                        icon: kit.sign(signOfPlace(place)),
                        label: w.nameOf(place),
                        badge: waitingIn(place) > 0
                            ? waitingWords(place)
                            : null,
                      ),
                  ],
                  // None is open in Settings, which is no place of the bar.
                  selectedIndex: places.indexOf(c.place),
                  onDestinationSelected: (i) => go(places[i]),
                  body: body,
                ),
        ),
      );
    },
  );

  /// What begins something new, at the end of a page's bar: its sign on a phone.
  Widget _begins(String label, VoidCallback act) => Builder(
    builder: (context) => context.isPhone
        ? _Tool(NothingIcons.add, label: label, onPressed: act)
        : kit.button(context, label, act, sign: kit.sign(StudioSign.add)),
  );

  Widget _signedOut() => ColoredBox(
    color: context.colors.page,
    child: SafeArea(
      child: Center(
        child: NothingStatusView(
          picture: _Pictures.person,
          title: Text(w.signedOut),
          message: Text(w.teamName),
          actions: [
            NothingButton.primary(
              onPressed: () => c.signIn(true),
              child: Text(w.returnToStudio),
            ),
          ],
        ),
      ),
    ),
  );
}
