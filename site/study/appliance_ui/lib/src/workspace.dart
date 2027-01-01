part of '../stint_appliance.dart';

extension _Look on BuildContext {
  /// The app round the page, as Appliance has it.
  _WorkspaceState get device => host as _WorkspaceState;
}

/// The device: the side with its keys, and the page beside it.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _DeviceKit();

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
    showApplianceCommandPalette(
      context: context,
      hint: w.searchOrAsk,
      commands: [
        for (final command in commands)
          RawCommand(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            leading: command.leading,
            onPressed: command.run,
          ),
      ],
    );
  }

  /// The side with its keys stands beside the page.
  @override
  bool get beside => MediaQuery.sizeOf(context).width >= _sideFrom;
  static const _sideFrom = 1024.0;

  /// The side has the way to Search; without it, a page has it in its bar.
  @override
  Widget? get searchAct => beside
      ? null
      : ApplianceTooltip(
          message: w.searchOrAsk,
          child: ApplianceIconButton(
            icon: const Icon(LucideIcons.search),
            semanticLabel: w.searchOrAsk,
            onPressed: openSearch,
          ),
        );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) {
        return ApplianceHousing(
          child: SafeArea(
            child: Center(
              child: ApplianceStatusView(
                status: ApplianceStatus.info,
                title: Text(w.signedOut),
                actions: [
                  ApplianceButton.filled(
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
          : RawNavigationMode.rail;
      final places = [...Place.tabs, if (!bar) Place.settings];
      final page = Semantics(
        container: true,
        explicitChildNodes: true,
        // The housing goes on beside the page, under the notch of a phone held
        // sideways.
        child: ApplianceHousing(
          child: StintPane.body(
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
      final device = RawAdaptiveShell(
        mode: mode,
        showNavigation: !bar || !opened,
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
        destinationBuilder: (context, destination, details) => _PlaceKey(
          destination.data! as Place,
          states: details.states,
          named: bar,
        ),
        navigationBuilder: (context, navigation) => switch (mode) {
          RawNavigationMode.sidebar => const _KeyPanel(),
          _ => _PlaceKeys(keys: navigation.destinations, rail: !bar),
        },
        body: page,
      );
      return ApplianceTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            ApplianceTourStep(
              target: spot,
              side: side,
              title: w.tourSteps[i].$1,
              body: w.tourSteps[i].$2,
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: device,
      );
    },
  );
}
