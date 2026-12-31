part of '../stint_fluent2_design.dart';

extension _Look on BuildContext {
  Fluent2ThemeData get t => fluent2Theme;
  Fluent2Colors get colors => fluent2Theme.colors;
  RawCornerScale get corners => fluent2Theme.shapeScheme.corners;
  bool get still => rawReduceMotionOf(this);

  /// Whether a quiet key has an outline, as in high contrast.
  bool get boxed => fluent2Theme.colors.transparentStroke.a > 0;
}

/// The app in a window: its places at the side, one bar over every page with
/// what can be begun and the timer that runs, and what one opens in a pane
/// beside the list it was picked from. A phone has a page at a time.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _FluentKit();

  final _page = GlobalKey();

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      searchSpot = GlobalKey();

  /// Whether the places have their names; by the window's width until Maya says.
  bool? named;
  bool get _named => named ?? MediaQuery.sizeOf(context).width >= 1280;

  /// How much of the window the places take.
  double get placesWidth => _named ? 212 : 48;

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

  /// The list one chooses from stands beside what was chosen.
  @override
  bool get beside => MediaQuery.sizeOf(context).width >= 1000;

  @override
  Widget? get searchAct => context.isPhone
      ? Fluent2IconButton(
          const Fluent2Icon(Fluent2Icons.search),
          semanticLabel: w.searchOrAsk,
          size: Fluent2ButtonSize.large,
          onPressed: openSearch,
        )
      : null;

  void openSearch() {
    if (!maySearch) return;
    final groups = <String, List<_Found<StudioCommand>>>{};
    for (final command in commands) {
      groups
          .putIfAbsent(command.group, () => [])
          .add(
            _Found(
              command,
              command.label,
              leading: command.leading,
              also: [command.group, ...command.keywords],
            ),
          );
    }
    _find(
      context,
      hint: w.searchOrAsk,
      nothing: w.noCommands,
      groups: groups,
    ).then((command) => command?.run());
  }

  static const _icons = {
    Place.today: (Fluent2Icons.weatherSunny, Fluent2Icons.weatherSunnyFilled),
    Place.tasks: (Fluent2Icons.taskListLtr, Fluent2Icons.taskListLtrFilled),
    Place.projects: (Fluent2Icons.folder, Fluent2Icons.folderFilled),
    Place.time: (Fluent2Icons.clock, Fluent2Icons.clockFilled),
    Place.chats: (Fluent2Icons.chat, Fluent2Icons.chatFilled),
    Place.settings: (Fluent2Icons.settings, Fluent2Icons.settingsFilled),
  };

  /// The name of a place, and what waits in it.
  String _heard(Place place) => [
    w.nameOf(place),
    if (waitingIn(place) > 0) waitingWords(place),
  ].join(w.listSeparator);

  /// What can be begun, what the open place begins at the front.
  List<
    ({StudioSign sign, String short, String name, Future<void> Function() act})
  >
  get _begun {
    final first = switch (c.place) {
      Place.chats => 0,
      Place.projects => 1,
      Place.time => 3,
      _ => 2,
    };
    final all = beginnings;
    return [all[first], ...all.where((one) => one != all[first])];
  }

  Future<void> _account(BuildContext anchor) async {
    final chosen = await kit.menu<bool>(
      anchor,
      label: c.personName('maya'),
      choices: [
        StudioChoice(true, w.settings, leading: kit.sign(StudioSign.settings)),
        StudioChoice(
          false,
          w.signOut,
          leading: const Fluent2Icon(Fluent2Icons.signOut),
        ),
      ],
    );
    if (!mounted || chosen == null) return;
    await (chosen ? go(Place.settings) : signOut());
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) {
        return ColoredBox(
          color: context.colors.neutralBackground2,
          child: Center(
            child: kit.empty(
              context,
              title: w.signedOut,
              act: w.returnToStudio,
              onAct: () => c.signIn(true),
            ),
          ),
        );
      }
      // Under one key, it keeps what is open as the window changes and as the bar
      // goes from under what one opens.
      final page = Semantics(
        key: _page,
        container: true,
        child: StintPane.body(
          child: switch (c.place) {
            Place.today => today(),
            Place.tasks => TasksPlace(host: this),
            Place.projects => projects(),
            // It is built like Today, and a page of its own.
            Place.time => KeyedSubtree(
              key: const ValueKey(Place.time),
              child: time(),
            ),
            Place.settings => SettingsPage(told: told),
            _ => chats(),
          },
        ),
      );
      return _tour(context.isPhone ? _phone(page) : _window(page));
    },
  );

  Widget _phone(Widget page) => ColoredBox(
    color: context.colors.neutralBackground2,
    child: Column(
      children: [
        Expanded(
          child: opened
              ? page
              : MediaQuery.removePadding(
                  context: context,
                  removeBottom: true,
                  child: page,
                ),
        ),
        if (!opened)
          Fluent2Theme(
            // The names of a bar are smaller than the words of a page.
            data: context.t.copyWith(
              typeRamp: context.t.typeRamp.copyWith(
                caption1: context.t.typeRamp.caption2,
                caption1Strong: context.t.typeRamp.caption2Strong,
              ),
            ),
            child: Fluent2NavigationBar(
              solid: true,
              selectedIndex: Place.tabs.indexOf(c.place.inBar),
              onDestinationSelected: (i) => go(Place.tabs[i]),
              items: [
                for (final place in Place.tabs)
                  Fluent2NavItem(
                    _badged(
                      place,
                      Fluent2Icon(_icons[place]!.$1),
                      counted: true,
                    ),
                    _heard(place),
                    null,
                    _badged(
                      place,
                      Fluent2Icon(_icons[place]!.$2),
                      counted: true,
                    ),
                    Text(w.nameOf(place)),
                  ),
              ],
            ),
          ),
      ],
    ),
  );

  /// The sign of a place with a mark on it while something waits there, or with
  /// how much it is.
  Widget _badged(Place place, Widget icon, {bool counted = false}) =>
      switch (waitingIn(place)) {
        0 => icon,
        final count when counted => MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: Fluent2Badge(
            count,
            size: Fluent2BadgeSize.small,
            color: Fluent2BadgeCountColor.danger,
            child: icon,
          ),
        ),
        _ => Fluent2Badge.dot(
          color: Fluent2BadgeCountColor.danger,
          child: icon,
        ),
      };

  Widget _window(Widget page) => ColoredBox(
    color: context.colors.neutralBackground4,
    child: SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The frame keeps its lines beside the pages' large text.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: _titleBar(),
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // What was done is said over the page, not over the places.
                StintSide(
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.3,
                    child: _places(),
                  ),
                ),
                Expanded(
                  child: _Layer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.3,
                          child: _Commands(this),
                        ),
                        Expanded(child: page),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  /// The app's name, its search in the middle, and who is at work in it.
  Widget _titleBar() {
    final own = Fluent2Localizations.of(context);
    return SizedBox(
      height: 48,
      child: LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    child: Center(
                      child: _Hinted(
                        _named ? own.collapseNavigation : own.expandNavigation,
                        child: Fluent2IconButton(
                          const Fluent2Icon(Fluent2Icons.navigation),
                          semanticLabel: _named
                              ? own.collapseNavigation
                              : own.expandNavigation,
                          onPressed: () => setState(() => named = !_named),
                        ),
                      ),
                    ),
                  ),
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 2),
                      child: Text(
                        'Stint',
                        maxLines: 1,
                        style: context.t.body1Strong,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: math.min(468, box.maxWidth * .5),
              child: KeyedSubtree(key: searchSpot, child: _SearchBox(this)),
            ),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 16),
                  child: Builder(
                    builder: (anchor) => kit.press(
                      context,
                      label: c.personName('maya'),
                      onPressed: () => _account(anchor),
                      child: const _Face('maya', size: 28),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _places() {
    final open = _named;
    const places = [...Place.tabs, Place.settings];
    Widget item(Place place) {
      final (icon, filled) = _icons[place]!;
      final count = waitingIn(place);
      final entry = Fluent2NavigationDrawerItem(
        icon: open ? Fluent2Icon(icon) : _badged(place, Fluent2Icon(icon)),
        selectedIcon: open
            ? Fluent2Icon(filled)
            : _badged(place, Fluent2Icon(filled)),
        label: _heard(place),
        labelWidget: Text(w.nameOf(place), maxLines: 1),
        selected: c.place == place,
        collapsed: !open,
        trailing: count == 0
            ? null
            : ExcludeSemantics(
                child: Fluent2Badge(
                  count,
                  color: Fluent2BadgeCountColor.danger,
                ),
              ),
        onPressed: () => go(place),
      );
      return RawNavigationItem(
        index: places.indexOf(place),
        child: open
            ? entry
            : _Hinted(
                w.nameOf(place),
                position: Fluent2TooltipPosition.after,
                child: entry,
              ),
      );
    }

    return RawNavigationGroup(
      mode: open ? RawNavigationMode.sidebar : RawNavigationMode.rail,
      selectedIndex: places.indexOf(c.place),
      count: places.length,
      child: AnimatedContainer(
        width: placesWidth,
        duration: context.still
            ? Duration.zero
            : const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: ClipRect(
          child: OverflowBox(
            alignment: AlignmentDirectional.topStart,
            minWidth: placesWidth,
            maxWidth: placesWidth,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 2,
                        children: [for (final place in Place.tabs) item(place)],
                      ),
                    ),
                  ),
                  item(Place.settings),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tour(Widget child) => Fluent2Tour(
    steps: [
      for (final (i, (spot, side)) in [
        (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
        (timerSpot, beside ? RawPopoverSide.start : RawPopoverSide.below),
        (planSpot, beside ? RawPopoverSide.start : RawPopoverSide.above),
        (searchSpot, RawPopoverSide.below),
      ].indexed)
        Fluent2TourStep(
          target: spot,
          side: side,
          title: w.tourSteps[i].$1,
          body: w.tourSteps[i].$2,
        ),
    ],
    step: c.tourStep,
    onStepChanged: c.showTourStep,
    child: child,
  );

  /// The chats beside the open one, on a wide window; else one at a time.
  Widget chats() => beside
      ? _Panes(list: const _ChatPane(), page: chatsPlace(this))
      : chatsPlace(this);

  /// The projects beside the open one; all of them as cards when none is.
  Widget projects() {
    final place = roomsPlace(this, overview: overview);
    return beside && c.openedProject != null
        ? _Panes(list: const _ProjectPane(), page: place)
        : place;
  }
}

/// [child] with its name beside it under a pointer.
class _Hinted extends StatelessWidget {
  const _Hinted(
    this.name, {
    this.position = Fluent2TooltipPosition.below,
    required this.child,
  });

  final String name;
  final Fluent2TooltipPosition position;
  final Widget child;

  @override
  Widget build(BuildContext context) => Fluent2Tooltip(
    message: name,
    position: position,
    excludeFromSemantics: true,
    child: child,
  );
}

/// The way to Search, as the field it opens.
class _SearchBox extends StatelessWidget {
  const _SearchBox(this.host);

  final _WorkspaceState host;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors, w = host.w;
    final quiet = context.t.body1.c(colors.neutralForeground3);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: colors.neutralStroke1),
        borderRadius: BorderRadius.circular(context.corners.small),
      ),
      child: _Told(
        label: w.searchOrAsk,
        color: colors.neutralBackground1,
        onTap: host.openSearch,
        child: SizedBox(
          height: 32,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              spacing: 8,
              children: [
                Icon(
                  Fluent2Icons.search,
                  size: 16,
                  color: colors.neutralForeground3,
                ),
                Expanded(
                  child: Text(
                    w.searchOrAsk,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: quiet,
                  ),
                ),
                Text(
                  stintShortcut(context, LogicalKeyboardKey.keyK),
                  textDirection: TextDirection.ltr,
                  style: context.t.caption1.c(colors.neutralForeground3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The layer the pages lie on: round where it meets the places.
class _Layer extends StatelessWidget {
  const _Layer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.neutralStroke2,
      borderRadius: BorderRadiusDirectional.only(
        topStart: Radius.circular(context.corners.large),
      ),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.only(start: 1, top: 1),
      child: ClipRRect(
        borderRadius: BorderRadiusDirectional.only(
          topStart: Radius.circular(math.max(0, context.corners.large - 1)),
        ),
        child: ColoredBox(
          color: context.colors.neutralBackground2,
          child: child,
        ),
      ),
    ),
  );
}

/// The one bar over every page: what can be begun, what the open place begins
/// first, and at its end the timer that runs. What has no room for its name goes
/// under the dots.
class _Commands extends StatelessWidget {
  const _Commands(this.host);

  final _WorkspaceState host;

  static const height = 48.0;

  @override
  Widget build(BuildContext context) {
    final all = host._begun, colors = context.colors;
    // Today shows the timer itself.
    final runs =
        host.c.data.timer != null &&
        host.timer.task != null &&
        host.c.place != Place.today;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.neutralBackground1,
        border: Border(bottom: BorderSide(color: colors.neutralStroke2)),
      ),
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: LayoutBuilder(
            builder: (context, box) {
              var room = box.maxWidth - 44 - (runs ? 230 : 0);
              var shown = 0;
              for (final one in all) {
                room -=
                    58 +
                    widthOfAll(context, [
                      TextSpan(text: one.name),
                    ], context.t.body1Strong);
                if (room < 0 && shown > 0) break;
                shown++;
              }
              return Row(
                spacing: 4,
                children: [
                  for (final (i, one) in all.take(shown).indexed)
                    Fluent2Button(
                      appearance: i == 0
                          ? Fluent2ButtonAppearance.primary
                          : Fluent2ButtonAppearance.subtle,
                      icon: ExcludeSemantics(
                        child: i == 0
                            ? const Fluent2Icon(Fluent2Icons.add)
                            : host.kit.sign(one.sign),
                      ),
                      onPressed: one.act,
                      child: Text(one.name, maxLines: 1),
                    ),
                  if (shown < all.length)
                    Builder(
                      builder: (anchor) => host.kit.signButton(
                        context,
                        StudioSign.more,
                        host.w.startNew,
                        () => _more(anchor, all.skip(shown).toList()),
                      ),
                    ),
                  // The timer has all the room that is left for its task's name.
                  Expanded(
                    child: runs
                        ? Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: _Running(host),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _more(
    BuildContext anchor,
    List<
      ({
        StudioSign sign,
        String short,
        String name,
        Future<void> Function() act,
      })
    >
    rest,
  ) async {
    final chosen = await host.kit.menu<int>(
      anchor,
      label: host.w.startNew,
      choices: [
        for (final (i, one) in rest.indexed)
          StudioChoice(i, one.name, leading: host.kit.sign(one.sign)),
      ],
    );
    if (host.mounted && chosen != null) await rest[chosen].act();
  }
}

/// The timer that runs, in the bar over the pages: its task leads to Today, the
/// button beside it stops it.
class _Running extends StatelessWidget {
  const _Running(this.host);

  final _WorkspaceState host;

  @override
  Widget build(BuildContext context) {
    final c = host.c, w = host.w, task = host.timer.task!;
    final start = c.data.timer!.start;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Flexible(
          child: _Told(
            label: [w.runningTimer, w.text(task.title)].join(w.listSeparator),
            onTap: () => host.showTimer(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  Flexible(
                    child: Text(
                      w.text(task.title),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.t.body1,
                    ),
                  ),
                  StreamBuilder<DateTime>(
                    stream: c.ticks(const Duration(minutes: 1)),
                    initialData: c.repository.now(),
                    builder: (context, now) => Text(
                      w.duration(now.data!.difference(start).inMinutes),
                      style: context.t.body1Strong.tabular.c(
                        context.colors.brandForeground1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        _Hinted(
          w.stopTimer,
          child: Fluent2IconButton(
            const _StopSign(),
            semanticLabel: w.stopTimer,
            onPressed: c.stopTimer,
          ),
        ),
      ],
    );
  }
}

/// The square that stops the timer.
class _StopSign extends StatelessWidget {
  const _StopSign();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 20,
    child: Center(
      child: SizedBox.square(
        dimension: 11,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: IconTheme.of(context).color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    ),
  );
}

/// The line between two panes.
class _Edge extends StatelessWidget {
  const _Edge();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 1,
    child: ColoredBox(color: context.colors.neutralStroke2),
  );
}

/// The list one chooses from in a pane of its own, beside what was chosen.
class _Panes extends StatelessWidget {
  const _Panes({required this.list, required this.page});

  final Widget list, page;

  static double widthOf(BuildContext context) =>
      292 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3);

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        width: widthOf(context),
        child: ColoredBox(
          color: context.colors.neutralBackground3,
          child: StintPane.list(side: 0, child: PagePart(child: list)),
        ),
      ),
      const _Edge(),
      Expanded(
        child: StintPane.detail(child: PagePart(child: page)),
      ),
    ],
  );
}

/// A page, with what belongs to it in a pane at the window's end. It stays the
/// same page as its [side] comes and goes.
class _Workbench extends StatelessWidget {
  const _Workbench({required this.page, required this.side});

  final Widget page;
  final Widget? side;

  static const width = 340.0;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        // Tab walks a page whole before the pane beside it.
        child: FocusTraversalGroup(
          policy: StintPaneTraversalPolicy(
            requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                ?.requestFocusCallback,
          ),
          child: page,
        ),
      ),
      if (side case final side?) ...[
        const _Edge(),
        SizedBox(
          width: width - 1,
          child: StintPane.side(
            child: ColoredBox(
              color: context.colors.neutralBackground3,
              child: PagePart(
                child: SingleChildScrollView(
                  child: StintRoom(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      20,
                      20,
                      24 + MediaQuery.paddingOf(context).bottom,
                    ),
                    child: side,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );
}

/// A list pane: its name and its rows.
class _ListPane extends StatelessWidget {
  const _ListPane({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        height: _Page.headHeight,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Semantics(
              header: true,
              child: StintTitle(title, style: context.t.subtitle1),
            ),
          ),
        ),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          children: [
            for (final row in children)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(context.corners.small),
                  child: row,
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

class _ChatPane extends StatelessWidget {
  const _ChatPane();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, kit = context.kit;
    return _ListPane(
      title: w.nameOf(Place.chats),
      children: [
        for (final talk in crew.chats)
          _Row(
            leading: TalkFace(talk),
            title: crew.titleOf(talk),
            titleLines: 1,
            facts: switch (talk.last) {
              null => null,
              Message(who: 'maya', :final text) => w.said(w.you, w.text(text)),
              Message(:final text) => w.text(text),
            }?.replaceAll('\n', ' '),
            factLines: 1,
            selected: c.openedChat == talk.id,
            trailing: talk.unread > 0
                ? kit.badge(talk.unread, w.unreadCount(talk.unread))
                : switch (talk.only) {
                    final who? when agentOf(who) != null => switch (crew
                        .stateOf(who)) {
                      RawWorkState.waiting => null,
                      final state => kit.state(
                        state,
                        size: 16,
                        label: w.agentState(state),
                      ),
                    },
                    _ => null,
                  },
            onPressed: () => context.host.openTalk(talk.id),
          ),
      ],
    );
  }
}

class _ProjectPane extends StatelessWidget {
  const _ProjectPane();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, kit = context.kit;
    return _ListPane(
      title: w.projects,
      children: [
        for (final project in c.everyProject)
          if (c.data.plans[project.id] case final plan?)
            _Row(
              leading: kit.projectMark(context, project.id),
              title: c.projectName(project.id),
              titleLines: 1,
              facts: w.stageName(plan.stage),
              selected: c.openedProject == project.id,
              trailing: switch (crew.needsIn(project.id)) {
                0 => null,
                final needs => kit.badge(needs, w.waitingForYou(needs)),
              },
              onPressed: () => context.host.openRoom(project.id),
            ),
        _Row(
          leading: const SizedBox(
            width: 32,
            child: Fluent2Icon(Fluent2Icons.grid),
          ),
          title: w.allProjects,
          onPressed: () => context.host.go(Place.projects),
        ),
      ],
    );
  }
}

/// One of Stint's pages: its name in the row of its buttons, its views beside the
/// name where there is room. In a wide window the page stands in the middle.
class _Page extends StatefulWidget {
  const _Page({
    required this.title,
    this.facts,
    this.mark,
    this.back,
    this.acts = const [],
    this.views,
    this.scroll = true,
    this.footer,
    required this.body,
  });

  final String title;
  final String? facts;
  final Widget? mark;
  final VoidCallback? back;
  final List<Widget> acts;
  final StudioViews? views;
  final bool scroll;
  final Widget? footer;
  final Widget body;

  static const headHeight = 60.0;

  /// What a page leaves free at its sides.
  static double marginOf(BuildContext context) => context.isPhone ? 16 : 24;

  /// How wide a page gets: as wide as it is where the window is as wide as the
  /// pages are drawn for. With [alone] the pane beside it is left out.
  static double widestOf(BuildContext context, {bool alone = false}) {
    final bench = context.findAncestorWidgetOfExactType<_Workbench>();
    final panes = context.findAncestorWidgetOfExactType<_Panes>();
    // Between two panes a talk may still be as wide as on its own.
    return math.max(
      context.kit.talkWidth,
      math.min(
        1200,
        WideWindow.widest -
            (context.host as _WorkspaceState).placesWidth -
            (panes == null ? 0 : _Panes.widthOf(context)) -
            (alone || bench?.side == null ? 0 : _Workbench.width) -
            2 * marginOf(context),
      ),
    );
  }

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  /// Two pages may stand beside each other: each scrolls by its own.
  final scroller = PageScroll();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    scroller.standIn(context);
  }

  @override
  void dispose() {
    scroller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.neutralBackground2,
    child: LayoutBuilder(builder: _layOut),
  );

  Widget _layOut(BuildContext context, BoxConstraints box) {
    final margin = _Page.marginOf(context), phone = context.isPhone;
    // A chat on its own is as wide as its talk, its bar's words too.
    final column = PageColumn.widthOf(context);
    // All views of a project take one column, in the middle of the room that
    // they have without the pane beside the talk, so that nothing over them moves
    // from view to view. The talk takes of it what that pane leaves.
    final shared =
        column == null &&
        context.findAncestorWidgetOfExactType<_Panes>() != null &&
        context.findAncestorWidgetOfExactType<_Workbench>()?.side != null;
    final widest = column == null
        ? _Page.widestOf(context, alone: shared)
        : column - 2 * margin;
    final room = box.maxWidth + (shared ? _Workbench.width : 0);
    final centred = math.max(margin, ((room - widest) / 2).floorToDouble());
    // A list that makes room for the task that opens beside it keeps its start,
    // so its rows stay where they were pressed.
    final list = StintPane.of(context) == StintPaneKind.list && !phone;
    final start = list ? _listStart(context, margin) : centred;
    final end = list || shared
        ? math.max(margin, box.maxWidth - start - widest)
        : centred;
    final edges = EdgeInsetsDirectional.only(start: start, end: end);
    final media = MediaQuery.of(context);
    final foot = math.max(media.padding.bottom, media.viewInsets.bottom);
    return UnderBar(
      builder: (context, under) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: under || (!phone && widget.views != null)
                      ? context.colors.neutralStroke2
                      : const Color(0x00000000),
                ),
              ),
            ),
            child: SafeArea(
              bottom: false,
              left: false,
              right: false,
              child: _Head(
                widget,
                edges: edges,
                width: box.maxWidth - start - end,
              ),
            ),
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: widget.scroll
                  ? SingleChildScrollView(
                      key: context.scrollKey,
                      controller: scroller,
                      child: InsidePage(
                        child: StintRoom(
                          padding: edges.add(
                            EdgeInsets.only(
                              top: widget.views == null ? 8 : 16,
                              // A field at the foot makes its own room.
                              bottom: 32 + (widget.footer == null ? foot : 0),
                            ),
                          ),
                          child: widget.body,
                        ),
                      ),
                    )
                  : Padding(
                      padding: edges.add(
                        EdgeInsets.only(
                          top: 8,
                          // A footer stands over the keyboard itself.
                          bottom: widget.footer == null
                              ? media.viewInsets.bottom
                              : 0,
                        ),
                      ),
                      child: widget.body,
                    ),
            ),
          ),
          if (widget.footer case final footer?)
            Padding(
              padding: edges.add(EdgeInsets.only(top: 12, bottom: 12 + foot)),
              child: footer,
            ),
        ],
      ),
    );
  }

  /// Where the list of tasks begins: in the middle of its room, and closer to
  /// its edge while a task is open.
  static double _listStart(BuildContext context, double margin) {
    final places = (context.host as _WorkspaceState).placesWidth;
    double startIn(double window) => math.max(
      margin,
      ((window - places - _Page.widestOf(context)) / 2).floorToDouble(),
    );
    final window = MediaQuery.sizeOf(context).width;
    final near = startIn(math.min(window, WideWindow.widest));
    // What is left of the room beside the pages, as the task comes.
    final side = WideWindow.sideOf(context);
    final share = side == 0 ? 0.0 : WideWindow.beside(context) / side;
    return near + (startIn(window) - near) * share;
  }
}

/// The name of a page, its views and its buttons.
class _Head extends StatelessWidget {
  const _Head(this.page, {required this.edges, required this.width});

  final _Page page;
  final EdgeInsetsGeometry edges;
  final double width;

  /// What the bar over the pages begins already has no button in a page.
  List<Widget> _acts(BuildContext context) {
    if (context.isPhone) {
      // What a page begins stands at its end, on every page.
      bool begins(Widget act) =>
          act is _SignAct &&
          (act.sign == StudioSign.add || act.sign == StudioSign.write);
      return [
        ...page.acts.where((act) => !begins(act)),
        ...page.acts.where(begins),
      ];
    }
    final begun = {for (final one in context.host.beginnings) one.name};
    return [
      for (final act in page.acts)
        if (switch (act) {
          _Act(:final label) ||
          _SignAct(:final label) => !begun.contains(label),
          _ => true,
        })
          act,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final phone = context.isPhone, t = context.t;
    final views = page.views, acts = _acts(context);
    // A place is named larger than what is opened in it.
    final place =
        page.back == null &&
        page.mark == null &&
        StintPane.of(context) != StintPaneKind.detail;
    final style = !place
        ? t.subtitle2
        : phone
        ? t.title3
        : t.subtitle1;
    final lead = page.back != null || (page.mark != null && !phone)
        ? 44.0
        : 0.0;
    final named = widthOfAll(context, [TextSpan(text: page.title)], style) + 2;
    final tabs = views == null || phone
        ? 0.0
        : _Views.widthOf(context, views, counted: views.counts != null) + 8;
    // The views stand beside the name where both have room.
    final inline =
        tabs > 0 && lead + math.min(named, 280) + 24 + tabs + 60 <= width;

    final name = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: StintTitle(page.title, style: style)),
        if (page.facts case final facts?)
          Text(
            facts,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.kit.text(context).quiet,
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: page.back == null
              ? edges
              : edges.subtract(const EdgeInsetsDirectional.only(start: 8)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _Page.headHeight),
            child: Row(
              children: [
                if (page.back case final back?)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: context.kit.signButton(
                      context,
                      StudioSign.back,
                      context.words.back,
                      back,
                    ),
                  ),
                if (page.mark case final mark? when !phone)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: ExcludeSemantics(child: mark),
                  ),
                if (inline) ...[
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: math.max(
                        math.min(named, 280),
                        width - lead - 24 - tabs - 60,
                      ),
                    ),
                    child: name,
                  ),
                  const SizedBox(width: 20),
                  SizedBox(
                    width: tabs,
                    height: _Page.headHeight,
                    child: Align(
                      alignment: AlignmentDirectional.bottomStart,
                      child: _Views(views!),
                    ),
                  ),
                  const Spacer(),
                ] else
                  Expanded(child: name),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: phone && !context.boxed ? 0 : 8,
                  children: acts,
                ),
              ],
            ),
          ),
        ),
        if (views != null && !inline)
          Padding(
            padding: edges.add(EdgeInsets.only(bottom: phone ? 12 : 0)),
            child: _Views(views),
          ),
      ],
    );
  }
}
