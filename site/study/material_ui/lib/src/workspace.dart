part of '../stint_material.dart';

extension _Look on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get type => Theme.of(this).textTheme;
  bool get still => rawReduceMotionOf(this);
}

/// The app in three steps of one colour: the rail, the list one chooses from,
/// and what was chosen, each a tone lighter than the one before it.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _MaterialKit();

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
      ? IconButton(
          tooltip: w.searchOrAsk,
          onPressed: openSearch,
          icon: const Icon(Icons.search),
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

  static const railWidth = 88.0;

  static const _icons = {
    Place.today: (Icons.today_outlined, Icons.today),
    Place.tasks: (Icons.check_circle_outline, Icons.check_circle),
    Place.projects: (Icons.folder_outlined, Icons.folder),
    Place.time: (Icons.schedule, Icons.watch_later),
    Place.chats: (Icons.chat_bubble_outline, Icons.chat_bubble),
    Place.settings: (Icons.settings_outlined, Icons.settings),
  };

  Widget _icon(Place place, {required bool chosen}) {
    final (rest, filled) = _icons[place]!;
    final count = waitingIn(place);
    final icon = Icon(chosen ? filled : rest);
    return count == 0
        ? icon
        : ExcludeSemantics(
            // As large as the bar's own names may get.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Badge(label: Text(w.number(count)), child: icon),
            ),
          );
  }

  String _said(Place place) => [
    w.nameOf(place),
    if (waitingIn(place) > 0) waitingWords(place),
  ].join(w.listSeparator);

  /// What this place begins, as the one round button of a phone.
  Widget? get _begin {
    if (opened || c.state != DataState.ready) return null;
    final (label, act) = switch (c.place) {
      Place.tasks => (w.newTask, create),
      Place.projects => (w.newProject, newProject),
      Place.time => (w.addEntry, addTime),
      Place.chats => (w.newChat, newChat),
      _ => (w.startNew, null),
    };
    return Builder(
      builder: (anchor) => FloatingActionButton(
        tooltip: label,
        onPressed: act ?? () => startNew(anchor),
        child: Icon(c.place == Place.chats ? Icons.edit_outlined : Icons.add),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) {
        return Scaffold(
          body: Center(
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
      final places = phone ? Place.tabs : const [...Place.tabs, Place.settings];
      // Under one key, it keeps what is open as the window changes.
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
        phone
            ? PageWithBar(
                shown: !opened,
                clearsKeyboard: true,
                bar: NavigationBar(
                  selectedIndex: places.indexOf(c.place.inBar),
                  onDestinationSelected: (i) => go(places[i]),
                  destinations: [
                    for (final (i, place) in places.indexed)
                      Semantics(
                        container: true,
                        label:
                            '${_said(place)}\n'
                            '${MaterialLocalizations.of(context).tabLabel(tabIndex: i + 1, tabCount: places.length)}',
                        role: SemanticsRole.tab,
                        selected: place == c.place.inBar,
                        onTap: () => go(place),
                        excludeSemantics: true,
                        child: NavigationDestination(
                          icon: _icon(place, chosen: false),
                          selectedIcon: _icon(place, chosen: true),
                          label: w.nameOf(place),
                        ),
                      ),
                  ],
                ),
                child: Builder(
                  builder: (context) => Scaffold(
                    floatingActionButton: _begin,
                    floatingActionButtonLocation: _AboveBar(
                      PageWithBar.overOf(context),
                    ),
                    // It has its place at once, and grows there.
                    floatingActionButtonAnimator:
                        FloatingActionButtonAnimator.noAnimation,
                    body: page,
                  ),
                ),
              )
            : Scaffold(
                body: Row(
                  children: [
                    StintSide(
                      child: SafeArea(right: false, child: _rail(places)),
                    ),
                    Expanded(child: page),
                  ],
                ),
              ),
      );
    },
  );

  Widget _rail(List<Place> places) => NavigationRail(
    backgroundColor: context.colors.surfaceContainer,
    scrollable: true,
    labelType: NavigationRailLabelType.all,
    minWidth: railWidth,
    selectedIndex: places.indexOf(c.place),
    onDestinationSelected: (i) => go(places[i]),
    leading: Column(
      spacing: 8,
      children: [
        const SizedBox(height: 4),
        Builder(
          builder: (anchor) => FloatingActionButton(
            elevation: 0,
            tooltip: w.startNew,
            onPressed: () => startNew(anchor),
            child: const Icon(Icons.add),
          ),
        ),
        IconButton(
          key: searchSpot,
          tooltip: stintSearchTip(context, w),
          onPressed: openSearch,
          icon: const Icon(Icons.search),
        ),
      ],
    ),
    destinations: [
      for (final place in places)
        NavigationRailDestination(
          icon: _icon(place, chosen: false),
          selectedIcon: _icon(place, chosen: true),
          label: Text(w.nameOf(place), semanticsLabel: _said(place)),
        ),
    ],
  );

  Widget _tour(Widget child) => RawTour(
    steps: [
      for (final (i, (spot, side)) in [
        (needsSpot, beside ? RawPopoverSide.start : RawPopoverSide.below),
        (timerSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
        (planSpot, beside ? RawPopoverSide.end : RawPopoverSide.above),
        (
          searchSpot,
          context.isPhone ? RawPopoverSide.below : RawPopoverSide.end,
        ),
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
          radius: 16,
        ),
    ],
    step: c.tourStep,
    onStepChanged: c.showTourStep,
    barrierBuilder: (context, hole, radius) => RawTourBarrier(
      hole: hole,
      radius: radius,
      color: context.colors.scrim.withValues(alpha: .5),
    ),
    cardBuilder: (context, tour) => _TourCard(tour, w.tourSteps[tour.step]),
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

/// The list one chooses from, a tone darker than what was chosen beside it.
class _Panes extends StatelessWidget {
  const _Panes({required this.list, required this.page});

  final Widget list, page;

  static double widthOf(BuildContext context) =>
      320 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3);

  /// How wide a page gets beside the list: as wide as it is where the window is
  /// as wide as the pages are drawn for. Null where there is no list beside it.
  static double? widestOf(BuildContext context) =>
      context.findAncestorWidgetOfExactType<_Panes>() == null
      ? null
      : WideWindow.widest -
            _WorkspaceState.railWidth -
            widthOf(context) -
            2 * _Page.marginOf(context);

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        width: widthOf(context),
        child: ColoredBox(
          color: context.colors.surfaceContainerLow,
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
        padding: const EdgeInsetsDirectional.only(start: 28, end: 12),
        child: SizedBox(
          height: _Page.barHeight,
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: StintTitle(title, style: context.type.titleLarge),
                ),
              ),
              IconButton(
                tooltip: add,
                onPressed: onAdd,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
      ),
      Expanded(
        // The rows are ink on the pane.
        child: Material(
          type: MaterialType.transparency,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            children: children,
          ),
        ),
      ),
    ],
  );
}

/// A row of a list pane; the open one is filled.
class _PaneRow extends StatelessWidget {
  const _PaneRow({
    required this.leading,
    required this.title,
    required this.facts,
    required this.selected,
    required this.onPressed,
    this.trailing,
  });

  final Widget leading;
  final String title;
  final String? facts;
  final bool selected;
  final Widget? trailing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListTile(
      shape: const StadiumBorder(),
      contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 0, 20, 0),
      selected: selected,
      selectedTileColor: colors.secondaryContainer,
      selectedColor: colors.onSecondaryContainer,
      leading: leading,
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: facts == null
          ? null
          : Text(facts!, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: trailing,
      onTap: onPressed,
    );
  }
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
          _PaneRow(
            leading: TalkFace(talk),
            title: crew.titleOf(talk),
            facts: switch (talk.last) {
              null => null,
              Message(who: 'maya', :final text) => w.said(w.you, w.text(text)),
              Message(:final text) => w.text(text),
            }?.replaceAll('\n', ' '),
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
            _PaneRow(
              leading: kit.projectMark(context, project.id),
              title: c.projectName(project.id),
              facts: w.stageName(plan.stage),
              selected: c.openedProject == project.id,
              trailing: switch (crew.needsIn(project.id)) {
                0 => null,
                final needs => kit.badge(needs, w.waitingForYou(needs)),
              },
              onPressed: () => context.host.openRoom(project.id),
            ),
        const Divider(indent: 16, endIndent: 16),
        _PaneRow(
          leading: const Icon(Icons.grid_view),
          title: w.allProjects,
          facts: null,
          selected: false,
          onPressed: () => context.host.go(Place.projects),
        ),
      ],
    );
  }
}

