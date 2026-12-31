part of '../stint_polariscope.dart';

extension _Around on BuildContext {
  /// The app round the page, as Polariscope has it.
  _WorkspaceState get model => host as _WorkspaceState;
}

class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _ModelKit();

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
    showPolariscopeCommandPalette(
      context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          PolariscopeCommand(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            icon: command.leading,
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
          PolariscopeIcons.search,
          label: w.searchOrAsk,
          hint: context.isPhone ? null : stintSearchTip(context, w),
          onPressed: openSearch,
        );

  /// What can be begun.
  Widget get _startNew => Builder(
    builder: (anchor) => _Key(
      PolariscopeIcons.plus,
      label: w.startNew,
      raised: true,
      onPressed: () => startNew(anchor),
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) {
        return SafeArea(
          child: Center(
            child: PolariscopeStatusView(
              icon: const PolariscopeIcon(PolariscopeIcons.user),
              title: Text(w.signedOut),
              actions: [
                PolariscopeButton.primary(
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
      return PolariscopeTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            PolariscopeTourStep(
              target: spot,
              side: side,
              title: Text(w.tourSteps[i].$1),
              body: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        // While a phone's keyboard is up the page ends at its top, and the bar
        // is away.
        child: WithKeyboard(
          builder: (context, keyboard) => Padding(
            padding: EdgeInsets.only(bottom: keyboard),
            child: MediaQuery.removeViewInsets(
              context: context,
              removeBottom: true,
              child: _around(
                places,
                Semantics(container: true, child: body),
                typing: keyboard > 0,
              ),
            ),
          ),
        ),
      );
    },
  );

  /// The [page] with the ways to the other places beside it, or on a phone under
  /// it.
  Widget _around(List<Place> places, Widget page, {required bool typing}) {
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
        PolariscopeDestination(
          label: w.nameOf(place),
          icon: waitingIn(place) > 0
              // As large as the icon it stands beside, whatever the text.
              ? MediaQuery.withNoTextScaling(
                  child: PolariscopeBadge(
                    label: w.number(waitingIn(place)),
                    semanticLabel: '',
                    tone: PolariscopeTone.neutral,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      child: kit.sign(signOfPlace(place)),
                    ),
                  ),
                )
              : kit.sign(signOfPlace(place)),
          semanticLabel: waitingIn(place) > 0
              ? '${w.nameOf(place)}, ${waitingWords(place)}'
              : null,
        ),
    ];
    if (!phone) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StintSide(
            child: SafeArea(
              right: false,
              left: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 16, 12, 16),
                child: PolariscopeNavigationRail(
                  action: Center(child: _startNew),
                  destinations: items,
                  selectedIndex: open,
                  onDestinationSelected: (i) => go(places[i]),
                ),
              ),
            ),
          ),
          Expanded(child: page),
        ],
      );
    }
    final foot = SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 14),
      child: Padding(
        // The bar has a margin of its own.
        padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 20, 0),
        child: Row(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => StintEvenly(
                  names: [for (final item in items) item.label],
                  style: context.polar.textTheme.caption.copyWith(
                    fontVariations: const [FontVariation.weight(620)],
                  ),
                  // Within the bar's margins and its places' own.
                  room: (box.maxWidth - 36) / items.length - 12,
                  child: PolariscopeNavigationBar(
                    destinations: items,
                    selectedIndex: open,
                    onDestinationSelected: (i) => go(places[i]),
                  ),
                ),
              ),
            ),
            _startNew,
          ],
        ),
      ),
    );
    return PageWithBar(
      shown: !opened,
      typing: typing,
      // What is said stands over the bar.
      bar: RawToasterKeepClear(child: foot),
      child: page,
    );
  }
}
