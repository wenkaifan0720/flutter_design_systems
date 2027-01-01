part of '../stint_retro_desktop.dart';

extension _Look on BuildContext {
  RetroDesktopThemeData get desk => RetroDesktopTheme.of(this);

  /// The app round the page, as Retro Desktop has it.
  _WorkspaceState get retro => host as _WorkspaceState;

  /// Whether the app itself is on a phone. A small window on a desk has a
  /// phone's room, and is none.
  bool get inHand => host.context.isPhone;
}

class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _DeskKit();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      commandSpot = GlobalKey();

  @override
  List<Widget> get ownDisplay => [
    SettingLine(
      w.density,
      kit.pick<bool>(
        context,
        label: w.density,
        value: c.settings.compact,
        options: [(false, w.standard), (true, w.compact)],
        onChanged: (v) => c.settings.update(() => c.settings.compact = v),
      ),
    ),
  ];

  /// Search, over any page.
  void openSearch() {
    if (!maySearch) return;
    _find(
      context,
      label: w.searchOrAsk,
      commands: [
        for (final command in commands)
          RawCommand(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            data: command.leading,
            onPressed: command.run,
          ),
      ],
    );
  }

  /// A desk holds the list of places, a page and a talk at once; less room holds
  /// one window at a time.
  @override
  bool get beside => MediaQuery.sizeOf(context).width >= _deskFrom;
  static const _deskFrom = 1024.0;

  // In a wider window Search stands in the menu bar.
  @override
  Widget? get searchAct => context.isPhone
      ? _IconAct(
          icon: LucideIcons.search,
          label: w.searchOrAsk,
          act: openSearch,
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
      final phone = context.isPhone, places = [...Place.tabs];
      final Widget screen;
      if (beside) {
        screen = Column(
          children: [
            const _MenuBar(),
            Expanded(child: _Desk(this)),
          ],
        );
      } else {
        final page = Semantics(
          container: true,
          child: StintPane.body(
            child: switch (c.place) {
              Place.projects => roomsPlace(this, overview: overview),
              Place.chats => chatsPlace(this),
              final place => _pageOf(place, null),
            },
          ),
        );
        screen = phone
            ? RawAdaptiveShell(
                mode: RawNavigationMode.bar,
                showNavigation: !opened,
                selectedIndex: places.indexOf(c.place.inBar),
                onDestinationSelected: (i) => go(places[i]),
                destinations: [
                  for (final place in places)
                    RawNavigationDestination(
                      // What the mark stands for is said.
                      label: [
                        w.nameOf(place),
                        if (waitingIn(place) > 0) waitingWords(place),
                      ].join(w.listSeparator),
                      icon: kit.sign(signOfPlace(place)),
                    ),
                ],
                destinationBuilder: (context, destination, details) =>
                    _Destination(
                      places[details.index],
                      icon: destination.icon,
                      states: details.states,
                    ),
                navigationBuilder: (context, navigation) =>
                    _Strip(places, navigation.destinations),
                body: page,
              )
            : Column(
                children: [
                  const _MenuBar(),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Notices stand in the middle of the window.
                        const StintSide(child: _DeskIcons()),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: _Desk.edge,
                            ),
                            child: page,
                          ),
                        ),
                        const RawToasterKeepClear(
                          edge: RawKeepClearEdge.end,
                          child: SizedBox(width: _Desk.edge),
                        ),
                      ],
                    ),
                  ),
                ],
              );
      }
      return RetroDesktopTour(
        steps: [
          for (final (i, (spot, side)) in [
            // Beside it on a wide window, where it is as high as the page.
            (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
            (timerSpot, beside ? RawPopoverSide.start : RawPopoverSide.below),
            (planSpot, beside ? RawPopoverSide.start : RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            RetroDesktopTourStep(
              target: spot,
              side: side,
              title: w.tourSteps[i].$1,
              description: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: RetroDesktopDesk(child: screen),
      );
    },
  );
}

/// The desk with nobody at it: a window with the way back in.
class _SignedOut extends StatelessWidget {
  const _SignedOut();

  @override
  Widget build(BuildContext context) {
    final w = context.words, c = context.crew.c;
    return RetroDesktopDesk(
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: RetroDesktopWindowScope(
                active: true,
                compact: false,
                child: RetroDesktopWindow(
                  title: Text(w.workspace),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 20,
                      children: [
                        Text(
                          w.signedOut,
                          textAlign: TextAlign.center,
                          style: context.desk.textTheme.head,
                        ),
                        RetroDesktopButton(
                          Text(w.returnToStudio),
                          isDefaultAction: true,
                          onPressed: () => c.signIn(true),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A place in a phone's strip: a key of the machine, held in while its window is
/// open.
class _Destination extends StatelessWidget {
  const _Destination(this.place, {required this.icon, required this.states});

  final Place place;
  final Widget icon;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.desk, c = t.colors, host = context.host;
    final selected = states.contains(WidgetState.selected);
    final ink = selected ? c.onHighlight : c.text;
    final face = Container(
      constraints: const BoxConstraints(minHeight: 50),
      padding: const EdgeInsets.fromLTRB(2, 7, 2, 5),
      decoration: BoxDecoration(
        color: selected ? c.highlight : c.platinumLight,
        border: Border.all(color: selected ? c.highlightDark : c.outline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 2,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconTheme(
                data: IconThemeData(size: 20, color: ink),
                child: icon,
              ),
              // A mark is enough here: the page says what and how many.
              if (host.waitingIn(place) > 0)
                PositionedDirectional(
                  top: -3,
                  end: -9,
                  child: _Lamp(on: selected ? c.onHighlight : c.highlight),
                ),
            ],
          ),
          StintTitle(
            context.words.nameOf(place),
            alignment: Alignment.center,
            // Enlarged, each has room by its length ([_Strip]).
            among: MediaQuery.textScalerOf(context).scale(1) <= 1.4
                ? [for (final place in Place.tabs) context.words.nameOf(place)]
                : const [],
            style: t.textTheme.caption.copyWith(color: ink),
          ),
        ],
      ),
    );
    return RetroDesktopHighlight(
      shape: const RoundedRectangleBorder(),
      focused: states.contains(WidgetState.focused),
      child: face,
    );
  }
}

/// A phone's places in a strip along the foot of the screen.
class _Strip extends StatelessWidget {
  const _Strip(this.places, this.destinations);

  final List<Place> places;
  final List<Widget> destinations;

  @override
  Widget build(BuildContext context) {
    final t = context.desk, scaler = MediaQuery.textScalerOf(context);
    // Enlarged, a longer name takes more of the strip.
    int flexOf(Place place) => scaler.scale(1) <= 1.4
        ? 1
        : (TextPainter.computeWidth(
                    text: TextSpan(
                      text: context.words.nameOf(place),
                      style: t.textTheme.caption,
                    ),
                    textDirection: Directionality.of(context),
                    textScaler: scaler,
                  ) +
                  8)
              .ceil();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.colors.platinum,
        border: Border(top: BorderSide(color: t.colors.outline)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.all(4),
        child: Row(
          spacing: 3,
          children: [
            for (final (i, place) in places.indexed)
              Expanded(flex: flexOf(place), child: destinations[i]),
          ],
        ),
      ),
    );
  }
}

/// The places as icons on the desk itself, beside the one window a middling
/// screen has room for.
class _DeskIcons extends StatelessWidget {
  const _DeskIcons();

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    return RawNavigationSafeArea(
      child: SizedBox(
        width: 104,
        child: SingleChildScrollView(
          primary: false,
          padding: const EdgeInsets.symmetric(vertical: _Desk.edge),
          child: Column(
            spacing: 8,
            children: [
              for (final place in [...Place.tabs, Place.settings])
                RetroDesktopDeskIcon(
                  [
                    w.nameOf(place),
                    if (host.waitingIn(place) case final n when n > 0)
                      w.number(n),
                  ].join('\u{a0}'),
                  art: _Tile(_signs[signOfPlace(place)]!, size: 40),
                  selected: c.place == place,
                  onPressed: () => host.go(place),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
