part of '../stint_spectrum.dart';

extension _Look on BuildContext {
  /// The app round the page, as Spectrum has it.
  _WorkspaceState get workspace => host as _WorkspaceState;
  SpectrumThemeData get look => SpectrumTheme.of(this);
  SpectrumColors get colors => look.colors;
  SpectrumTextTheme get type => look.textTheme;
}

/// Spectrum's workspace: a grey frame that keeps quiet, and on it white sheets
/// with the work. Over them the search and Maya, beside them everything there
/// is to open.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _SpectrumKit();

  final _page = GlobalKey();

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      commandSpot = GlobalKey();

  /// Search, over any page.
  void openSearch() {
    if (!maySearch) return;
    showSpectrumCommandPalette(
      context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          SpectrumCommand(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            icon: command.leading,
            onPressed: command.run,
          ),
      ],
    );
  }

  /// The list of rooms and chats stands beside the page.
  @override
  bool get beside => MediaQuery.sizeOf(context).width >= 1024;

  // A wider window has the search over every page.
  @override
  Widget? get searchAct => context.isPhone
      ? _Tool(SpectrumIcons.search, label: w.searchOrAsk, onPressed: openSearch)
      : null;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) return _signedOut();
      const places = Place.tabs;
      final destinations = [
        for (final place in places)
          SpectrumDestination(
            icon: kit.sign(signOfPlace(place)),
            label: w.nameOf(place),
            badge: waitingIn(place) > 0 ? waitingWords(place) : null,
          ),
      ];
      // Under one key, it keeps what is open as the window changes.
      final body = KeyedSubtree(
        key: _page,
        child: Semantics(
          container: true,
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
      final Widget app;
      if (context.isPhone) {
        app = SpectrumScaffold(
          modeForWidth: (_) => RawNavigationMode.bar,
          showNavigation: !opened,
          destinations: destinations,
          selectedIndex: math.max(0, places.indexOf(c.place.inBar)),
          onDestinationSelected: (i) => go(places[i]),
          body: body,
        );
      } else {
        app = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Toolbar(),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // A toast stands in the middle of the page beside it.
                      StintSide(
                        child: beside
                            ? const _SideList()
                            : _Rail(
                                destinations,
                                open: places.indexOf(c.place),
                              ),
                      ),
                      Expanded(child: body),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      }
      return SpectrumTour(
        steps: [
          for (final (i, (spot, placement)) in [
            (needsSpot, SpectrumPlacement.bottom),
            (
              timerSpot,
              beside ? SpectrumPlacement.start : SpectrumPlacement.bottom,
            ),
            (planSpot, SpectrumPlacement.top),
            (commandSpot, SpectrumPlacement.bottom),
          ].indexed)
            SpectrumTourStep(
              target: spot,
              placement: placement,
              title: Text(w.tourSteps[i].$1),
              body: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: ColoredBox(color: context.colors.layer1, child: app),
      );
    },
  );

  Widget _signedOut() => ColoredBox(
    color: context.colors.base,
    child: Center(
      child: SpectrumIllustratedMessage(
        illustration: const SpectrumIllustration(
          SpectrumIllustrations.handshake,
        ),
        title: Text(w.signedOut),
        message: Text(w.teamName),
        actions: [
          SpectrumButton(
            variant: SpectrumButtonVariant.accent,
            onPressed: () => c.signIn(true),
            child: Text(w.returnToStudio),
          ),
        ],
      ),
    ),
  );
}

/// What stands over the sheets: the app's name, the search, and Maya.
class _Toolbar extends StatelessWidget {
  const _Toolbar();

  @override
  Widget build(BuildContext context) {
    final host = context.workspace, w = context.words;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 12),
        child: Row(
          spacing: 20,
          children: [
            ExcludeSemantics(
              child: SpectrumIcon(
                SpectrumIcons.layers,
                size: 24,
                color: context.colors.body,
              ),
            ),
            Text('Stint', maxLines: 1, style: context.type.title.m),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: _SearchPill(key: host.commandSpot),
                ),
              ),
            ),
            Semantics(
              container: true,
              child: context.kit.press(
                context,
                label: '${w.settings}, ${context.crew.c.personName('maya')}',
                onPressed: () => host.go(Place.settings),
                child: context.kit.face(context, 'maya', size: 32),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The way to Search, drawn as the field it opens.
class _SearchPill extends StatelessWidget {
  const _SearchPill({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors, ui = context.type.ui, w = context.words;
    return RawButton(
      onPressed: context.workspace.openSearch,
      semanticLabel: w.searchOrAsk,
      excludeSemantics: true,
      builder: (context, states, _) => SpectrumSurface(
        face: SpectrumFace(
          fill: c.gray[25],
          line: c.gray[states.contains(WidgetState.hovered) ? 400 : 300],
          lineWidth: 2,
          radius: double.infinity,
          focus: states.contains(WidgetState.focused),
        ),
        child: ConstrainedBox(
          // As high as a page's own search, by finger and by pointer.
          constraints: BoxConstraints(
            minHeight: 32 * context.type.scale.factor,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 14, 4),
            child: Row(
              spacing: 8,
              children: [
                SpectrumIcon(SpectrumIcons.search, size: 20, color: c.body),
                Expanded(
                  child: Text(
                    w.searchOrAsk,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ui.m.copyWith(color: c.subdued),
                  ),
                ),
                Text(
                  stintShortcut(context, LogicalKeyboardKey.keyK),
                  textDirection: TextDirection.ltr,
                  style: ui.s.copyWith(color: c.subdued),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The places as signs beside the page of a middling window, New over them.
class _Rail extends StatelessWidget {
  const _Rail(this.destinations, {required this.open});

  final List<SpectrumDestination> destinations;
  final int open;

  @override
  Widget build(BuildContext context) => RawNavigationSafeArea(
    child: Column(
      children: [
        Builder(
          builder: (anchor) => context.kit.signButton(
            context,
            StudioSign.add,
            context.words.startNew,
            () => context.host.startNew(anchor),
          ),
        ),
        Expanded(
          child: SpectrumSideNavigation(
            isCollapsed: true,
            destinations: destinations,
            selectedIndex: open,
            onDestinationSelected: (i) => context.host.go(Place.tabs[i]),
          ),
        ),
      ],
    ),
  );
}
