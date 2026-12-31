part of '../stint_material_expressive.dart';

extension _Look on BuildContext {
  ExpressiveColorScheme get colors => expressiveTheme.colors;
  ExpressiveTextTheme get type => expressiveTheme.type;
  bool get still => rawReduceMotionOf(this);
}

/// The app on the window's tinted ground: the rail lies on it, and each page is a
/// large round sheet over it. On a phone a page is the whole screen.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _ExpressiveKit();

  final _page = GlobalKey();

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      searchSpot = GlobalKey();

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
      ? ExpressiveIconButton(
          const ExpressiveIcon(ExpressiveSymbols.search),
          tooltip: w.searchOrAsk,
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
    Place.today: ExpressiveSymbols.today,
    Place.tasks: ExpressiveSymbols.taskAlt,
    Place.projects: ExpressiveSymbols.folder,
    Place.time: ExpressiveSymbols.schedule,
    Place.chats: ExpressiveSymbols.chatBubble,
    Place.settings: ExpressiveSymbols.settings,
  };

  ExpressiveNavItem _item(Place place) {
    final count = waitingIn(place);
    return ExpressiveNavItem(
      ExpressiveIcon(_icons[place]!),
      Text(
        w.nameOf(place),
        semanticsLabel: [
          w.nameOf(place),
          if (count > 0) waitingWords(place),
        ].join(w.listSeparator),
      ),
      selectedIcon: ExpressiveIcon(_icons[place]!, selected: true),
      badge: count == 0
          ? null
          : ExcludeSemantics(child: ExpressiveBadge.count(count)),
    );
  }

  /// What this place begins, as the one round button of a phone. Today begins
  /// anything: its button opens into all of it.
  Widget? get _begin {
    if (opened || c.state != DataState.ready) return null;
    Widget button(String label, VoidCallback act, [IconData? icon]) =>
        ExpressiveFloatingActionButton(
          icon: ExpressiveIcon(icon ?? ExpressiveSymbols.add),
          tooltip: label,
          semanticLabel: label,
          onPressed: act,
        );
    return switch (c.place) {
      Place.tasks => button(w.newTask, create),
      Place.projects => button(w.newProject, newProject),
      Place.time => button(w.addEntry, addTime),
      Place.chats => button(w.newChat, newChat, ExpressiveSymbols.edit),
      Place.today => ExpressiveFabMenu(
        icon: const ExpressiveIcon(ExpressiveSymbols.add),
        semanticLabel: w.startNew,
        padded: false,
        overlayItems: true,
        scrim: true,
        items: [
          for (final one in beginnings)
            ExpressiveFabMenuItem(
              icon: kit.sign(one.sign),
              label: Text(one.short),
              onPressed: (_) => one.act(),
            ),
        ],
      ),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) {
        return ColoredBox(
          color: context.colors.surface,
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
      return _tour(
        ColoredBox(
          color: context.colors.surfaceContainer,
          child: phone ? _phone(page) : _window(page),
        ),
      );
    },
  );

  Widget _phone(Widget page) => Column(
    children: [
      Expanded(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (opened)
              page
            else
              MediaQuery.removePadding(
                context: context,
                removeBottom: true,
                child: page,
              ),
            if (_begin case final begin?)
              // What was done is said over the button and the bar.
              PositionedDirectional(
                end: 16,
                bottom: 16,
                child: RawToasterKeepClear(child: begin),
              ),
          ],
        ),
      ),
      if (!opened)
        RawToasterKeepClear(
          child: ExpressiveNavigationBar(
            selectedIndex: Place.tabs.indexOf(c.place.inBar),
            onDestinationSelected: (i) => go(Place.tabs[i]),
            destinations: [for (final place in Place.tabs) _item(place)],
          ),
        ),
    ],
  );

  Widget _window(Widget page) {
    const places = [...Place.tabs, Place.settings];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // What was done is said in the middle of the page, not of the page and
        // the rail beside it.
        StintSide(
          child: SafeArea(
            right: false,
            // Its names keep their lines beside the pages' large text.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: ExpressiveNavigationRail(
                style: ExpressiveComponentThemeData(
                  backgroundColor: WidgetStatePropertyAll(
                    context.colors.surfaceContainer,
                  ),
                ),
                selectedIndex: places.indexOf(c.place),
                onDestinationSelected: (i) => go(places[i]),
                header: SizedBox(
                  width: _Sheet.rail,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      Builder(
                        builder: (anchor) => ExpressiveFloatingActionButton(
                          icon: const ExpressiveIcon(ExpressiveSymbols.add),
                          lowered: true,
                          tooltip: w.startNew,
                          semanticLabel: w.startNew,
                          onPressed: () => startNew(anchor),
                        ),
                      ),
                      KeyedSubtree(
                        key: searchSpot,
                        child: ExpressiveIconButton(
                          const ExpressiveIcon(ExpressiveSymbols.search),
                          tooltip: stintSearchTip(context, w),
                          semanticLabel: w.searchOrAsk,
                          onPressed: openSearch,
                        ),
                      ),
                    ],
                  ),
                ),
                destinations: [for (final place in places) _item(place)],
              ),
            ),
          ),
        ),
        Expanded(child: page),
      ],
    );
  }

  Widget _tour(Widget child) => ExpressiveTour(
    steps: [
      for (final (i, (spot, side)) in [
        (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
        (timerSpot, beside ? RawPopoverSide.start : RawPopoverSide.below),
        (planSpot, beside ? RawPopoverSide.start : RawPopoverSide.above),
        (
          searchSpot,
          context.isPhone ? RawPopoverSide.below : RawPopoverSide.end,
        ),
      ].indexed)
        ExpressiveTourStep(
          target: spot,
          side: side,
          title: w.tourSteps[i].$1,
          description: Text(w.tourSteps[i].$2),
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

/// A round sheet on the window's ground.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.child});

  final Widget child;

  /// The ground that shows round a sheet.
  static const edge = 12.0;
  static const rail = ExpressiveChromeMetrics.railWidth;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(0, edge, edge, edge),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: ColoredBox(color: context.colors.surface, child: child),
    ),
  );
}

/// The list one chooses from on a sheet of its own, beside what was chosen.
class _Panes extends StatelessWidget {
  const _Panes({required this.list, required this.page});

  final Widget list, page;

  static double widthOf(BuildContext context) =>
      316 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3);

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        width: widthOf(context),
        child: _Sheet(
          child: StintPane.list(side: 0, child: PagePart(child: list)),
        ),
      ),
      Expanded(
        child: StintPane.detail(child: PagePart(child: page)),
      ),
    ],
  );
}

