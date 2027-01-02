part of '../stint_windows_95.dart';

extension _Look on BuildContext {
  Win95ThemeData get look => Win95Theme.of(this);

  Win95Grid get grid => Win95Grid.of(this);

  /// The size of [pixels] of the look.
  double px(num pixels) => grid.size(pixels);

  /// The app round the page, with what only this edition has.
  _WorkspaceState get win95 => host as _WorkspaceState;

  /// Whether the app itself is on a phone. A small window on a desk has a
  /// phone's room, and is none.
  bool get inHand => host.context.isPhone;
}

class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => _Win95Kit(Win95Grid.of(context));

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      commandSpot = GlobalKey();

  /// Search, over any page.
  void openSearch() {
    if (!maySearch) return;
    showWin95CommandPalette(
      context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          Win95Command(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            icon: command.leading,
            onPressed: command.run,
          ),
      ],
    );
  }

  /// A desk holds a window for the pages and one for a talk; less room holds one
  /// page at a time.
  @override
  bool get beside => MediaQuery.sizeOf(context).width >= 1024;

  // In a wider window Search stands in the tool bar.
  @override
  Widget? get searchAct => context.isPhone
      ? _IconAct(icon: Win95Icons.search, label: w.searchOrAsk, act: openSearch)
      : null;

  Widget _pageOf(Place place, String? project) => switch (place) {
    Place.today => today(),
    Place.tasks => TasksPlace(host: this),
    Place.projects => switch (project) {
      final id? => RoomPage(id, key: ValueKey(id)),
      null => overview(),
    },
    // It is built like Today, and a page of its own.
    Place.time => KeyedSubtree(key: const ValueKey(Place.time), child: time()),
    _ => SettingsPage(told: told),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) return const _SignedOut();
      return Win95Tour(
        steps: [
          for (final (i, spot) in [
            needsSpot,
            timerSpot,
            planSpot,
            commandSpot,
          ].indexed)
            Win95TourStep(
              target: spot,
              title: Text(w.tourSteps[i].$1),
              body: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: context.isPhone ? _phone(context) : _screen(context),
      );
    },
  );

  Widget _screen(BuildContext context) => _Screen(
    child: SafeArea(
      // The task bar stands on what the system covers at the foot.
      bottom: false,
      child: _Desk(this),
    ),
  );

  /// The one page there is room for.
  Widget _one() => Semantics(
    container: true,
    child: StintPane.body(
      child: switch (c.place) {
        Place.projects => roomsPlace(this, overview: overview),
        Place.chats => chatsPlace(this),
        final place => _pageOf(place, null),
      },
    ),
  );

  Widget _phone(BuildContext context) => _OverKeyboard(
    child: PageWithBar(
      shown: !opened,
      typing: MediaQuery.viewInsetsOf(context).bottom > 0,
      bar: Win95NavigationBar(
        selectedIndex: Place.tabs.indexOf(c.place.inBar),
        onDestinationSelected: (i) => go(Place.tabs[i]),
        destinations: [
          for (final place in Place.tabs)
            Win95Destination(
              label: w.nameOf(place),
              icon: Win95Picture(_pictureOf(place)),
              badge: waitingIn(place) > 0 ? w.number(waitingIn(place)) : null,
              semanticLabel: waitingIn(place) > 0
                  ? [
                      w.nameOf(place),
                      w.questionCount(waitingIn(place)),
                    ].join(w.listSeparator)
                  : null,
            ),
        ],
      ),
      child: _one(),
    ),
  );
}

/// The screen with nobody at it: a window with the way back in.
class _SignedOut extends StatelessWidget {
  const _SignedOut();

  @override
  Widget build(BuildContext context) {
    final w = context.words, c = context.crew.c;
    return _Screen(
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(context.px(16)),
            child: SizedBox(
              width: context.px(320),
              height: context.px(190),
              child: Win95Window(
                title: const Text('Stint'),
                icon: const Win95Picture(_Pictures.clock),
                isResizable: false,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: context.px(20),
                  children: [
                    const Win95Picture(_Pictures.watch),
                    KitText(
                      w.signedOut,
                      textAlign: TextAlign.center,
                      style: context.kit.text(context).name,
                    ),
                    Win95Button(
                      isDefault: true,
                      onPressed: () => c.signIn(true),
                      child: Text(w.returnToStudio),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
