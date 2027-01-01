part of '../stint_minimal.dart';

extension _Look on BuildContext {
  /// The app round the page, as Minimal has it.
  _WorkspaceState get minimal => host as _WorkspaceState;
}

class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _MinimalKit();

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
    MinimalCommand.show(
      context,
      title: w.searchOrAsk,
      hintText: w.searchOrAsk,
      emptyTitle: Text(w.noCommands),
      actions: [
        for (final command in commands)
          MinimalCommandItem(
            command.label,
            group: command.group,
            keywords: command.keywords,
            icon: command.leading,
            onSelected: command.run,
          ),
      ],
    );
  }

  /// The side list with its search stands beside the page.
  @override
  bool get beside => MediaQuery.sizeOf(context).width >= _sideFrom;
  static const _sideFrom = 1024.0;

  /// The theme of the bar across the window, in a style that has one.
  MinimalThemeData? get _barTheme => siteBarTheme(
    context,
    c.settings.preset,
    c.settings.accent,
    context.minimalTheme,
  );

  /// Whether that bar stands over the page, with the search in it; on a phone
  /// the page's own bar is dressed as it.
  bool get _barred => !context.isPhone && _barTheme != null;

  // A phone has no keyboard to press K on.
  @override
  Widget? get searchAct => beside || _barred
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
      final t = context.minimalTheme;
      if (!c.signedIn) {
        return MinimalScaffold(
          body: MinimalEmptyState(
            icon: const Icon(LucideIcons.logOutDir),
            title: Text(w.signedOut),
            actionLabel: Text(w.returnToStudio),
            onAction: () => c.signIn(true),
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
      return MinimalTour(
        steps: [
          for (final (i, (spot, side)) in [
            // Beside it on a wide window, where it is as high as the page.
            (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            MinimalTourStep(
              target: spot,
              side: side,
              title: w.tourSteps[i].$1,
              description: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: _UnderWindowBar(
          theme: _barred ? _barTheme : null,
          color: t.background,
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
            navigationBuilder: (context, navigation) => MinimalTheme(
              data: siteSideTheme(
                context,
                c.settings.preset,
                c.settings.accent,
                t,
              ),
              child: switch (mode) {
                RawNavigationMode.sidebar => _SideList(barred: _barred),
                RawNavigationMode.rail => _Rail(
                  navigation.destinations,
                  barred: _barred,
                ),
                _ => _Bar(places, navigation.destinations),
              },
            ),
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

/// The page with the places beside it, and over both, in a style that has one,
/// the bar across the window in its own [theme].
class _UnderWindowBar extends StatelessWidget {
  const _UnderWindowBar({
    required this.theme,
    required this.color,
    required this.child,
  });

  final MinimalThemeData? theme;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: color,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        switch (theme) {
          final theme? => MinimalTheme(data: theme, child: const _WindowBar()),
          null => const SizedBox.shrink(),
        },
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: theme != null,
            child: child,
          ),
        ),
      ],
    ),
  );
}

/// The app's name, the search, New and the account, across the window.
class _WindowBar extends StatelessWidget {
  const _WindowBar();

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme, host = context.host, w = context.words;
    final app = context.minimal;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.background,
        border: Border(bottom: _edge(t.components.appBar, t)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 8, 6),
          child: Row(
            children: [
              Text('Stint', maxLines: 1, style: t.h2),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: _SearchLine(key: app.commandSpot),
                    ),
                  ),
                ),
              ),
              Builder(
                builder: (anchor) => _IconAct(
                  icon: LucideIcons.plus,
                  label: w.startNew,
                  act: () => host.startNew(anchor),
                ),
              ),
              if (app.beside)
                MinimalPressable(
                  onPressed: () => host.go(Place.settings),
                  selected: host.c.place == Place.settings,
                  radius: t.shapeScheme.corners.small,
                  semanticLabel: '${w.settings}, ${host.c.personName('maya')}',
                  child: ExcludeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: MinimalSpacing.s12,
                        vertical: MinimalSpacing.s8,
                      ),
                      child: Row(
                        spacing: MinimalSpacing.s8,
                        children: [
                          Text(host.c.personName('maya'), style: t.body),
                          const Icon(LucideIcons.settings2, size: 16),
                        ],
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

/// How far a phone's tabs run down into the safe area under them: all the way
/// where the current one stands on a plate, which fills its tab and would end
/// above the window's foot.
double _tabFoot(BuildContext context) {
  final t = context.minimalTheme;
  final plate = t.components.navigationBar?.backgroundColor?.resolve(const {
    WidgetState.selected,
  });
  return (plate?.a ?? 0) > 0 ? MediaQuery.paddingOf(context).bottom : 0;
}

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
    final t = context.minimalTheme, host = context.host;
    final selected = states.contains(WidgetState.selected);
    // The plate of the current place, and what is on it, where a style has its
    // own.
    const here = {WidgetState.selected};
    final own = rail ? t.components.navigationRail : t.components.navigationBar;
    final plate =
        own?.backgroundColor?.resolve(here) ?? (rail ? t.muted : null);
    final plated = own?.backgroundColor != null && (plate?.a ?? 0) > 0;
    final ink = selected
        ? own?.foregroundColor?.resolve(here) ?? t.foreground
        : states.contains(WidgetState.hovered)
        ? t.foreground
        : t.mutedForeground;
    // A dot is enough here: the page says what and how many.
    final glyph = Stack(
      clipBehavior: Clip.none,
      children: [
        IconTheme(
          data: IconThemeData(size: 20, color: ink),
          child: icon,
        ),
        if (host.waitingIn(place) > 0)
          PositionedDirectional(
            top: -2,
            end: -4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected && plated ? ink : t.primary,
                border: Border.all(
                  color: selected && (plate?.a ?? 0) > 0
                      ? plate!
                      : t.background,
                  width: 1.5,
                ),
              ),
              child: const SizedBox.square(dimension: 9),
            ),
          ),
      ],
    );
    final foot = rail ? 0.0 : _tabFoot(context);
    final face = Container(
      constraints: BoxConstraints(minHeight: rail ? 44 : 54 + foot),
      padding: EdgeInsets.fromLTRB(2, 5, 2, 5 + foot),
      decoration: BoxDecoration(
        color: selected ? plate : null,
        border: Border.all(
          color: states.contains(WidgetState.focused)
              ? t.ring
              : t.background.withValues(alpha: 0),
        ),
        // A plate in the bar fills its tab, from edge to edge.
        borderRadius: !rail && plated
            ? null
            : BorderRadius.circular(t.shapeScheme.corners.small),
      ),
      child: rail
          ? Center(child: glyph)
          : Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 3,
              children: [
                glyph,
                StintTitle(
                  context.words.nameOf(place),
                  alignment: Alignment.center,
                  style: t.caption.copyWith(
                    color: ink,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
    );
    return rail
        ? MinimalTooltip(message: context.words.nameOf(place), child: face)
        : face;
  }
}

/// A phone's places along the foot of the window.
class _Bar extends StatelessWidget {
  const _Bar(this.places, this.destinations);

  final List<Place> places;
  final List<Widget> destinations;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme, scaler = MediaQuery.textScalerOf(context);
    // Enlarged, a longer name takes more of the bar.
    int flexOf(Place place) => scaler.scale(1) <= 1.4
        ? 1
        : (TextPainter.computeWidth(
                    text: TextSpan(
                      text: context.words.nameOf(place),
                      style: t.caption.copyWith(fontWeight: FontWeight.w600),
                    ),
                    textDirection: Directionality.of(context),
                    textScaler: scaler,
                  ) +
                  8)
              .ceil();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.background,
        border: Border(top: _edge(t.components.navigationBar, t)),
      ),
      child: SafeArea(
        top: false,
        bottom: _tabFoot(context) == 0,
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
  const _Rail(this.destinations, {this.barred = false});

  final List<Widget> destinations;

  /// Under a bar across the window, which has New.
  final bool barred;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme, host = context.host;
    return Container(
      width: 64 + RawNavigationSafeArea.widthOf(context),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: t.background,
        border: BorderDirectional(end: _edge(t.components.navigationRail, t)),
      ),
      child: RawNavigationSafeArea(
        child: SafeArea(
          child: SingleChildScrollView(
            primary: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: MinimalSpacing.s4,
              children: [
                if (barred)
                  const SizedBox(height: MinimalSpacing.s4)
                else
                  Padding(
                    padding: const EdgeInsets.only(bottom: MinimalSpacing.s8),
                    child: StintSideName(
                      middle: MinimalChromeMetrics.barHeight / 2,
                      child: Builder(
                        builder: (anchor) => Center(
                          child: _IconAct(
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
