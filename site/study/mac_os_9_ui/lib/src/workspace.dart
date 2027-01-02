part of '../stint_mac_os_9.dart';

extension _Look on BuildContext {
  MacOs9ThemeData get look => MacOs9Theme.of(this);

  MacOs9Grid get grid => MacOs9Grid.of(this);

  /// The size of [pixels] of the look.
  double px(num pixels) => grid.size(pixels);

  /// The app round the page, as Mac OS 9 has it.
  _WorkspaceState get macOs9 => host as _WorkspaceState;

  /// Whether the app itself is on a phone. A small window on a desk has a
  /// phone's room, and is none.
  bool get inHand => host.context.isPhone;
}

class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => _MacOs9Kit(MacOs9Grid.of(context));

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      commandSpot = GlobalKey();

  /// Search, over any page.
  void openSearch() {
    if (!maySearch) return;
    showMacOs9CommandPalette(
      context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          MacOs9Command(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            icon: command.leading,
            onPressed: command.run,
          ),
      ],
    );
  }

  /// A desk holds the list of places, a page and a talk at once; less room holds
  /// one window at a time.
  @override
  bool get beside => MediaQuery.sizeOf(context).width >= 1024;

  // In a wider window Search stands in the menu bar.
  @override
  Widget? get searchAct => context.isPhone
      ? _IconAct(
          icon: MacOs9Icons.search,
          label: w.searchOrAsk,
          act: openSearch,
          bare: true,
        )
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
      return MacOs9Tour(
        steps: [
          for (final (i, spot) in [
            needsSpot,
            timerSpot,
            planSpot,
            commandSpot,
          ].indexed)
            MacOs9TourStep(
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
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _MenuBar(),
        Expanded(
          child: beside
              ? _Desk(this)
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Notices stand in the middle of the window.
                    const StintSide(child: _PlaceIcons()),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: context.px(8)),
                        child: _one(),
                      ),
                    ),
                    RawToasterKeepClear(
                      edge: RawKeepClearEdge.end,
                      child: SizedBox(width: context.px(8)),
                    ),
                  ],
                ),
        ),
      ],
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
      bar: MacOs9NavigationBar(
        selectedIndex: Place.tabs.indexOf(c.place.inBar),
        onDestinationSelected: (i) => go(Place.tabs[i]),
        destinations: [
          for (final place in Place.tabs)
            MacOs9Destination(
              label: w.nameOf(place),
              icon: _Picture(_pictureOf(place)),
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
              child: MacOs9Window(
                title: Text(w.workspace),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: context.px(20),
                  children: [
                    const _Picture(_watch),
                    KitText(
                      w.signedOut,
                      textAlign: TextAlign.center,
                      style: context.kit.text(context).name,
                    ),
                    MacOs9Button(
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

/// The places as icons on the desk itself, beside the one window a middling
/// screen has room for.
class _PlaceIcons extends StatelessWidget {
  const _PlaceIcons();

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    return RawNavigationSafeArea(
      child: SizedBox(
        // As wide as the longest name of a place.
        width: context.px(92) * StintTextSize.of(context).clamp(1.0, 1.6),
        child: SingleChildScrollView(
          primary: false,
          padding: EdgeInsets.symmetric(vertical: context.px(12)),
          child: Column(
            spacing: context.px(14),
            children: [
              for (final place in [...Place.tabs, Place.settings])
                () {
                  final waiting = host.waitingIn(place);
                  return _DeskIcon(
                    label: [
                      w.nameOf(place),
                      if (waiting > 0) '(${w.number(waiting)})',
                    ].join(' '),
                    spoken: [
                      w.nameOf(place),
                      if (waiting > 0) host.waitingWords(place),
                    ].join(w.listSeparator),
                    picture: _Picture(_pictureOf(place), times: 2),
                    selected: c.place == place,
                    onPressed: () => host.go(place),
                  );
                }(),
            ],
          ),
        ),
      ),
    );
  }
}