/// A list pane: its name, what it begins, and its rows.
class _ListPane extends StatelessWidget {
  const _ListPane({
    required this.title,
    required this.add,
    required this.onAdd,
    required this.children,
  });

  final String title, add;
  final VoidCallback onAdd;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsetsDirectional.only(start: 24, end: 12),
        child: SizedBox(
          height: _Page.barHeight,
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: StintTitle(
                    title,
                    style: context.type.headlineSmallEmphasized,
                  ),
                ),
              ),
              ExpressiveIconButton.filledTonal(
                const ExpressiveIcon(ExpressiveSymbols.add),
                tooltip: add,
                onPressed: onAdd,
              ),
            ],
          ),
        ),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          children: [_Rows(children)],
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
      add: w.newChat,
      onAdd: context.host.newChat,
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
                        size: 20,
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
      add: w.newProject,
      onAdd: context.host.newProject,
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
            width: 36,
            child: ExpressiveIcon(ExpressiveSymbols.gridView),
          ),
          title: w.allProjects,
          onPressed: () => context.host.go(Place.projects),
        ),
      ],
    );
  }
}

/// One of Stint's pages: its name in the largest type of the page, in the row of
/// its buttons. In a wide window the page stands in the middle of its sheet.
class _Page extends StatefulWidget {
  const _Page({
    required this.title,
    this.facts,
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
  final Widget? mark;
  final VoidCallback? back;
  final List<Widget> acts;

  /// The views of the page, under its title.
  final Widget? under;
  final bool scroll;
  final Widget? footer;
  final Widget body;

  static const barHeight = 84.0;

  /// What a page leaves free at its sides.
  static double marginOf(BuildContext context) => context.isPhone ? 16 : 32;

  /// How wide a page gets: as wide as it is where the window is as wide as the
  /// pages are drawn for.
  static double widestOf(BuildContext context) => math.min(
    1200,
    WideWindow.widest -
        _Sheet.rail -
        _Sheet.edge -
        (context.findAncestorWidgetOfExactType<_Panes>() == null
            ? 0
            : _Panes.widthOf(context)) -
        2 * marginOf(context),
  );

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
    final phone = context.isPhone;
    return phone
        ? ColoredBox(
            color: context.colors.surface,
            child: LayoutBuilder(builder: _layOut),
          )
        : _Sheet(child: LayoutBuilder(builder: _layOut));
  }

  Widget _layOut(BuildContext context, BoxConstraints box) {
    final margin = _Page.marginOf(context), phone = context.isPhone;
    // A chat on its own is as wide as its talk, its bar's words too.
    final column = PageColumn.widthOf(context);
    final widest = column == null
        ? _Page.widestOf(context)
        : column - 2 * margin;
    final colors = context.colors;
    final centred = math.max(
      margin,
      ((box.maxWidth - widest) / 2).floorToDouble(),
    );
    // A list that makes room for the task that opens beside it keeps its start,
    // so its rows stay where they were pressed.
    final list = StintPane.of(context) == StintPaneKind.list && !phone;
    final start = list ? _listStart(context, margin) : centred;
    final end = list
        ? math.max(margin, box.maxWidth - start - widest)
        : centred;
    final edges = EdgeInsetsDirectional.only(start: start, end: end);
    final media = MediaQuery.of(context);
    final foot = math.max(media.padding.bottom, media.viewInsets.bottom);
    return UnderBar(
      builder: (context, under) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedContainer(
            duration: context.still
                ? Duration.zero
                : const Duration(milliseconds: 200),
            color: under ? colors.surfaceContainer : colors.surface,
            child: SafeArea(
              bottom: false,
              left: false,
              right: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: widget.back == null
                        ? edges
                        : EdgeInsetsDirectional.only(
                            start: start - 12,
                            end: end,
                          ),
                    child: _Head(
                      title: widget.title,
                      facts: widget.facts,
                      mark: widget.mark,
                      back: widget.back,
                      acts: _acts,
                    ),
                  ),
                  if (widget.under case final views?)
                    Padding(
                      padding: edges.add(const EdgeInsets.only(bottom: 12)),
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
                  ? SingleChildScrollView(
                      key: context.scrollKey,
                      controller: scroller,
                      child: InsidePage(
                        child: StintRoom(
                          padding: edges.add(
                            EdgeInsets.only(
                              top: 8,
                              // Clear of the round button over a phone's page.
                              // A field at the foot makes its own room.
                              bottom:
                                  (phone && widget.back == null ? 96 : 32) +
                                  (widget.footer == null ? foot : 0),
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

  /// What the page begins has a name in a wide window, and floats over the
  /// places of a phone.
  List<Widget> get _acts {
    final kit = context.kit, phone = context.isPhone;
    return [
      for (final act in widget.acts)
        if (act is! _SignAct || !act.begins)
          act
        else if (!phone)
          kit.button(
            context,
            act.label,
            act.onPressed,
            sign: kit.sign(act.sign),
          )
        else if (widget.back != null)
          act,
    ];
  }

  /// Where the list of tasks begins: in the middle of the sheet, and closer to
  /// its edge while a task is open.
  static double _listStart(BuildContext context, double margin) {
    double startIn(double window) => math.max(
      margin,
      ((window - _Sheet.rail - _Sheet.edge - _Page.widestOf(context)) / 2)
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

/// The name of a page and its buttons.
class _Head extends StatelessWidget {
  const _Head({
    required this.title,
    required this.facts,
    required this.mark,
    required this.back,
    required this.acts,
  });

  final String title;
  final String? facts;
  final Widget? mark;
  final VoidCallback? back;
  final List<Widget> acts;

  @override
  Widget build(BuildContext context) {
    final phone = context.isPhone, type = context.type;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: phone ? 68 : _Page.barHeight),
      child: Row(
        children: [
          if (back case final back?)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 4),
              child: ExpressiveIconButton(
                const ExpressiveIcon(ExpressiveSymbols.arrowBack),
                tooltip: context.words.back,
                onPressed: back,
              ),
            ),
          if (mark case final mark?)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: ExcludeSemantics(child: mark),
            ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: StintTitle(
                    title,
                    style: back != null || mark != null
                        ? type.titleLargeEmphasized
                        : phone
                        ? type.headlineMediumEmphasized
                        : type.headlineLargeEmphasized,
                  ),
                ),
                if (facts case final facts?)
                  Text(
                    facts,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.kit.text(context).quiet,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: phone ? 0 : 8,
            children: acts,
          ),
        ],
      ),
    );
  }
}
