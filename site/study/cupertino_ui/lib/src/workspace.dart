part of '../stint_cupertino.dart';

extension _Look on BuildContext {
  bool get still => rawReduceMotionOf(this);

  /// The quarter turn that brings a sign from the way one reads to down.
  double get down => Directionality.of(this) == TextDirection.rtl ? -.25 : .25;
  bool get isDark => CupertinoTheme.brightnessOf(this) == Brightness.dark;
  Color ios(Color color) => CupertinoDynamicColor.resolve(color, this);
  Color get accent => CupertinoTheme.of(this).primaryColor;

  /// Words in the accent, where they are small: they read on every ground.
  Color get accentInk => RawPalette.readableTone(
    accent,
    on: [
      ios(CupertinoColors.secondarySystemGroupedBackground),
      ios(stintCupertinoGround),
    ],
    ratio: 4.5,
  );

  /// Words and signs on the accent: white, or black where white is too faint.
  Color get onAccent =>
      RawPalette.contrastRatio(CupertinoColors.white, accent) >= 3
      ? CupertinoColors.white
      : CupertinoColors.black;

  /// Iphone's text at [size].
  TextStyle type(double size, [FontWeight weight = FontWeight.w400]) =>
      CupertinoTheme.of(this).textTheme.textStyle.copyWith(
        fontSize: size,
        fontWeight: weight,
        textBaseline: TextBaseline.alphabetic,
        height: words.arabic ? 1.35 : 1.3,
        letterSpacing: size >= 20 ? 0 : -.2,
      );

  Color get quiet => ios(CupertinoColors.secondaryLabel).withValues(alpha: .8);

  /// [hue] as an ink: dark enough to read on a light page.
  Color inkOf(CupertinoDynamicColor hue) =>
      isDark ? hue.darkColor : hue.highContrastColor;
}

/// Each place has a colour of its own, on its tile and in its page's title.
const _hues = <Place, CupertinoDynamicColor>{
  Place.today: CupertinoColors.systemBlue,
  Place.tasks: CupertinoColors.systemOrange,
  Place.projects: CupertinoColors.systemPurple,
  Place.time: CupertinoColors.systemPink,
  Place.chats: CupertinoColors.systemGreen,
  Place.settings: CupertinoColors.systemGrey,
};

const _placeIcons = <Place, (IconData, IconData)>{
  Place.today: (CupertinoIcons.sun_max, CupertinoIcons.sun_max_fill),
  Place.tasks: (
    CupertinoIcons.check_mark_circled,
    CupertinoIcons.check_mark_circled_solid,
  ),
  Place.projects: (CupertinoIcons.folder, CupertinoIcons.folder_fill),
  Place.time: (CupertinoIcons.clock, CupertinoIcons.clock_fill),
  Place.chats: (CupertinoIcons.chat_bubble, CupertinoIcons.chat_bubble_fill),
  Place.settings: (CupertinoIcons.gear, CupertinoIcons.gear_solid),
};

/// The app: on an iPad the places stand as coloured tiles over the projects and
/// the chats; on an iPhone they are the tabs.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _CupertinoKit();

  final _page = GlobalKey();

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      searchSpot = GlobalKey();

  /// The side list has the chats.
  @override
  bool get beside => !context.isPhone;

  @override
  Widget? get searchAct => context.isPhone
      ? _Plain(
          least: const Size.square(44),
          onPressed: openSearch,
          child: Icon(
            CupertinoIcons.search,
            size: 24,
            semanticLabel: w.searchOrAsk,
          ),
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

  String said(Place place) => [
    w.nameOf(place),
    if (waitingIn(place) > 0) waitingWords(place),
  ].join(w.listSeparator);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) {
        return CupertinoPageScaffold(
          backgroundColor: stintCupertinoGround,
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
      final phone = context.isPhone;
      // Under one key, it keeps what is open as the window changes.
      final page = Semantics(
        key: _page,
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
      );
      return _tour(
        CupertinoPageScaffold(
          backgroundColor: stintCupertinoGround,
          // Each page moves clear of the keyboard itself.
          resizeToAvoidBottomInset: false,
          child: phone
              ? PageWithBar(
                  shown: !opened,
                  bar: RawToasterKeepClear(child: _TabBar(this)),
                  child: page,
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // What was done is said in the middle of the page, not of
                    // the page and the list beside it.
                    StintSide(child: _Side(this)),
                    Expanded(child: page),
                  ],
                ),
        ),
      );
    },
  );

  Widget _tour(Widget child) => RawTour(
    steps: [
      for (final (i, (spot, side)) in [
        (
          needsSpot,
          context.isPhone ? RawPopoverSide.below : RawPopoverSide.end,
        ),
        (timerSpot, RawPopoverSide.below),
        (
          planSpot,
          context.isPhone ? RawPopoverSide.above : RawPopoverSide.start,
        ),
        (searchSpot, RawPopoverSide.below),
      ].indexed)
        RawTourStep(
          target: spot,
          semanticLabel: w.tourSteps[i].$1,
          placement: RawPopoverPlacement(
            side: side,
            gap: 8,
            margin: 16,
            maxWidth: 320,
            preferredExtent: 200,
          ),
          padding: const EdgeInsets.all(4),
          radius: 14,
        ),
    ],
    step: c.tourStep,
    onStepChanged: c.showTourStep,
    barrierBuilder: (context, hole, radius) => RawTourBarrier(
      hole: hole,
      radius: radius,
      color: const Color(0x66000000),
    ),
    cardBuilder: (context, tour) => _TourCard(tour, w.tourSteps[tour.step]),
    child: child,
  );
}

