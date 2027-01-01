part of '../stint_civic.dart';

extension _Look on BuildContext {
  /// The app round the page, as Civic has it.
  _WorkspaceState get desk => host as _WorkspaceState;
}

class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _CivicKit();

  /// The questions that were asked while the app is open, by ID: those that
  /// are answered stay on Today with what became of them.
  final asked = <String, Need>{};

  final _page = GlobalKey();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      commandSpot = GlobalKey();

  /// Search, over any page.
  void openSearch() {
    if (!maySearch) return;
    showCivicCommandPalette(
      context: context,
      hintText: w.searchOrAsk,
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
      : _Sign(
          LucideIcons.search,
          label: w.searchOrAsk,
          hint: context.isPhone ? null : stintSearchTip(context, w),
          onPressed: openSearch,
        );

  /// What can be begun.
  Widget get _startNew => Builder(
    builder: (anchor) => _Sign(
      LucideIcons.plus,
      label: w.startNew,
      onPressed: () => startNew(anchor),
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) {
        return CivicScreen(
          body: CivicEmptyState(
            isPageHeading: true,
            title: Text(w.signedOut),
            actions: [
              CivicButton(
                expand: false,
                onPressed: () => c.signIn(true),
                child: Text(w.returnToStudio),
              ),
            ],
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
      final list = MediaQuery.sizeOf(context).width >= CivicLayout.expanded;
      final places = [...Place.tabs, if (!phone) Place.settings];
      return CivicTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            CivicTourStep(
              target: spot,
              side: side,
              title: w.tourSteps[i].$1,
              body: w.tourSteps[i].$2,
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: beside
            ? ColoredBox(
                color: context.civicTheme.scaffoldBackground,
                child: Column(
                  children: [
                    const _Masthead(),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // What is said at the foot stands in the middle of
                          // the page.
                          const StintSide(child: _SideList()),
                          Expanded(
                            child: Semantics(container: true, child: body),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            : CivicAppShell(
                destinations: [
                  for (final place in places)
                    CivicNavigationDestination(
                      icon: _Waits(
                        waitingIn(place) > 0,
                        child: kit.sign(signOfPlace(place)),
                      ),
                      // What the mark stands for is said.
                      label: [
                        w.nameOf(place),
                        if (waitingIn(place) > 0) waitingWords(place),
                      ].join(', '),
                      // The list at the side has no signs: the number stands
                      // there, as it does in a wider window.
                      labelWidget: list && waitingIn(place) > 0
                          ? Row(
                              children: [
                                Expanded(child: Text(w.nameOf(place))),
                                _Count(
                                  waitingIn(place),
                                  waits: true,
                                  label: '',
                                ),
                              ],
                            )
                          : Text(w.nameOf(place)),
                    ),
                ],
                selectedIndex: places.indexOf(phone ? c.place.inBar : c.place),
                onDestinationSelected: (i) => go(places[i]),
                showPlaces: !opened,
                child: body,
              ),
      );
    },
  );
}

/// A place's sign, with a dot at it while something [waits] there.
class _Waits extends StatelessWidget {
  const _Waits(this.waits, {required this.child});

  final bool waits;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (waits)
          PositionedDirectional(
            top: -3,
            end: -6,
            child: SizedBox.square(
              dimension: 12,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: t.danger,
                  shape: CircleBorder(
                    side: BorderSide(color: t.background, width: 2),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
