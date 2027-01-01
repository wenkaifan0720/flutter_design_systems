part of '../stint_gloss.dart';

extension _Look on BuildContext {
  /// The app round the page, as Gloss has it.
  _WorkspaceState get device => host as _WorkspaceState;
}

/// The window: the toolbar over it, the source list, and the page beside that.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _GlossKit();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey(), timeTabs = GlobalKey();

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
    showGlossCommandPalette(
      context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          GlossCommand(
            label: Text(command.label),
            group: command.group,
            keywords: command.keywords,
            icon: command.leading,
            onPressed: command.run,
          ),
      ],
    );
  }

  /// The source list stands beside the page.
  @override
  bool get beside => MediaQuery.sizeOf(context).width >= _sideFrom;
  static const _sideFrom = 1024.0;

  /// How wide a page is that has all the room beside the source list.
  double get pageRoom =>
      MediaQuery.sizeOf(context).width -
      (beside ? _SourceList.widthIn(context) : 0);

  /// The toolbar has the way to Search; a phone's page has it in its bar.
  @override
  Widget? get searchAct => !context.isPhone
      ? null
      : GlossIconButton(
          icon: const Icon(LucideIcons.search),
          tooltip: w.searchOrAsk,
          onPressed: openSearch,
        );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) {
        return ColoredBox(
          color: context.glossTheme.colors.page,
          child: SafeArea(
            child: Center(
              child: GlossStateView(
                state: GlossState.empty,
                title: Text(w.signedOut),
                actions: [
                  GlossButton.filled(
                    onPressed: () => c.signIn(true),
                    child: Text(w.returnToStudio),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      final bar = context.isPhone;
      final mode = bar
          ? RawNavigationMode.bar
          : beside
          ? RawNavigationMode.sidebar
          // The places are in the toolbar: nothing stands beside the page.
          : RawNavigationMode.top;
      final places = [...Place.tabs, if (!bar) Place.settings];
      final page = Semantics(
        container: true,
        explicitChildNodes: true,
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
      );
      final shell = RawAdaptiveShell(
        mode: mode,
        // Without the source list, the toolbar has every place.
        showNavigation: bar ? !opened : beside,
        selectedIndex: places.indexOf(bar ? c.place.inBar : c.place),
        onDestinationSelected: (i) => go(places[i]),
        destinations: [
          for (final place in places)
            RawNavigationDestination(
              // What the count stands for is said.
              label: [
                w.nameOf(place),
                if (waitingIn(place) > 0) waitingWords(place),
              ].join(w.listSeparator),
              icon: kit.sign(signOfPlace(place)),
              data: place,
            ),
        ],
        destinationBuilder: (context, destination, details) {
          final place = destination.data! as Place;
          return _PlaceKey(
            signOfPlace(place),
            w.nameOf(place),
            states: details.states,
            waits: waitingIn(place),
            phone: true,
          );
        },
        navigationBuilder: (context, navigation) => switch (mode) {
          RawNavigationMode.sidebar => const _Barred(child: _SourceList()),
          RawNavigationMode.top => const SizedBox.shrink(),
          _ => _Barred(child: _PhoneBar(keys: navigation.destinations)),
        },
        body: page,
      );
      return GlossTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            GlossTourStep(
              target: spot,
              side: side,
              title: w.tourSteps[i].$1,
              body: w.tourSteps[i].$2,
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: ColoredBox(
          color: context.glossTheme.colors.page,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!bar) _Barred(child: _Toolbar(beside: beside)),
              // The page keeps its state when the toolbar comes and goes.
              Expanded(key: const ValueKey('page'), child: shell),
            ],
          ),
        ),
      );
    },
  );
}
