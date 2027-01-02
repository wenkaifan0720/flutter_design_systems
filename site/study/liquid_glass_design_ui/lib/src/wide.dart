part of '../stint_liquid_glass_design.dart';

/// Where the places are: on a bar at the foot of a phone and of a window hardly wider, along the top of an iPad, in the sidebar of a wide
/// window.
enum _Frame {
  foot(44),
  strip(64),
  side(64);

  const _Frame(this.barHigh);

  /// How high the bar over a page is, under what the system has there.
  final double barHigh;
}

/// The columns of a wide window: everything there is to open at its start, and the page beside it, which has its true width.
class _Window extends StatelessWidget {
  const _Window({required this.page});

  final Widget page;

  @override
  Widget build(BuildContext context) {
    final host = context.workspace, w = context.words;
    return GlassSplitView.tabs(
      columns: host.sidebarShown
          ? GlassSplitColumns.all
          : GlassSplitColumns.detailOnly,
      onColumnsChanged: (columns) =>
          host.showSidebar(columns != GlassSplitColumns.detailOnly),
      showSidebarLabel: w.showSidebar,
      hideSidebarLabel: w.hideSidebar,
      sidebar: const _Sidebar(),
      detail: Builder(
        builder: (context) {
          final media = MediaQuery.of(context), safe = media.padding;
          return Padding(
            padding: EdgeInsets.only(left: safe.left, right: safe.right),
            child: MediaQuery(
              data: media.copyWith(padding: safe.copyWith(left: 0, right: 0)),
              child: _Beside(
                start: Directionality.of(context) == TextDirection.rtl
                    ? safe.right
                    : safe.left,
                child: page,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Everything there is to open, as Reminders lists its lists: the places, the projects and the chats, each with what is new in it.
class _Sidebar extends StatelessWidget {
  const _Sidebar();

  static const _signs = {
    Place.today: CupertinoIcons.sun_max,
    Place.tasks: CupertinoIcons.checkmark_circle,
    Place.time: CupertinoIcons.clock,
  };

  @override
  Widget build(BuildContext context) {
    final crew = context.crew,
        c = crew.c,
        w = c.words,
        host = context.workspace;
    GlassSidebarItem<String> item(
      String value,
      String name,
      Widget icon, {
      int count = 0,
      String? counted,
    }) => GlassSidebarItem(
      value: value,
      icon: icon,
      label: Text(name),
      badge: count == 0 ? null : Text(w.number(count)),
      semanticLabel: count == 0 || counted == null
          ? null
          : [name, counted].join(w.listSeparator),
    );
    // A name keeps its words whole in the largest text.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: GlassSidebar<String>.tabs(
        semanticLabel: w.workspace,
        value: switch (host.shown) {
          Place.projects =>
            c.openedProject == null ? 'projects' : 'project:${c.openedProject}',
          Place.chats =>
            c.openedChat == null || c.openedChat == 'new'
                ? 'chats'
                : 'chat:${c.openedChat}',
          Place.settings => null,
          final place => place.name,
        },
        onChanged: (value) => switch (value.split(':')) {
          ['project', final id] => host.openRoom(id),
          ['chat', final id] => host.openTalk(id),
          ['chats'] => host.newChat(),
          [final place, ...] => host.go(Place.values.byName(place)),
          _ => null,
        },
        buttons: [
          GlassMenu(
            semanticLabel: w.more,
            items: [
              GlassMenuItem(
                label: w.settings,
                icon: const Icon(CupertinoIcons.gear),
                onPressed: () => host.go(Place.settings),
              ),
              GlassMenuItem(
                label: w.takeTour,
                icon: const Icon(_questionSign),
                onPressed: host.takeTour,
              ),
            ],
            child: const Icon(CupertinoIcons.ellipsis),
          ),
        ],
        sections: [
          GlassSidebarSection(
            items: [
              for (final MapEntry(key: place, value: sign) in _signs.entries)
                item(
                  place.name,
                  w.nameOf(place),
                  Icon(sign),
                  count: host.waitingIn(place),
                  counted: host.waitingWords(place),
                ),
            ],
          ),
          GlassSidebarSection(
            title: Text(w.projects),
            items: [
              for (final project in c.projects)
                item(
                  'project:${project.id}',
                  c.projectName(project.id),
                  _sign(context, project.id),
                  count: crew.roomOf(project.id).unread,
                  counted: w.unreadCount(crew.roomOf(project.id).unread),
                ),
              item(
                'projects',
                w.allProjects,
                const Icon(CupertinoIcons.folder),
              ),
            ],
          ),
          GlassSidebarSection(
            title: Text(w.nameOf(Place.chats)),
            items: [
              for (final talk in crew.chats)
                item(
                  'chat:${talk.id}',
                  crew.titleOf(talk),
                  TalkFace(talk, size: 20),
                  count: talk.unread,
                  counted: w.unreadCount(talk.unread),
                ),
              item(
                'chats',
                w.newChat,
                const Icon(CupertinoIcons.square_pencil),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sign(BuildContext context, String project) {
    final (sign, hue) = _projectSign(context, project);
    return _Disc(sign, hue.at(context), size: 20);
  }
}

/// The places along the top of an iPad.
class _Strip extends StatelessWidget {
  const _Strip();

  @override
  Widget build(BuildContext context) {
    final host = context.workspace, w = context.words;
    context.crew;
    return GlassTabBar.strip(
      semanticLabel: w.workspace,
      index: math.max(0, Place.tabs.indexOf(host.shown.inBar)),
      onChanged: (i) => host.go(Place.tabs[i]),
      onChosenAgain: () => host.go(host.shown.inBar),
      onShowSidebar: MediaQuery.sizeOf(context).width >= 1024
          ? () => host.showSidebar(true)
          : null,
      showSidebarLabel: w.showSidebar,
      tabs: [
        for (final place in Place.tabs)
          GlassTab(
            label: w.nameOf(place),
            // The strip shows the count alone.
            icon: GlassBadge(count: host.waitingIn(place), semanticLabel: host.waitingWords(place), child: const SizedBox.shrink()),
          ),
      ],
    );
  }
}

/// The timer on glass of its own, over an iPad's page at its foot.
class _Pill extends StatelessWidget {
  const _Pill({super.key});

  static const _high = 48.0, _gap = 20.0;

  /// The room it takes at a page's foot.
  static const room = _high + _gap;

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 400,
    height: _high,
    child: Glass(shape: GlassShape.capsule(), child: _Playing()),
  );
}

/// The timer at the top of a wide window's page, on a card.
class _TimerCard extends StatelessWidget {
  const _TimerCard({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: GlassCard(
      shadow: false,
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: GlassDevice.of(context) == GlassDevice.desktop ? 44 : 56,
        child: const _Playing(),
      ),
    ),
  );
}

/// A page and, on a Mac, what belongs to it in an inspector at the window's end, as a mail or a note has one. A key of the page's bar takes it
/// away and brings it back.
class _Sided extends StatefulWidget {
  const _Sided({
    required this.side,
    required this.title,
    this.act,
    required this.page,
  });

  final Widget? side;

  /// What the inspector is called, and what can be done with it: both stand in the line of the page's bar.
  final String title;
  final _SignKey? act;
  final Widget page;

  /// The room its sign takes at the window's end, and a gap before it.
  static const sign = _barSide + _barSign + 12;

  /// Whether the page at [context] has an inspector.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_HasSide>()?.has ?? false;

  /// Whether there is room for one beside a page [room] wide.
  static bool fits(BuildContext context, double room) =>
      GlassDevice.of(context) == GlassDevice.desktop && room >= 960 && !largeText(context);

  @override
  State<_Sided> createState() => _SidedState();
}

class _SidedState extends State<_Sided> {
  final _page = GlobalKey();

  /// What it showed last: a page whose other views say nothing of it keeps it.
  Widget? _last;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final fits = _Sided.fits(context, box.maxWidth);
      _last = fits ? widget.side ?? _last : null;
      final page = _HasSide(
        has: _last != null,
        child: KeyedSubtree(key: _page, child: widget.page),
      );
      final open = _last != null && context.workspace.inspects;
      if (context.isPhone) return page;
      return Stack(
        fit: StackFit.expand,
        children: [
          GlassInspector(
            open: open,
            onOpenChanged: (_) => context.workspace.inspect(),
            semanticLabel: widget.title,
            inspector: StintPane.side(
              child: _Inspected(widget.title, _last ?? const SizedBox.shrink()),
            ),
            child: page,
          ),
          // In one place whether it is open or shut, as the sidebar's at the other end.
          if (_last != null)
            PositionedDirectional(
              top: 0,
              end: 0,
              width: 180,
              child: StintPane.side(
                child: _InBar(
                  child: GlassNavigationBar(
                    scrollEdge: false,
                    trailing: [
                      GlassButtonGroup(
                        items: [
                          if (widget.act case final act? when open)
                            act.item(context),
                          _SignKey(
                            _inspectorSign,
                            label: widget.title,
                            onPressed: context.workspace.inspect,
                          ).item(context),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _HasSide extends InheritedWidget {
  const _HasSide({required this.has, required super.child});

  final bool has;

  @override
  bool updateShouldNotify(_HasSide old) => has != old.has;
}

/// What lies in the inspector, under its name, which stands in the line of the page's bar.
class _Inspected extends StatelessWidget {
  const _Inspected(this.title, this.side);

  final String title;
  final Widget side;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        // A project's facts bring a card's room over them.
        height:
            GlassNavigationBar.topOf(context) +
            _barHigh -
            (side is RoomFacts ? 16 : 0),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: 24,
            end: _Sided.sign + _barSign,
            top: GlassNavigationBar.topOf(context),
          ),
          child: OverflowBox(
            alignment: AlignmentDirectional.topStart,
            minHeight: _barHigh,
            maxHeight: _barHigh,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    height: 22 / 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
          child: _Width(sides: EdgeInsets.zero, child: side),
        ),
      ),
    ],
  );
}

/// Two parts of a page, beside each other where there is room.
class _Columns extends StatelessWidget {
  const _Columns({required this.first, required this.second});

  final Widget first, second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth >= 860 && !largeText(context)
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 24,
            children: [
              // Each is gone through, and heard, whole.
              for (final (part, flex) in [(first, 3), (second, 2)])
                Expanded(
                  flex: flex,
                  child: Semantics(
                    container: true,
                    explicitChildNodes: true,
                    child: StintGroup(child: part),
                  ),
                ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [first, second],
          ),
  );
}
