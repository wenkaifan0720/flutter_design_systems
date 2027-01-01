part of '../stint_sketch.dart';

class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _SketchKit();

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
    showSketchCommandPalette(
      context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          SketchCommand(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            // Signs and faces on one line; the words say them.
            icon: ExcludeSemantics(
              child: SizedBox(
                width: 28,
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

  // Beside the contents of a wide window Search stands in them.
  @override
  Widget? get searchAct => beside
      ? null
      : _IconAct(
          icon: LucideIcons.search,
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
      final Widget book = phone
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
          : Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Notices stand in the middle of the page beside it.
                StintSide(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      beside ? const _Contents() : const _Rail(),
                      const _Binding(),
                    ],
                  ),
                ),
                Expanded(child: page),
              ],
            );
      return SketchTour(
        steps: [
          for (final (i, (spot, side)) in [
            // Beside it on a wide window, where it is as high as the page.
            (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, beside ? RawPopoverSide.start : RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            SketchTourStep(
              target: spot,
              side: side,
              title: w.tourSteps[i].$1,
              description: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: _Paper(child: book),
      );
    },
  );
}

/// The notebook, shut.
class _SignedOut extends StatelessWidget {
  const _SignedOut();

  @override
  Widget build(BuildContext context) {
    final w = context.words, c = context.crew.c;
    return _Paper(
      child: SafeArea(
        child: Center(
          child: SketchStatusView(
            status: SketchStatus.success,
            title: Text(w.signedOut),
            actions: [
              SketchButton.primary(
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

/// A place in a phone's bar: its sign and its name, gone over with a marker while
/// it is open.
class _Destination extends StatelessWidget {
  const _Destination(this.place, {required this.icon, required this.states});

  final Place place;
  final Widget icon;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme, c = t.colors, host = context.host;
    final selected = states.contains(WidgetState.selected);
    return _Marked(
      color: selected
          ? _markerOf(context)
          : states.contains(WidgetState.pressed)
          ? c.pressOverlay
          : null,
      focused: states.contains(WidgetState.focused),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(2, 6, 2, 3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconTheme.merge(
                  data: IconThemeData(
                    size: 22,
                    color: selected ? c.text : c.textMuted,
                  ),
                  child: icon,
                ),
                // A mark is enough here: the page says what and how many.
                if (host.waitingIn(place) > 0)
                  const PositionedDirectional(top: -3, end: -8, child: _Spot()),
              ],
            ),
            StintTitle(
              context.words.nameOf(place),
              alignment: Alignment.center,
              // Enlarged, each has room by its length ([_Bar]).
              among: largeText(context)
                  ? const []
                  : [
                      for (final place in Place.tabs)
                        context.words.nameOf(place),
                    ],
              style: t.textTheme.label.copyWith(
                color: selected ? c.text : c.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A phone's places along the foot of the pad.
class _Bar extends StatelessWidget {
  const _Bar(this.places, this.destinations);

  final List<Place> places;
  final List<Widget> destinations;

  @override
  Widget build(BuildContext context) {
    final style = context.sketchTheme.textTheme.label;
    final large = largeText(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: context.sketchTheme.colors.paper),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SketchDivider(),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 4, 6, 4),
              child: Row(
                spacing: 2,
                children: [
                  for (final (i, place) in places.indexed)
                    Expanded(
                      // Enlarged, a longer name takes more of the bar.
                      flex: large
                          ? widthOfAll(context, [
                              TextSpan(text: context.words.nameOf(place)),
                            ], style).ceil()
                          : 1,
                      child: destinations[i],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The places as signs beside the page of a middling window, New over them.
class _Rail extends StatelessWidget {
  const _Rail();

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final colors = context.sketchTheme.colors;
    return SafeArea(
      right: false,
      child: SizedBox(
        width: 64,
        height: double.infinity,
        // On a phone held sideways the places scroll.
        child: SingleChildScrollView(
          primary: false,
          child: Column(
            children: [
              const SizedBox(height: 16),
              Builder(
                builder: (anchor) => _IconAct(
                  icon: LucideIcons.plus,
                  label: w.startNew,
                  act: () => host.startNew(anchor),
                ),
              ),
              const SizedBox(height: 12),
              for (final place in [...Place.tabs, Place.settings])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: SketchTooltip(
                    message: w.nameOf(place),
                    child: _Press(
                      selected: c.place == place,
                      label: [
                        w.nameOf(place),
                        if (host.waitingIn(place) > 0) host.waitingWords(place),
                      ].join(w.listSeparator),
                      onPressed: () => host.go(place),
                      child: SizedBox.square(
                        dimension: 44,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            host.kit.sign(
                              signOfPlace(place),
                              size: 22,
                              color: c.place == place
                                  ? colors.text
                                  : colors.textMuted,
                            ),
                            if (host.waitingIn(place) > 0)
                              const PositionedDirectional(
                                top: 8,
                                end: 6,
                                child: _Spot(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
