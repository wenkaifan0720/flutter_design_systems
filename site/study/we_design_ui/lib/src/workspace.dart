part of '../stint_we_design.dart';

extension _Look on BuildContext {
  /// The app round the page, as WeUI has it.
  _WorkspaceState get workspace => host as _WorkspaceState;
  WeThemeData get look => WeTheme.of(this);
  WeColors get colors => look.colors;
  WeTextTheme get type => look.textTheme;

  /// Whether the parts have the sizes for a computer.
  bool get isDesktop => look.device == WeDevice.desktop;
}

/// Stint as a small program inside a chat app: white cells from edge to edge,
/// what waits for Maya as notices with their answers at the foot, and under her
/// thumb the one green button of a page. A wider window has the places at its
/// side, and beside an open project or chat the list it came from.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  _WeKit get kit => const _WeKit();

  final _page = GlobalKey();

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      commandSpot = GlobalKey();

  /// Search, over any page.
  void openSearch() {
    if (!maySearch) return;
    showWeCommandPalette(
      context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          WeCommand(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            icon: command.leading,
            onPressed: command.run,
          ),
      ],
    );
  }

  bool get _hasRoom =>
      MediaQuery.sizeOf(context).width >= 800 &&
      // On a phone held sideways large text needs all of it.
      !(context.isLow && largeText(context));

  /// The chats stand beside the one that is open.
  @override
  bool get beside => _hasRoom && c.place == Place.chats;

  /// The list beside the page: the chats, or the projects once one is open.
  Widget? get _list => switch (c.place) {
    Place.chats when _hasRoom => const _Chats(),
    Place.projects when _hasRoom && c.openedProject != null =>
      const _ProjectNames(),
    _ => null,
  };

  // A wider window has it at the foot of the places.
  @override
  Widget? get searchAct => context.isPhone
      ? _Tool(WeIcons.search, label: w.searchOrAsk, onPressed: openSearch)
      : null;

  @override
  List<Widget> get ownDisplay => [
    kit.toggle(
      context,
      label: w.careMode,
      note: w.careModeNote,
      value: c.settings.preset == 'care',
      onChanged: (on) =>
          c.settings.update(() => c.settings.preset = on ? 'care' : 'default'),
    ),
  ];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) return _signedOut();
      const places = Place.tabs;
      final phone = context.isPhone;
      // Under one key, it keeps what is open as the window changes.
      final page = KeyedSubtree(
        key: _page,
        child: Semantics(
          container: true,
          child: StintPane.body(
            centred: true,
            child: switch (c.place) {
              Place.today => today(),
              Place.tasks => _InTheMiddle(
                together: openTask != null,
                child: TasksPlace(host: this),
              ),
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
      final list = _list;
      return WeTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, RawPopoverSide.below),
            (timerSpot, phone ? RawPopoverSide.above : RawPopoverSide.start),
            (planSpot, RawPopoverSide.above),
            (commandSpot, phone ? RawPopoverSide.below : RawPopoverSide.end),
          ].indexed)
            WeTourStep(
              target: spot,
              side: side,
              title: Text(w.tourSteps[i].$1),
              body: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: WeScaffold(
          destinations: [
            for (final place in places)
              WeDestination(
                icon: kit.sign(signOfPlace(place)),
                selectedIcon: WeIcon(_open[place]!),
                label: w.nameOf(place),
                badge: waitingIn(place) > 0 ? w.number(waitingIn(place)) : null,
                badgeLabel: waitingWords(place),
              ),
          ],
          // Settings has its own sign at the foot of the rail.
          selectedIndex: c.place == Place.settings && !phone
              ? -1
              : math.max(0, places.indexOf(c.place.inBar)),
          onDestinationSelected: (i) => go(places[i]),
          showNavigation: !phone || !opened,
          modeForWidth: (width) =>
              width < 600 ? RawNavigationMode.bar : RawNavigationMode.rail,
          header: kit.press(
            context,
            label: '${w.settings}, ${c.personName('maya')}',
            onPressed: () => go(Place.settings),
            child: ExcludeSemantics(child: kit.face(context, 'maya')),
          ),
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              _Tool(
                WeIcons.search,
                key: commandSpot,
                inRail: true,
                label: w.searchOrAsk,
                hint: stintSearchTip(context, w, between: '  '),
                onPressed: openSearch,
              ),
              Builder(
                builder: (anchor) => _Tool(
                  WeIcons.add,
                  inRail: true,
                  label: w.startNew,
                  onPressed: () => startNew(anchor),
                ),
              ),
              Semantics(
                selected: c.place == Place.settings,
                child: _Tool(
                  c.place == Place.settings
                      ? WeIcons.settingFilled
                      : WeIcons.setting,
                  inRail: true,
                  label: w.settings,
                  chosen: c.place == Place.settings,
                  onPressed: () => go(Place.settings),
                ),
              ),
            ],
          ),
          // One row with a list and without, so that the page stays.
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (list != null)
                SizedBox(
                  key: const ValueKey('list'),
                  width:
                      280 *
                      MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4),
                  child: PagePart(child: list),
                ),
              Expanded(
                key: const ValueKey('page'),
                child: _Column(
                  width: list == null ? wePageWidth : _besideList,
                  child: page,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _signedOut() => ColoredBox(
    color: context.colors.page,
    child: Center(
      child: WeStatusView(
        title: Text(w.signedOut),
        message: Text(w.teamName),
        actions: [
          WeButton.primary(
            onPressed: () => c.signIn(true),
            child: Text(w.returnToStudio),
          ),
        ],
      ),
    ),
  );
}

/// A list and what is opened beside it, [together] no wider than one page: the
/// list stays where it stood.
class _InTheMiddle extends StatelessWidget {
  const _InTheMiddle({required this.together, required this.child});

  final bool together;
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.page,
    child: LayoutBuilder(
      builder: (context, box) {
        final beside = math.max(
          0.0,
          ((box.maxWidth - wePageWidth) / 2).floorToDouble() -
              _Page.sideOf(context),
        );
        // Until the list has all of the page again.
        return TweenAnimationBuilder<double>(
          tween: Tween(end: together ? 1 : 0),
          duration: rawReduceMotionOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 320),
          builder: (context, at, child) => Padding(
            padding: EdgeInsets.symmetric(horizontal: at > 0 ? beside : 0),
            child: child,
          ),
          child: child,
        );
      },
    ),
  );
}

