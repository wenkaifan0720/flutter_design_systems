part of '../stint_pixel_art.dart';

class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => _PixelKit(PixelGrid.of(context));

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
      hint: w.searchOrAsk,
      commands: [
        for (final command in commands)
          PixelCommand(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            icon: ExcludeSemantics(
              // Signs and faces on one line.
              child: SizedBox(
                width: PixelGrid.of(context).art(16),
                child: Center(widthFactor: 1, child: command.leading),
              ),
            ),
            onPressed: command.run,
          ),
      ],
    );
  }

  @override
  bool get beside => MediaQuery.sizeOf(context).width >= 1024;

  // Beside the menu of a wide window Search stands in it.
  @override
  Widget? get searchAct => beside
      ? null
      : _IconAct(
          icon: PixelIcons.search,
          label: w.searchOrAsk,
          act: openSearch,
        );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) return const _SignedOut();
      final phone = context.isPhone, places = [...Place.tabs];
      final page = Semantics(
        container: true,
        child: StintPane.body(
          child: switch (c.place) {
            Place.today => today(),
            Place.tasks => TasksPlace(host: this),
            Place.projects => roomsPlace(this, overview: overview),
            Place.chats => chatsPlace(this),
            // It is built like Today, and a page of its own.
            Place.time => KeyedSubtree(
              key: const ValueKey(Place.time),
              child: time(),
            ),
            _ => SettingsPage(told: told),
          },
        ),
      );
      final Widget screen = phone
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
                  _Bar(places, navigation.destinations),
              body: page,
            )
          : Column(
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Notices stand in the middle of the page beside it.
                      StintSide(child: beside ? const _Menu() : const _Rail()),
                      Expanded(child: page),
                    ],
                  ),
                ),
                // A low window has its height for the page.
                if (!context.isLow) const _Status(),
              ],
            );
      return PixelTour(
        steps: [
          for (final (i, (spot, side)) in [
            // Beside it on a wide window, where it is as high as the page.
            (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
            (timerSpot, RawPopoverSide.above),
            (planSpot, beside ? RawPopoverSide.start : RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            PixelTourStep(
              target: spot,
              side: side,
              title: Text(w.tourSteps[i].$1),
              body: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: screen,
      );
    },
  );
}

/// The game with nobody at it: its companions, and the way back in.
class _SignedOut extends StatelessWidget {
  const _SignedOut();

  @override
  Widget build(BuildContext context) {
    final w = context.words, c = context.crew.c, t = context.px;
    final grid = context.grid;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(grid.art(12)),
          child: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: grid.art(8),
                children: [
                  for (final agent in agents)
                    ExcludeSemantics(child: _Companion(agent.id, art: 24)),
                ],
              ),
              const PixelGapY(10),
              PixelText(
                w.signedOut,
                textAlign: TextAlign.center,
                style: t.textTheme.title,
              ),
              const PixelGapY(10),
              PixelButton.primary(
                onPressed: () => c.signIn(true),
                child: Text(w.returnToStudio),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A place in a phone's bar: its glyph, in a sunk plate while it is open.
class _Destination extends StatelessWidget {
  const _Destination(this.place, {required this.icon, required this.states});

  final Place place;
  final Widget icon;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.px, c = t.colors, host = context.host;
    final selected = states.contains(WidgetState.selected);
    return PixelFocusMark(
      shown: states.contains(WidgetState.focused),
      gap: -1,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              PixelPaint(
                size: (26, 18),
                painter: (canvas) {
                  if (selected) {
                    canvas.key(
                      c.fill,
                      colors: c,
                      effects: t.relief,
                      state: PixelKeyState.latched,
                      front: 0,
                    );
                  } else if (states.contains(WidgetState.pressed)) {
                    canvas.ditherShape(
                      PixelShape.box(26, 18, PixelCorners.medium),
                      c.key.shade,
                      8,
                    );
                  }
                },
                child: Center(
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: selected ? c.fill.onFace : c.text,
                    ),
                    child: icon,
                  ),
                ),
              ),
              // A mark is enough here: the page says what and how many.
              if (host.waitingIn(place) > 0)
                PositionedDirectional(
                  top: 0,
                  end: 0,
                  child: PixelPaint(
                    size: (6, 6),
                    painter: (canvas) => canvas
                      ..rect(0, 0, 6, 6, c.edge)
                      ..rect(1, 1, 4, 4, c.danger.face),
                  ),
                ),
            ],
          ),
          if (selected || !_Bar.isTight(context)) ...[
            const PixelGapY(2),
            PixelText(
              _barName(context.words, place),
              fit: true,
              textAlign: TextAlign.center,
              style: t.textTheme.caption.copyWith(
                color: selected ? c.text : c.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A place where five share a phone's width: Arabic, wide in these letters, drops
/// the article, all but today's, which needs it.
String _barName(StintWords w, Place place) {
  final name = w.nameOf(place);
  return w.arabic && place != Place.today && name.startsWith('ال')
      ? name.substring(2)
      : name;
}

/// A phone's places in a bar along the foot of the screen.
class _Bar extends StatelessWidget {
  const _Bar(this.places, this.destinations);

  final List<Place> places;
  final List<Widget> destinations;

  /// The pixels each name needs, at the smallest its letters go.
  static List<int> _needs(BuildContext context) {
    final style = context.px.textTheme.caption, grid = context.grid;
    return [
      for (final place in Place.tabs)
        grid.ceil(
          widthOfAll(context, [
            TextSpan(text: _barName(context.words, place)),
          ], _small(context, style)),
        ),
    ];
  }

  /// Whether the names are wider than a phone together: then only the open place
  /// shows its own.
  static bool isTight(BuildContext context) =>
      _needs(context).fold(0, (sum, need) => sum + need + 5) >
      context.grid.floor(MediaQuery.sizeOf(context).width);

  @override
  Widget build(BuildContext context) {
    final t = context.px, c = t.colors, grid = context.grid;
    final needs = _needs(context);
    final open = context.crew.c.place.inBar, tight = isTight(context);
    // Each name the pixels it needs, and an even part of what is left.
    final room = grid.floor(MediaQuery.sizeOf(context).width) - 4;
    // The others leave the open place's name its room.
    final least = math.min(
      18,
      (room - needs[places.indexOf(open)]) ~/ (places.length - 1),
    );
    final shares = [
      for (final (i, place) in places.indexed)
        tight && place != open ? least : needs[i],
    ];
    final spare =
        (room - shares.fold(0, (sum, share) => sum + share)) ~/ places.length;
    return PixelPaint(
      painter: (canvas) => canvas
        ..rect(0, 0, canvas.width, canvas.height, c.surface.face)
        ..dots(0, 0, canvas.width, c.textFaint),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            grid.art(2),
            grid.art(4),
            grid.art(2),
            grid.art(3),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final i in Iterable<int>.generate(places.length))
                Expanded(
                  flex: shares[i] + math.max(0, spare),
                  child: destinations[i],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The places in a rail, beside the page of a middling window.
class _Rail extends StatelessWidget {
  const _Rail();

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final places = [...Place.tabs, Place.settings];
    return PixelNavigationRail(
      selectedIndex: places.indexOf(c.place),
      onDestinationSelected: (i) => host.go(places[i]),
      action: Builder(
        builder: (anchor) => _IconAct(
          icon: PixelIcons.add,
          label: w.startNew,
          act: () => host.startNew(anchor),
        ),
      ),
      destinations: [
        for (final place in places)
          PixelDestination(
            label: w.nameOf(place),
            icon: switch (host.waitingIn(place)) {
              final count when count > 0 => PixelBadge(
                label: w.number(count),
                semanticLabel: host.waitingWords(place),
                child: host.kit.sign(signOfPlace(place)),
              ),
              _ => host.kit.sign(signOfPlace(place)),
            },
          ),
      ],
    );
  }
}