/// One of Stint's pages on a scaffold of its own. In a wide window it stands in
/// the middle of its room, the words of its bar with it.
class _Page extends StatelessWidget {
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

  static const barHeight = 72.0, widest = 1200.0;

  /// What a page leaves free at its sides.
  static double marginOf(BuildContext context) => context.isPhone ? 16 : 24;

  @override
  Widget build(BuildContext context) {
    final margin = marginOf(context), phone = context.isPhone;
    final colors = context.colors;
    final acts = [
      for (final act in this.acts)
        if (act is! _SignAct || !act.begins)
          act
        else if (!phone)
          context.kit.button(
            context,
            act.label,
            act.onPressed,
            sign: context.kit.sign(act.sign),
          )
        // What a phone's page begins floats over it.
        else if (back != null)
          act,
    ];
    return LayoutBuilder(
      builder: (context, box) {
        // A chat on its own is as wide as its talk, its bar's words too.
        final column = PageColumn.widthOf(context);
        final most = column == null
            ? math.min(widest, _Panes.widestOf(context) ?? widest)
            : column - 2 * margin;
        final centred = math.max(
          margin,
          ((box.maxWidth - most) / 2).floorToDouble(),
        );
        // A list that makes room for the task that opens beside it keeps its
        // start, so its rows stay where they were pressed.
        final list = StintPane.of(context) == StintPaneKind.list && !phone;
        final start = list ? _listStart(context, margin) : centred;
        final end = list
            ? math.max(margin, box.maxWidth - start - widest)
            : centred;
        return UnderBar(
          builder: (context, isUnder) => Scaffold(
            backgroundColor: colors.surface,
            appBar: AppBar(
              backgroundColor: colors.surface,
              // The bar itself hears only after a frame that the page is under it.
              elevation: isUnder ? 3 : 0,
              automaticallyImplyLeading: false,
              toolbarHeight: math.max(
                phone ? 64 : barHeight,
                MediaQuery.textScalerOf(context).scale(phone ? 48 : 52),
              ),
              centerTitle: false,
              // The page's edge is the title's own room: as spacing it would go off
              // the title's end, too.
              titleSpacing: back == null ? 0 : 4,
              leadingWidth: 56 + start - margin,
              leading: back == null
                  ? null
                  : Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: start - margin,
                      ),
                      child: BackButton(onPressed: back),
                    ),
              title: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: back == null ? start : 0,
                  end: 8,
                ),
                child: _title(context),
              ),
              actionsPadding: EdgeInsetsDirectional.only(end: phone ? 4 : end),
              actions: [
                for (final (i, act) in acts.indexed)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: i == 0 || phone ? 0 : 8,
                    ),
                    child: act,
                  ),
              ],
              bottom: under == null
                  ? null
                  : PreferredSize(
                      preferredSize: const Size.fromHeight(kTextTabBarHeight),
                      child: Container(
                        alignment: AlignmentDirectional.bottomStart,
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: colors.outlineVariant),
                          ),
                        ),
                        child: Padding(
                          padding: phone
                              ? EdgeInsets.zero
                              : EdgeInsetsDirectional.only(
                                  start: start - 16,
                                  end: end - 16,
                                ),
                          child: under,
                        ),
                      ),
                    ),
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: scroll
                      ? StandsAtItsEnd(
                          child: SingleChildScrollView(
                            key: context.scrollKey,
                            child: InsidePage(
                              child: StintRoom(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                  start,
                                  under == null ? 8 : 20,
                                  end,
                                  (phone ? 96 : 32) +
                                      MediaQuery.paddingOf(context).bottom,
                                ),
                                child: body,
                              ),
                            ),
                          ),
                        )
                      : Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            start,
                            8,
                            end,
                            0,
                          ),
                          child: body,
                        ),
                ),
                if (footer case final footer?)
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        start,
                        12,
                        end,
                        12,
                      ),
                      child: footer,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Where the list of tasks begins: in the middle of the window, and closer to
  /// the rail while a task is open.
  static double _listStart(BuildContext context, double margin) {
    double startIn(double window) => math.max(
      margin,
      ((window - _WorkspaceState.railWidth - widest) / 2).floorToDouble(),
    );
    final window = MediaQuery.sizeOf(context).width;
    final near = startIn(math.min(window, WideWindow.widest));
    // What is left of the room beside the pages, as the task comes.
    final side = WideWindow.sideOf(context);
    final share = side == 0 ? 0.0 : WideWindow.beside(context) / side;
    return near + (startIn(window) - near) * share;
  }

  Widget _title(BuildContext context) {
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: StintTitle(title, style: context.type.titleLarge),
        ),
        if (facts case final facts?)
          Text(
            facts,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
      ],
    );
    return mark == null
        ? words
        : Row(
            spacing: 12,
            children: [
              ExcludeSemantics(child: mark),
              Expanded(child: words),
            ],
          );
  }
}

/// Where the round button of a phone stands: above the bar, also while that is on
/// its way.
class _AboveBar extends FloatingActionButtonLocation {
  const _AboveBar(this.over);

  final double over;

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) =>
      FloatingActionButtonLocation.endFloat.getOffset(scaffoldGeometry) -
      Offset(0, over);

  @override
  bool operator ==(Object other) => other is _AboveBar && other.over == over;

  @override
  int get hashCode => over.hashCode;
}