const _open = {
  Place.today: WeIcons.homeFilled,
  Place.tasks: WeIcons.checklist,
  Place.projects: WeIcons.folderFilled,
  Place.time: WeIcons.timeFilled,
  Place.chats: WeIcons.commentFilled,
};

/// A list beside the page: its name, what can be begun in it, and its rows.
class _SideList extends StatelessWidget {
  const _SideList({
    required this.title,
    this.onTitle,
    required this.act,
    required this.rows,
  });

  final String title;

  /// Leads back to the whole of it.
  final VoidCallback? onTitle;
  final Widget act;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final name = Text(title, style: context.type.title);
    return StintEdgeSigns(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.card,
          border: BorderDirectional(
            end: BorderSide(color: context.colors.line, width: .5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SafeArea(
              bottom: false,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 60),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: onTitle == null
                              ? Semantics(header: true, child: name)
                              : context.kit.press(
                                  context,
                                  label: title,
                                  onPressed: onTitle!,
                                  child: name,
                                ),
                        ),
                      ),
                      StintEdgeSign(sign: 18, child: act),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: _InList(
                child: ListView(padding: EdgeInsets.zero, children: rows),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The chats, the one that is open marked.
class _Chats extends StatelessWidget {
  const _Chats();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, w = context.words, kit = context.kit;
    final host = context.workspace, open = crew.c.openedChat;
    return _SideList(
      title: w.nameOf(Place.chats),
      act: kit.signButton(context, StudioSign.write, w.newChat, host.newChat),
      rows: [
        for (final talk in crew.chats)
          if (talk.messages.isNotEmpty || talk.id == open)
            kit.row(
              context,
              key: ValueKey(talk.id),
              leading: TalkFace(talk, size: 40),
              title: crew.titleOf(talk),
              titleLines: 1,
              facts: switch (talk.last) {
                final last? => w.text(last.text),
                null => null,
              },
              factLines: 1,
              trailing: talk.unread > 0
                  ? kit.badge(talk.unread, w.unreadCount(talk.unread))
                  : null,
              selected: talk.id == open,
              onPressed: () => host.openTalk(talk.id),
            ),
      ],
    );
  }
}

/// The projects beside the open one.
class _ProjectNames extends StatelessWidget {
  const _ProjectNames();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, kit = context.kit;
    final host = context.workspace;
    return _SideList(
      title: w.projects,
      onTitle: () => c.openProject(null),
      act: kit.signButton(
        context,
        StudioSign.add,
        w.newProject,
        host.newProject,
      ),
      rows: [
        for (final project in c.projects)
          kit.row(
            context,
            key: ValueKey(project.id),
            leading: kit.projectMark(context, project.id),
            title: c.projectName(project.id),
            facts: switch (c.data.plans[project.id]) {
              final plan? => w.stageName(plan.stage),
              // Not read yet.
              null => null,
            },
            factLines: 1,
            trailing: switch (crew.roomOf(project.id).unread) {
              0 => null,
              final unread => kit.badge(unread, w.unreadCount(unread)),
            },
            selected: project.id == c.openedProject,
            onPressed: () => host.openRoom(project.id),
          ),
      ],
    );
  }
}
