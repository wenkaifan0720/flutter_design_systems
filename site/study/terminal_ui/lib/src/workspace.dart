part of '../stint_terminal.dart';

extension _Look on BuildContext {
  /// The app round the page, as Terminal has it.
  _WorkspaceState get terminal => host as _WorkspaceState;
}

/// The whole window is one screen of a terminal: its lists in panes at the
/// start, the page beside them, and one line at the foot that says where Maya
/// is, what her timer runs on and which keys there are.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;

  @override
  late _TerminalKit kit;

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      commandSpot = GlobalKey();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    kit = _TerminalKit(context.termGrid);
  }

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
    showTermCommandPalette(
      context: context,
      title: w.searchOrAsk,
      hintText: w.searchOrAsk,
      emptyText: w.noCommands,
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

  /// Stops the timer, or starts it on the task it would start.
  void timerKey() {
    if (!maySearch) return;
    final (:task, choices: _, :next) = timer;
    if (task != null) {
      c.stopTimer();
    } else if (next != null) {
      c.track(next.id);
    }
  }

  /// Asks which task the timer goes on with.
  void switchKey() {
    if (!maySearch) return;
    final (:task, :choices, next: _) = timer;
    if (choices.isEmpty) return;
    showTermCommandPalette(
      context: context,
      title: w.switchTask,
      hintText: w.search,
      emptyText: w.noMatches,
      commands: [
        for (final choice in choices)
          RawCommand(
            label: w.text(choice.title),
            group: c.projectName(choice.project),
            onPressed: () =>
                task != null ? c.track(choice.id) : queue(choice.id),
          ),
      ],
    );
  }

  void goByKey(Place place) {
    if (maySearch) go(place);
  }

  /// The panes with the lists stand beside the page.
  @override
  bool get beside => MediaQuery.sizeOf(context).width >= _sideFrom;
  static const _sideFrom = 1024.0;

  @override
  Widget? get searchAct => beside
      ? null
      : _SignKey(
          '/',
          label: context.isPhone ? w.searchOrAsk : stintSearchTip(context, w),
          onPressed: openSearch,
        );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) {
        return TermPageGround(
          child: Center(
            child: TermEmptyState(
              title: Text(w.signedOut),
              action: _Key(
                TermButton.filled(
                  label: Text(w.returnToStudio),
                  onPressed: () => c.signIn(true),
                ),
              ),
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
      return TermTour(
        steps: [
          for (final (i, (spot, side)) in [
            // Beside it on a wide window, where it is as high as the page.
            (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            TermTourStep(
              target: spot,
              side: side,
              title: w.tourSteps[i].$1,
              description: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: TermPageGround(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: RawAdaptiveShell(
                  mode: mode,
                  showNavigation: !bar || !opened,
                  selectedIndex: places.indexOf(bar ? c.place.inBar : c.place),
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
                  destinationBuilder: (context, _, details) => _Destination(
                    places[details.index],
                    states: details.states,
                    rail: !bar,
                  ),
                  navigationBuilder: (context, navigation) => switch (mode) {
                    RawNavigationMode.sidebar => const _SidePanes(),
                    RawNavigationMode.rail => _Rail(navigation.destinations),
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
              // A phone's screen has its places at the foot, and no keys.
              if (!bar) const RawToasterKeepClear(child: _StatusLine()),
            ],
          ),
        ),
      );
    },
  );
}

/// The line at the screen's foot, as a multiplexer has it: the place, what the
/// timer runs on, what waits for Maya, and the keys that work everywhere.
class _StatusLine extends StatelessWidget {
  const _StatusLine();

  @override
  Widget build(BuildContext context) {
    final host = context.host, crew = context.crew, c = crew.c, w = c.words;
    final ink = context.termTheme;
    final running = c.data.timer;
    final (:task, choices: _, :next) = host.timer;
    final needs = crew.needs.length;
    return StreamBuilder<DateTime>(
      stream: c.ticks(const Duration(seconds: 1)),
      initialData: c.repository.now(),
      builder: (context, now) => TermStatusLine(
        mode: Text(w.nameOf(c.place)),
        segments: [
          // Today has the timer in a pane of its own.
          if (running != null && task != null && c.place != Place.today)
            TermStatusSegment(
              '${context.termGlyphs.filled} '
              '${w.elapsed(now.data!.difference(running.start))} '
              '${w.text(task.title)}',
              color: ink.success,
              semanticLabel: [
                w.runningTimer,
                w.text(task.title),
              ].join(w.listSeparator),
            ),
          if (needs > 0)
            TermStatusSegment(
              '${context.termGlyphs.warning} ${w.questionCount(needs)}',
              color: ink.warning,
              semanticLabel: w.questionCount(needs),
            ),
        ],
        keys: [
          if (task != null || next != null)
            (
              keys: termKeyLabel(_timerKey),
              label: task != null ? w.stopTimer : w.startTimer,
            ),
          (
            keys: termKeyLabel(stintKey(LogicalKeyboardKey.keyK)),
            label: w.searchOrAsk,
          ),
        ],
      ),
    );
  }
}

/// A place in a phone's bar, its name alone, or its sign in the rail. The one
/// that is open is in inverse video; a mark after it says that something waits
/// there.
class _Destination extends StatelessWidget {
  const _Destination(this.place, {required this.states, required this.rail});

  final Place place;
  final Set<WidgetState> states;
  final bool rail;

  @override
  Widget build(BuildContext context) {
    final ink = context.termTheme, grid = context.termGrid;
    final selected = states.contains(WidgetState.selected);
    final focused = states.contains(WidgetState.focused);
    final color = selected
        ? ink.background
        : termHoverTextColor(ink, ink.foreground, states);
    final name = context.words.nameOf(place);
    final words = Text.rich(
      TextSpan(
        text: rail ? _signs[signOfPlace(place)] : name,
        children: [
          if (context.host.waitingIn(place) > 0)
            TextSpan(
              text: context.termGlyphs.warning,
              style: TextStyle(color: selected ? color : ink.warning),
            ),
        ],
      ),
      softWrap: false,
      style: (selected ? ink.boldStyle : ink.textStyle).copyWith(color: color),
    );
    final face = Container(
      height: math.max(grid.lines(2), rail ? 0 : 48),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? ink.foreground : null,
        border: focused
            ? Border.all(
                color: ink.accent,
                width: 2 * termStrokeWidth(ink, grid),
              )
            : null,
      ),
      child: FittedBox(fit: BoxFit.scaleDown, child: words),
    );
    return rail ? TermTooltip(message: name, child: face) : face;
  }
}

/// A phone's places along the foot of the screen.
class _Bar extends StatelessWidget {
  const _Bar(this.places, this.destinations);

  final List<Place> places;
  final List<Widget> destinations;

  @override
  Widget build(BuildContext context) {
    final ink = context.termTheme, grid = context.termGrid;
    // Each as wide as its name, so that all five fit a line.
    double widthOf(Place place) =>
        grid.widthOf('${context.words.nameOf(place)}  ');
    final wanted = places.fold(0.0, (sum, place) => sum + widthOf(place));
    final row = Row(
      children: [
        for (final (i, place) in places.indexed)
          Expanded(flex: widthOf(place).ceil(), child: destinations[i]),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ink.surface,
        border: Border(
          top: BorderSide(color: ink.rule, width: termStrokeWidth(ink, grid)),
        ),
      ),
      child: SafeArea(
        top: false,
        // Enlarged, all of them grow as far as the line has room, and alike.
        child: LayoutBuilder(
          builder: (context, box) => wanted <= box.maxWidth
              ? row
              : MediaQuery.withClampedTextScaling(
                  maxScaleFactor: math.max(
                    1,
                    MediaQuery.textScalerOf(context).scale(1) *
                        box.maxWidth /
                        wanted,
                  ),
                  child: row,
                ),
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
    final ink = context.termTheme, grid = context.termGrid;
    final host = context.host;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ink.surface,
        border: BorderDirectional(
          end: BorderSide(color: ink.rule, width: termStrokeWidth(ink, grid)),
        ),
      ),
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: grid.cols(6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.only(bottom: grid.lineHeight),
                child: Builder(
                  builder: (anchor) => Center(
                    child: _SignKey(
                      _signs[StudioSign.add]!,
                      label: host.w.startNew,
                      onPressed: () => host.startNew(anchor),
                    ),
                  ),
                ),
              ),
              ...destinations,
            ],
          ),
        ),
      ),
    );
  }
}
