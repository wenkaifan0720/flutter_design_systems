part of '../stint_liquid_glass_design.dart';

class _Workspace extends StatefulWidget {
  const _Workspace(this.c, {this.photograph = false, super.key});
  final StintController c;

  /// Whether the chats lie over a photograph.
  final bool photograph;

  @override
  State<_Workspace> createState() => _WorkspaceState();
}

extension _Look on BuildContext {
  /// The app round the page, as Liquid Glass has it.
  _WorkspaceState get workspace => host as _WorkspaceState;
}

/// The app round the pages: on a phone the five places on a bar of glass at the foot, the timer over it.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.c;
  @override
  StudioKit get kit => _GlassKit(desk: GlassSizes.isDesktopOf(context));

  /// The page shown, and a phone's bar: under one key each keeps what it is at as the page round it changes.
  final _pane = GlobalKey(), _foot = GlobalKey();
  final toaster = GlobalKey<GlassToasterState>();

  // What the tour points at on Today.
  final needsSpot = GlobalKey(), timerSpot = GlobalKey(), planSpot = GlobalKey(), commandSpot = GlobalKey();

  /// The questions Maya put off, by their ID. A new one comes to the front again.
  final _later = <String>{};

  @override
  List<Need> get needs => [
    for (final need in crew.needs)
      if (!_later.contains(need.id)) need,
  ];

  int get putOff => crew.needs.length - needs.length;

  void later(Need need) => setState(() => _later.add(need.id));
  void bringBack() => setState(_later.clear);

  /// Whether a wide window shows its sidebar.
  bool sidebarShown = true;
  void showSidebar(bool shown) => setState(() => sidebarShown = shown);

  /// How wide the list of tasks is beside the open one.
  static const _listWide = 478.0;

  /// Whether the list of tasks stands beside the open one in a page [width] wide.
  bool splitsAt(double width) =>
      openTask != null && c.place == Place.tasks && c.arrangement == Arrangement.list && PaneNotices.sideBySideAt(width);

  /// Whether a Mac's window shows what belongs to its page.
  bool inspects = true;
  void inspect() => setState(() => inspects = !inspects);

  /// The page whose inspector is open, if one is.
  final inspected = ValueNotifier<Object?>(null);

  _Frame frameOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    // A Mac without its sidebar keeps its bar; on an iPad the places come back to the top.
    if (width >= 1024) return sidebarShown || GlassSizes.isDesktopOf(context) ? _Frame.side : _Frame.strip;
    return width >= 744 && !largeText(context) ? _Frame.strip : _Frame.foot;
  }

  /// The rooms and the chats are in the sidebar.
  @override
  bool get beside => frameOf(context) == _Frame.side;

  @override
  Widget? get searchAct => _SignKey(CupertinoIcons.search, label: w.searchOrAsk, onPressed: openSearch);

  @override
  List<Widget> get ownDisplay => [
    SettingLine(
      w.glass,
      GlassMenuPicker<String>(
        value: glassStyle.value,
        options: glassStyles.keys.toList(),
        labelOf: w.glassStyleName,
        semanticLabel: w.glass,
        onChanged: (style) => glassStyle.value = style,
      ),
    ),
  ];

  /// Search, over any page.
  Future<void> openSearch() async {
    if (!maySearch) return;
    await showGlassCommandPalette(
      context,
      hintText: w.searchOrAsk,
      emptyText: w.noMatches,
      semanticLabel: w.search,
      commands: [
        for (final command in commands) GlassCommand(label: command.label, icon: command.leading, keywords: command.keywords, section: command.group, onPressed: command.run),
      ],
    );
  }

  /// The place a phone's open task was opened from, where that isn't Tasks, or its settings: they lie over it, and closed, it is there again.
  Place? _from;
  final _over = GlobalKey<NavigatorState>();

  /// What lies under a phone's open task, and the key of that page. Where the task is left for another page, that one is there at once: the one
  /// under the task would be seen between the two.
  (Place, String?, String?)? _under;
  Key _page = UniqueKey();

  Key _underKey() {
    final now = (shown, c.openedChat, c.openedProject);
    if (_lies != null) {
      _under = now;
    } else if (_under case final under?) {
      if (under != now) _page = UniqueKey();
      _under = null;
    }
    return _page;
  }

  /// The place shown, or under what a phone has open over it.
  Place get shown => switch (c.place) {
    Place.tasks when c.draft != null => _from ?? Place.tasks,
    Place.settings when context.isPhone => _from ?? Place.today,
    final place => place,
  };

  /// What a phone has open over the place [shown], but for what its own list opens: a task by its ID, or the settings.
  String? get _lies => c.place == Place.settings ? Place.settings.name : (_from == null ? null : openTask);

  /// Goes to a task and remembers from where.
  Future<void> _into(Future<void> Function() open) async {
    final from = shown;
    await open();
    if (mounted && c.place == Place.tasks && c.draft != null && from != Place.tasks && context.isPhone) setState(() => _from = from);
  }

  @override
  Future<void> open(Task task, {String? from}) => _into(() => super.open(task, from: from));

  /// The sheet a new task is written on, over the place it was begun from.
  Route<void>? _writing;

  bool get _isNew => c.draft?.isNew ?? false;

  @override
  String? get openTask => _isNew ? null : super.openTask;

  @override
  Future<void> create({String? project}) async {
    if (!await mayLeave() || !mounted) return;
    final from = shown;
    cameFrom = project;
    c.newTask(project: project);
    final id = c.draft!.task.id;
    setState(() => _from = from == Place.tasks ? null : from);
    final sheet = _SheetRoute<void>(title: w.newTask, leave: leaveNew, builder: (_) => [TaskPage(host: this, id: id)]);
    _writing = sheet;
    await Navigator.of(context, rootNavigator: true).push(sheet);
    // Gone by itself, untouched.
    if (mounted && _isNew && c.draft?.task.id == id) leaveTask();
  }

  /// Leaves a new task; one that says something asks first.
  Future<void> leaveNew() async {
    if (await mayLeave() && mounted) leaveTask();
  }

  /// Saved from Search, a new task is made and its sheet goes, as by the sheet's tick.
  @override
  void save() {
    final task = c.draft?.task;
    if (task == null || !_isNew) return super.save();
    if (!c.createTask()) return;
    kit.notice(context, w.taskCreated(w.text(task.title)));
    leaveTask();
  }

  /// The sheet goes with the new task, however that was kept or left.
  void _follow() {
    final sheet = _writing;
    if (sheet == null || _isNew) return;
    _writing = null;
    if (sheet.isCurrent) {
      sheet.navigator!.pop();
    } else if (sheet.isActive) {
      sheet.navigator!.removeRoute(sheet);
    }
  }

  @override
  void initState() {
    super.initState();
    c.addListener(_follow);
  }

  @override
  void leaveTask() {
    final from = _from, chat = c.openedChat, project = c.openedProject;
    _from = null;
    super.leaveTask();
    if (from == null || c.place == from) return;
    c.navigate(from);
    // With what was open there.
    if (from == Place.chats && chat != null) c.openChat(chat);
    if (from == Place.projects && project != null) c.openProject(project);
  }

  @override
  Future<void> go(Place place, {bool anew = false}) async {
    final from = shown;
    await super.go(place, anew: anew);
    if (!mounted || c.draft != null) return;
    final opened = place == Place.settings && c.place == place && context.isPhone;
    if (opened && from == place) return;
    setState(() => _from = opened ? from : null);
  }

  /// Leaves what a phone has open over the place [shown].
  void _close() {
    if (c.place != Place.settings) return leaveTask();
    final to = shown;
    _from = null;
    c.navigate(to);
  }

  @override
  void dispose() {
    c.removeListener(_follow);
    inspected.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([crew, glassStyle]),
    builder: (context, _) {
      if (!c.signedIn) return _signedOut();
      final wide = MediaQuery.sizeOf(context).width >= 1024;
      return GlassTour(
        index: c.place == Place.today ? c.tourStep : null,
        onChanged: c.showTourStep,
        steps: [
          for (final (i, spot) in [needsSpot, timerSpot, planSpot, commandSpot].indexed)
            GlassTourStep(target: spot, title: w.tourSteps[i].$1, message: w.tourSteps[i].$2),
        ],
        child: ColoredBox(
          color: _Ink.ground.at(context),
          // Its notices stand over what floats at the page's foot: the places, or a talk's field.
          child: GlassToaster(
            key: toaster,
            padding: EdgeInsets.fromLTRB(16, 16, 16, _noticesOver(context)),
            child: wide ? _Window(page: _pages(context)) : _pages(context),
          ),
        ),
      );
    },
  );

  /// How far over the foot of the page a notice stands, clear of what floats there.
  double _noticesOver(BuildContext context) {
    final desk = GlassSizes.isDesktopOf(context);
    if (!opened) {
      return switch (frameOf(context)) {
        _Frame.foot => _Foot.roomOf(context) - MediaQuery.paddingOf(context).bottom + 8,
        _Frame.strip => _Pill.room + 8,
        _Frame.side => 24,
      };
    }
    // A talk has its field there, and what one can ask over it; a task's comments have theirs, but on a Mac.
    if (openTask != null) return c.taskView == TaskView.comments && !desk ? 80 : 24;
    return c.place == Place.settings ? 24 : (desk ? 94 : 110);
  }

  /// The page shown, and over it what stays as pages change: the places along the top, the timer.
  Widget _pages(BuildContext context) {
    final frame = frameOf(context), top = GlassNavigationBar.topOf(context), still = rawReduceMotionOf(context);
    final under = context.isPhone ? _underKey() : null;
    final page = KeyedSubtree(
      key: _pane,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: StintPane.body(
          policy: GlassTraversalPolicy(),
          centred: true,
          child: !context.isPhone
              ? _place(_isNew ? shown : c.place)
              : PlaceThatOpens(
                  host: this,
                  navigator: _over,
                  opened: () => _lies,
                  close: _close,
                  // A chat or a project opened from another place comes in over that place's page.
                  list: () => PageTurn(key: under, child: _place(shown)),
                  page: (id, back) => id == Place.settings.name ? SettingsPage(told: told, back: back) : StintPane.detail(child: TaskPage(host: this, id: id)),
                ),
        ),
      ),
    );
    if (frame == _Frame.foot) return page;
    // An opened page hides the places and the timer along with them.
    final shows = frame == _Frame.side || !opened || c.place == Place.settings;
    Widget stays(Widget child) => IgnorePointer(
      ignoring: !shows,
      child: ExcludeSemantics(
        excluding: !shows,
        child: ExcludeFocus(
          excluding: !shows,
          child: AnimatedOpacity(opacity: shows ? 1 : 0, duration: still ? Duration.zero : const Duration(milliseconds: 200), child: child),
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        page,
        if (frame == _Frame.strip) Positioned(top: top + 10, left: 0, right: 0, child: Center(child: stays(const _Strip()))),
        if (frame == _Frame.strip)
          Positioned(left: 0, right: 0, bottom: _Pill._gap, child: Center(child: stays(_Pill(key: timerSpot, inBar: false))))
        else
          // In the middle of the bar; over the open task where the list stands beside it.
          Positioned.fill(
            top: top + (GlassSizes.isDesktopOf(context) ? 14 : 10),
            child: LayoutBuilder(
              builder: (context, box) => ValueListenableBuilder(
                valueListenable: inspected,
                builder: (context, side, child) {
                  // Over what one reads: beside an inspector the rest of the page is that.
                  final wide = _Pill.wideIn(context), splits = splitsAt(box.maxWidth);
                  return TweenAnimationBuilder(
                    tween: _PlaceTween(
                      end: splits
                          ? (start: _listWide + 16, wide: math.min(wide, math.max(160.0, box.maxWidth - _listWide - 142)))
                          : (start: (box.maxWidth - (side == null ? 0 : _Sided.wide) - wide) / 2, wide: wide),
                    ),
                    duration: still ? Duration.zero : const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    builder: (context, place, _) => Stack(
                      children: [
                        PositionedDirectional(
                          start: place.start,
                          top: 0,
                          child: _Pill(key: timerSpot, inBar: true, wide: place.wide),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _place(Place place) => switch (place) {
    Place.today => today(),
    Place.tasks => TasksPlace(host: this),
    Place.projects => roomsPlace(this, overview: overview),
    // It is built like Today, and a page of its own: the bar at a phone's foot stands on one page and says its place.
    Place.time => KeyedSubtree(key: const ValueKey(Place.time), child: time()),
    Place.settings => SettingsPage(told: told),
    _ when widget.photograph => _OverPhotograph(child: chatsPlace(this)),
    _ => chatsPlace(this),
  };

  Widget _signedOut() => ColoredBox(
    color: _Ink.ground.at(context),
    child: Center(
      child: GlassEmptyState(
        icon: const Icon(CupertinoIcons.person_crop_circle),
        title: Text(w.signedOut),
        description: Text(w.teamName),
        actions: [GlassEmptyStateAction(label: w.returnToStudio, onPressed: () => c.signIn(true))],
      ),
    ),
  );
}
