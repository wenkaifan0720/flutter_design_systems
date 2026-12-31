part of '../stint_neumorphism.dart';

extension _Look on BuildContext {
  NeumorphicThemeData get plaster => NeumorphicTheme.of(this);

  /// The app round the page, as Neumorphism has it.
  _WorkspaceState get sheet => host as _WorkspaceState;
}

class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _SheetKit();

  final _page = GlobalKey();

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
    showNeumorphicCommand(
      context,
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

  /// The side list with its search stands beside the page.
  @override
  bool get beside => MediaQuery.sizeOf(context).width >= 1040;

  // A phone has no keyboard to press K on.
  @override
  Widget? get searchAct => beside
      ? null
      : _Key(
          LucideIcons.search,
          label: w.searchOrAsk,
          hint: context.isPhone ? null : stintSearchTip(context, w),
          onPressed: openSearch,
        );

  /// The one button in the pigment: what can be begun.
  Widget get _startNew => Builder(
    builder: (anchor) => _Key(
      LucideIcons.plus,
      label: w.startNew,
      live: true,
      onPressed: () => startNew(anchor),
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) {
        return NeumorphicScaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 20,
              children: [
                NeumorphicEmptyState(
                  icon: const Icon(LucideIcons.doorOpen),
                  title: Text(w.signedOut),
                ),
                NeumorphicButton.filled(
                  onPressed: () => c.signIn(true),
                  child: Text(w.returnToStudio),
                ),
              ],
            ),
          ),
        );
      }
      // Under one key, it keeps what is open as the window changes.
      final body = KeyedSubtree(
        key: _page,
        child: StintPane.body(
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
      final phone = context.isPhone;
      final places = [...Place.tabs, if (!phone) Place.settings];
      return NeumorphicTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            NeumorphicTourStep(
              target: spot,
              side: side,
              title: w.tourSteps[i].$1,
              description: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: ColoredBox(
          color: context.plaster.colors.background,
          child: _around(places, Semantics(container: true, child: body)),
        ),
      );
    },
  );

  /// The [page] with the ways to the other places beside it, or on a phone under
  /// it.
  Widget _around(List<Place> places, Widget page) {
    if (beside) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // What is said at the foot stands in the middle of the page.
          const StintSide(child: _SideList()),
          Expanded(child: page),
        ],
      );
    }
    final phone = context.isPhone;
    final open = places.indexOf(phone ? c.place.inBar : c.place);
    final items = [
      for (final place in places)
        NeumorphicNavItem(
          // What the badge stands for is said with the name.
          label: Text(
            [
              w.nameOf(place),
              if (waitingIn(place) > 0) waitingWords(place),
            ].join(', '),
          ),
          short: Text(w.nameOf(place)),
          icon: kit.sign(signOfPlace(place)),
          badge: waitingIn(place) > 0 ? Text(w.number(waitingIn(place))) : null,
          badgeLabel: '',
        ),
    ];
    if (!phone) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StintSide(
            child: NeumorphicNavigationRail(
              leading: _startNew,
              items: items,
              selectedIndex: open,
              onDestinationSelected: (i) => go(places[i]),
            ),
          ),
          Expanded(child: page),
        ],
      );
    }
    return PageWithBar(
      shown: !opened,
      bar: NeumorphicNavigationBar(
        items: items,
        selectedIndex: open,
        onDestinationSelected: (i) => go(places[i]),
        action: NeumorphicShellAction(
          icon: LucideIcons.plus,
          label: w.startNew,
          onPressed: startNew,
        ),
      ),
      child: page,
    );
  }
}
