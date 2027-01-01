part of '../stint_comic.dart';

extension _Look on BuildContext {
  /// The app round the page, as Comic has it.
  _WorkspaceState get comic => host as _WorkspaceState;
}

class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _ComicKit();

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
    showComicCommand(
      context,
      label: w.searchOrAsk,
      hintText: w.searchOrAsk,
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

  /// The side list with its search stands beside the page.
  @override
  bool get beside => MediaQuery.sizeOf(context).width >= _sideFrom;
  static const _sideFrom = 1024.0;

  // A phone has no keyboard to press K on.
  @override
  Widget? get searchAct => beside
      ? null
      : _IconAct(
          icon: LucideIcons.search,
          label: context.isPhone ? w.searchOrAsk : stintSearchTip(context, w),
          act: openSearch,
        );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      final t = context.comicTheme;
      if (!c.signedIn) {
        return ComicScaffold(
          body: ComicEmptyState(
            title: Text(w.signedOut),
            action: ComicButton.filled(
              onPressed: () => c.signIn(true),
              child: Text(w.returnToStudio),
            ),
          ),
        );
      }
      final mode = context.isPhone
          ? RawNavigationMode.bar
          : beside
          ? RawNavigationMode.sidebar
          : RawNavigationMode.rail;
      final bar = mode == RawNavigationMode.bar;
      final places = [...Place.tabs, if (!bar) Place.settings];
      return ComicTour(
        steps: [
          for (final (i, (spot, side)) in [
            // Beside it on a wide window, where it is as high as the page.
            (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            ComicTourStep(
              target: spot,
              side: side,
              title: w.tourSteps[i].$1,
              body: w.tourSteps[i].$2,
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: ColoredBox(
          color: t.colors.background,
          child: RawAdaptiveShell(
            mode: mode,
            showNavigation: !bar || !opened,
            selectedIndex: places.indexOf(bar ? c.place.inBar : c.place),
            onDestinationSelected: (i) => go(places[i]),
            destinations: [
              for (final place in places)
                RawNavigationDestination(
                  // What the dot stands for is said.
                  label: [
                    w.nameOf(place),
                    if (bar && waitingIn(place) > 0) waitingWords(place),
                  ].join(w.listSeparator),
                  icon: kit.sign(signOfPlace(place)),
                ),
            ],
            destinationBuilder: (context, destination, details) => _Destination(
              places[details.index],
              icon: destination.icon,
              states: details.states,
              rail: !bar,
            ),
            navigationBuilder: (context, navigation) => switch (mode) {
              // A notice stands in the middle of the page beside them.
              RawNavigationMode.sidebar => const StintSide(child: _SideList()),
              RawNavigationMode.rail => StintSide(
                child: _Rail(navigation.destinations),
              ),
              _ => _Bar(places, navigation.destinations),
            },
            body: Semantics(
              container: true,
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
            ),
          ),
        ),
      );
    },
  );
}

/// The face of a place that is open: the narrator's box, inked round.
BoxDecoration _openFace(BuildContext context) {
  final t = context.comicTheme;
  return BoxDecoration(
    color: t.colors.caption,
    border: Border.all(color: t.colors.outline, width: t.rule()),
    borderRadius: _cornersOf(context),
  );
}

/// The corners of what Stint draws itself: as a button's, and no rounder than a
/// piece of [size] bears.
BorderRadius _cornersOf(BuildContext context, [double size = 40]) =>
    BorderRadius.circular(
      math.min(context.comicTheme.shapeScheme.corners.small, size / 4),
    );

/// A place in a phone's bar or in the rail: its sign, and in the bar its name.
class _Destination extends StatelessWidget {
  const _Destination(
    this.place, {
    required this.icon,
    required this.states,
    required this.rail,
  });

  final Place place;
  final Widget icon;
  final Set<WidgetState> states;
  final bool rail;

  @override
  Widget build(BuildContext context) {
    final t = context.comicTheme, c = t.colors, host = context.host;
    final selected = states.contains(WidgetState.selected);
    final name = context.words.nameOf(place);
    // A mark is enough here: the page says what and how many.
    final glyph = Stack(
      clipBehavior: Clip.none,
      children: [
        IconTheme(
          data: IconThemeData(size: 22, color: selected ? c.onCaption : c.text),
          child: icon,
        ),
        if (host.waitingIn(place) > 0)
          const PositionedDirectional(top: -5, end: -8, child: _Star(size: 14)),
      ],
    );
    final box = Container(
      width: 46,
      height: rail ? 42 : 32,
      alignment: Alignment.center,
      decoration: selected
          ? _openFace(context)
          : rail && states.contains(WidgetState.hovered)
          ? BoxDecoration(color: c.inset)
          : null,
      foregroundDecoration: states.contains(WidgetState.focused)
          ? BoxDecoration(
              border: Border.all(color: c.primaryText, width: t.borderWidth(3)),
            )
          : null,
      child: glyph,
    );
    return rail
        ? ComicTooltip(
            message: name,
            child: Center(child: box),
          )
        : Padding(
            padding: const EdgeInsets.fromLTRB(2, 7, 2, 5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 3,
              children: [
                box,
                StintTitle(
                  name,
                  alignment: Alignment.center,
                  // Enlarged, each has room by its length ([_Bar]).
                  among: MediaQuery.textScalerOf(context).scale(1) <= 1.4
                      ? [
                          for (final place in Place.tabs)
                            context.words.nameOf(place),
                        ]
                      : const [],
                  style: _lettered(
                    context,
                    name,
                    16,
                  ).copyWith(color: selected ? c.text : c.textSecondary),
                ),
              ],
            ),
          );
  }
}

/// A phone's places along the foot of the window.
class _Bar extends StatelessWidget {
  const _Bar(this.places, this.destinations);

  final List<Place> places;
  final List<Widget> destinations;

  @override
  Widget build(BuildContext context) {
    final t = context.comicTheme, scaler = MediaQuery.textScalerOf(context);
    // Enlarged, a longer name takes more of the bar.
    int flexOf(Place place) => scaler.scale(1) <= 1.4
        ? 1
        : (TextPainter.computeWidth(
                    text: TextSpan(
                      text: context.words.nameOf(place),
                      style: _lettered(
                        context,
                        context.words.nameOf(place),
                        16,
                      ),
                    ),
                    textDirection: Directionality.of(context),
                    textScaler: scaler,
                  ) +
                  8)
              .ceil();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.colors.card,
        border: Border(top: _ink(context)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final (i, place) in places.indexed)
              Expanded(flex: flexOf(place), child: destinations[i]),
          ],
        ),
      ),
    );
  }
}

/// The places as signs beside the page of a middling window, New over them.
class _Rail extends StatelessWidget {
  const _Rail(this.destinations);

  final List<Widget> destinations;

  @override
  Widget build(BuildContext context) {
    final t = context.comicTheme, host = context.host;
    return Container(
      width: 74 + RawNavigationSafeArea.widthOf(context),
      decoration: BoxDecoration(
        color: t.colors.card,
        border: BorderDirectional(end: _ink(context)),
      ),
      child: RawNavigationSafeArea(
        child: SafeArea(
          child: SingleChildScrollView(
            primary: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ComicSpace.tight,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: ComicSpace.near),
                  child: StintSideName(
                    middle: _barMiddle,
                    child: Center(
                      child: Builder(
                        builder: (anchor) => _IconAct(
                          icon: LucideIcons.plus,
                          label: host.w.startNew,
                          act: () => host.startNew(anchor),
                        ),
                      ),
                    ),
                  ),
                ),
                ...destinations,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The middle of the bar over a page.
const _barMiddle = 57 / 2;