/// An iPhone's tabs.
class _TabBar extends StatelessWidget {
  const _TabBar(this.host);

  final _WorkspaceState host;

  @override
  Widget build(BuildContext context) {
    final w = host.w;
    const places = Place.tabs;
    // The bar says a tab's name alone; what waits there is said with it here.
    return Stack(
      children: [
        ExcludeSemantics(
          child: StintFit(
            names: [for (final place in places) w.nameOf(place)],
            letters: 7,
            // Flutter clips a bar that blurs, and its line with it.
            child: ClipRect(
              child: CupertinoTabBar(
                height:
                    50 + (MediaQuery.textScalerOf(context).scale(13) - 13) * 2,
                // The bar stands under the page and not over it: what shows through
                // it is the page's ground alone. So it is drawn in the color that
                // makes, and a browser has nothing to blur in every frame.
                backgroundColor: Color.alphaBlend(
                  context.ios(CupertinoTheme.of(context).barBackgroundColor),
                  context.ios(stintCupertinoGround),
                ),
                inactiveColor: context.quiet,
                currentIndex: places.indexOf(host.c.place.inBar),
                onTap: (i) => host.go(places[i]),
                items: [
                  for (final place in places)
                    BottomNavigationBarItem(
                      label: w.nameOf(place),
                      icon: _icon(place, _placeIcons[place]!.$1),
                      activeIcon: _icon(place, _placeIcons[place]!.$2),
                    ),
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: Row(
            children: [
              for (final (i, place) in places.indexed)
                Expanded(
                  child: Semantics(
                    container: true,
                    button: true,
                    selected: place == host.c.place.inBar,
                    label:
                        '${host.said(place)}\n'
                        '${CupertinoLocalizations.of(context).tabSemanticsLabel(tabIndex: i + 1, tabCount: places.length)}',
                    onTap: () => host.go(place),
                    child: const SizedBox.expand(),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _icon(Place place, IconData icon) {
    final count = host.waitingIn(place);
    return count == 0
        ? Icon(icon)
        : Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(icon),
              PositionedDirectional(
                top: 0,
                start: 18,
                child: MediaQuery.withNoTextScaling(
                  child: _Count(count, waits: true, size: 17),
                ),
              ),
            ],
          );
  }
}

/// An iPad's side list: a tile for each place with what it counts, then the
/// projects and the chats.
class _Side extends StatelessWidget {
  const _Side(this.host);

  final _WorkspaceState host;

  static double widthOf(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    return (wide ? 300.0 : 236.0) *
        MediaQuery.textScalerOf(context).scale(1).clamp(1, wide ? 1.2 : 1.1);
  }

  /// Whether it leaves the page less room than a small phone has, with the text set
  /// large. What stands at a row's end stands under its words then, as iOS has it.
  static bool crowds(BuildContext context) =>
      largeText(context) &&
      !context.isPhone &&
      MediaQuery.sizeOf(context).width -
              MediaQuery.paddingOf(context).horizontal -
              widthOf(context) <
          375;

  /// What a tile counts.
  String? _counted(Place place) {
    final c = host.c, crew = host.crew, w = host.w;
    return switch (place) {
      Place.today => w.number(crew.needs.length),
      Place.tasks => w.number(c.openTasks.length),
      Place.projects => w.number(c.projects.length),
      Place.time => w.hours(c.totalMinutes(mondayOf(studyToday))),
      Place.chats => w.number(
        crew.chats.fold(0, (sum, talk) => sum + talk.unread),
      ),
      Place.settings => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = host.c, crew = host.crew, w = host.w, kit = context.kit;
    const places = [...Place.tabs, Place.settings];
    Widget head(String name, String add, VoidCallback onAdd) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 20, 0, 2),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(name, style: context.type(20, FontWeight.w700)),
            ),
          ),
          _SignAct(StudioSign.add, add, onAdd, small: true),
        ],
      ),
    );
    return StintGroup(
      child: Container(
        width: widthOf(context) + RawNavigationSafeArea.widthOf(context),
        decoration: BoxDecoration(
          border: BorderDirectional(
            end: BorderSide(color: context.ios(CupertinoColors.separator)),
          ),
        ),
        child: RawNavigationSafeArea(
          child: SafeArea(
            child: ListView(
              primary: false,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Row(
                  spacing: 4,
                  children: [
                    Expanded(
                      child: _SearchKey(
                        key: host.searchSpot,
                        w.searchOrAsk,
                        onPressed: host.openSearch,
                      ),
                    ),
                    Builder(
                      builder: (anchor) => _SignAct(
                        StudioSign.add,
                        w.startNew,
                        () => host.startNew(anchor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < places.length; i += 2)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      spacing: 10,
                      children: [
                        for (final place in places.skip(i).take(2))
                          Expanded(
                            child: _Tile(
                              place,
                              name: w.nameOf(place),
                              said: host.said(place),
                              count: _counted(place),
                              selected:
                                  c.place == place &&
                                  c.openedProject == null &&
                                  c.openedChat == null,
                              onPressed: () => host.go(place),
                            ),
                          ),
                      ],
                    ),
                  ),
                head(w.projects, w.newProject, host.newProject),
                for (final project in c.everyProject)
                  if (c.data.plans[project.id] case final plan?)
                    if (!plan.delivered)
                      _SideRow(
                        leading: _ProjectMark(project.id),
                        title: c.projectName(project.id),
                        selected: c.openedProject == project.id,
                        trailing: switch (crew.needsIn(project.id)) {
                          0 => null,
                          final needs => kit.badge(
                            needs,
                            w.waitingForYou(needs),
                          ),
                        },
                        onPressed: () => host.openRoom(project.id),
                      ),
                head(w.nameOf(Place.chats), w.newChat, host.newChat),
                for (final talk in crew.chats)
                  _SideRow(
                    leading: TalkFace(talk, size: 30),
                    title: crew.titleOf(talk),
                    selected: c.openedChat == talk.id,
                    trailing: talk.unread > 0
                        ? kit.badge(talk.unread, w.unreadCount(talk.unread))
                        : switch (talk.only) {
                            final who? when agentOf(who) != null => switch (crew
                                .stateOf(who)) {
                              RawWorkState.waiting => null,
                              final state => kit.state(
                                state,
                                size: 18,
                                label: w.agentState(state),
                              ),
                            },
                            _ => null,
                          },
                    onPressed: () => host.openTalk(talk.id),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A place as a tile: its sign on its colour, what it counts, and its name. The
/// open one is filled with the colour.
class _Tile extends StatelessWidget {
  const _Tile(
    this.place, {
    required this.name,
    required this.said,
    required this.count,
    required this.selected,
    required this.onPressed,
  });

  final Place place;
  final String name, said;
  final String? count;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final hue = _hues[place]!;
    // White reads on the darker tone of a light colour.
    final fill = context.isDark
        ? hue.darkHighContrastColor
        : hue.highContrastColor;
    final white = RawPalette.readableTone(
      CupertinoColors.white,
      on: [hue.highContrastColor],
      ratio: 3,
    );
    final ground = selected
        ? hue.highContrastColor
        : context.ios(CupertinoColors.secondarySystemGroupedBackground);
    return _Press(
      label: said,
      selected: selected,
      radius: 14,
      onPressed: onPressed,
      builder: (context, pressed) => AnimatedContainer(
        duration: context.still
            ? Duration.zero
            : const Duration(milliseconds: 160),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: pressed && !selected
              ? Color.alphaBlend(
                  context.ios(CupertinoColors.systemFill),
                  ground,
                )
              : ground,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Row(
              spacing: 6,
              children: [
                SizedBox.square(
                  dimension: 30,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? white : context.ios(hue),
                    ),
                    child: Icon(
                      _placeIcons[place]!.$2,
                      size: 17,
                      color: selected ? fill : CupertinoColors.white,
                    ),
                  ),
                ),
                Expanded(
                  child: count == null
                      ? const SizedBox.shrink()
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerEnd,
                          child: Text(
                            count!,
                            style: context
                                .type(22, FontWeight.w700)
                                .copyWith(color: selected ? white : null),
                          ),
                        ),
                ),
              ],
            ),
            StintTitle(
              name,
              style: context
                  .type(15, FontWeight.w600)
                  .copyWith(color: selected ? white : context.quiet),
            ),
          ],
        ),
      ),
    );
  }
}

/// A row of the side list; the open one is filled.
class _SideRow extends StatelessWidget {
  const _SideRow({
    required this.leading,
    required this.title,
    required this.selected,
    required this.onPressed,
    this.trailing,
  });

  final Widget leading;
  final String title;
  final bool selected;
  final Widget? trailing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => StintOpenRow(
    open: selected,
    child: _Press(
      radius: 10,
      selected: selected,
      onPressed: onPressed,
      builder: (context, pressed) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: selected
              ? context.ios(CupertinoColors.systemFill)
              : pressed
              ? context.ios(CupertinoColors.tertiarySystemFill)
              : null,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              spacing: 12,
              children: [
                ExcludeSemantics(child: leading),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type(17),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// One of Stint's pages under its bar. In a wide window it stands in the middle
/// of its room.
///
/// A place's title is large and in the place's colour, in the row of the bar's
/// buttons; the title of a page that was gone into is small and in the middle,
/// after the way back.
class _Page extends StatefulWidget {
  const _Page({
    required this.title,
    this.facts,
    this.date,
    this.mark,
    this.back,
    this.acts = const [],
    this.under,
    this.scroll = true,
    this.footer,
    required this.body,
  });

  final String title;
  final String? facts;

  /// The day, after the [facts].
  final String? date;
  final Widget? mark;
  final VoidCallback? back;
  final List<Widget> acts;

  /// The views of the page, under its title.
  final Widget? under;
  final bool scroll;
  final Widget? footer;
  final Widget body;

  /// How wide a page gets: as wide as it is where the window is as wide as the
  /// pages are drawn for.
  static double widestOf(BuildContext context) => math.min(
    1200,
    WideWindow.widest - _Side.widthOf(context) - 2 * marginOf(context),
  );

  /// What a page leaves free at its sides.
  static double marginOf(BuildContext context) => context.isPhone ? 16 : 24;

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
  Widget build(BuildContext context) {
    final margin = _Page.marginOf(context), phone = context.isPhone;
    final large = widget.back == null;
    // A chat on its own is as wide as its talk, its bar's words too.
    final column = PageColumn.widthOf(context);
    final widest = column == null
        ? _Page.widestOf(context)
        : column - 2 * margin;
    return LayoutBuilder(
      builder: (context, box) {
        final centred = math.max(
          margin,
          ((box.maxWidth - widest) / 2).floorToDouble(),
        );
        // A list that makes room for the task that opens beside it keeps its
        // start, so its rows stay where they were pressed.
        final list = StintPane.of(context) == StintPaneKind.list && !phone;
        final start = list ? _listStart(context, margin) : centred;
        final end = list
            ? math.max(margin, box.maxWidth - start - widest)
            : centred;
        final edges = EdgeInsetsDirectional.only(start: start, end: end);
        return UnderBar(
          builder: (context, under) => ColoredBox(
            color: context.ios(stintCupertinoGround),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: under
                        ? context.ios(CupertinoColors.systemBackground)
                        : null,
                    border: Border(
                      bottom: BorderSide(
                        width: 0,
                        color: under
                            ? context.ios(CupertinoColors.separator)
                            : const Color(0x00000000),
                      ),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (large)
                          Padding(
                            padding: edges,
                            child: _LargeBar(
                              title: widget.title,
                              facts: widget.facts,
                              date: widget.date,
                              mark: widget.mark,
                              acts: widget.acts,
                            ),
                          )
                        else
                          _SmallBar(
                            title: widget.title,
                            facts: widget.facts,
                            back: widget.back!,
                            acts: widget.acts,
                          ),
                        if (widget.under case final views?)
                          Padding(
                            padding: edges.add(
                              const EdgeInsets.only(bottom: 10),
                            ),
                            child: views,
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    child: widget.scroll
                        ? CupertinoScrollbar(
                            controller: scroller,
                            child: SingleChildScrollView(
                              key: context.scrollKey,
                              controller: scroller,
                              child: InsidePage(
                                child: StintRoom(
                                  padding: edges.add(
                                    EdgeInsets.only(
                                      top: 8,
                                      // A field at the foot makes its own room.
                                      bottom: widget.footer != null
                                          ? 32
                                          : 32 +
                                                math.max(
                                                  MediaQuery.paddingOf(context)
                                                      .bottom,
                                                  MediaQuery.viewInsetsOf(
                                                    context,
                                                  ).bottom,
                                                ),
                                    ),
                                  ),
                                  child: widget.body,
                                ),
                              ),
                            ),
                          )
                        : Padding(
                            padding: edges.add(
                              EdgeInsets.only(
                                top: 8,
                                // A footer stands over the keyboard itself.
                                bottom: widget.footer == null
                                    ? MediaQuery.viewInsetsOf(context).bottom
                                    : 0,
                              ),
                            ),
                            child: widget.body,
                          ),
                  ),
                ),
                if (widget.footer case final footer?)
                  Padding(
                    padding: edges.add(
                      EdgeInsets.only(
                        top: 12,
                        bottom:
                            12 +
                            math.max(
                              MediaQuery.paddingOf(context).bottom,
                              MediaQuery.viewInsetsOf(context).bottom,
                            ),
                      ),
                    ),
                    child: footer,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Where the list of tasks begins: in the middle of the window, and closer to
  /// the side list while a task is open.
  static double _listStart(BuildContext context, double margin) {
    double startIn(double window) => math.max(
      margin,
      ((window - _Side.widthOf(context) - _Page.widestOf(context)) / 2)
          .floorToDouble(),
    );
    final window = MediaQuery.sizeOf(context).width;
    final near = startIn(math.min(window, WideWindow.widest));
    // What is left of the room beside the pages, as the task comes.
    final side = WideWindow.sideOf(context);
    final share = side == 0 ? 0.0 : WideWindow.beside(context) / side;
    return near + (startIn(window) - near) * share;
  }
}

/// The bar of a place: its title large, in the row of its buttons.
class _LargeBar extends StatelessWidget {
  const _LargeBar({
    required this.title,
    required this.facts,
    required this.date,
    required this.mark,
    required this.acts,
  });

  final String title;
  final String? facts, date;
  final Widget? mark;
  final List<Widget> acts;

  @override
  Widget build(BuildContext context) {
    final hue = _hues[context.place]!;
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (facts case final facts?)
          DefaultTextStyle.merge(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context
                .type(13, FontWeight.w600)
                .copyWith(color: context.quiet),
            child: LayoutBuilder(
              builder: (context, box) {
                // With large text and on a small phone a day stands
                // alone.
                final all = [facts, ?date].join(context.words.dot);
                final alone =
                    largeText(context) ||
                    widthOfAll(context, [
                          TextSpan(text: all),
                        ], DefaultTextStyle.of(context).style) >
                        box.maxWidth;
                return Text(alone ? date ?? facts : all);
              },
            ),
          ),
        Semantics(
          header: true,
          child: StintTitle(
            title,
            style: context
                .type(28, FontWeight.w700)
                .copyWith(
                  height: 1.2,
                  color: hue == CupertinoColors.systemGrey || mark != null
                      ? null
                      : context.inkOf(hue),
                ),
          ),
        ),
      ],
    );
    // On a phone held sideways large text leaves the buttons no room beside it.
    if (context.isLow && largeText(context)) {
      return OverflowBar(
        alignment: MainAxisAlignment.spaceBetween,
        overflowSpacing: 4,
        children: [
          words,
          Wrap(spacing: 8, runSpacing: 4, children: acts),
        ],
      );
    }
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: context.isPhone ? 64 : 72),
      child: Row(
        spacing: 12,
        children: [
          if (mark != null) ExcludeSemantics(child: mark),
          Expanded(child: words),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: context.isPhone ? 0 : 8,
            children: acts,
          ),
        ],
      ),
    );
  }
}

/// The bar of a page that was gone into.
class _SmallBar extends StatelessWidget {
  const _SmallBar({
    required this.title,
    required this.facts,
    required this.back,
    required this.acts,
  });

  final String title;
  final String? facts;
  final VoidCallback back;
  final List<Widget> acts;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: math.max(48, MediaQuery.textScalerOf(context).scale(44)),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: NavigationToolbar(
        middleSpacing: 8,
        leading: Align(
          widthFactor: 1,
          alignment: AlignmentDirectional.centerStart,
          child: _Plain(
            least: const Size.square(44),
            onPressed: back,
            child: Icon(
              CupertinoIcons.back,
              size: 28,
              semanticLabel: RawWidgetsLocalizations.of(context)
                  .backButtonTooltip,
            ),
          ),
        ),
        middle: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: StintTitle(
                title,
                alignment: Alignment.center,
                style: context.type(17, FontWeight.w600),
              ),
            ),
            if (facts case final facts?)
              Text(
                facts,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type(13).copyWith(color: context.quiet),
              ),
          ],
        ),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: acts),
      ),
    ),
  );
}
