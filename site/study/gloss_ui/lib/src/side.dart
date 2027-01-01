part of '../stint_gloss.dart';

/// A place in the toolbar or a phone's bar: its sign on a round key, in the gel
/// while it is open, its name under that, and a red bead for what waits there.
class _PlaceKey extends StatelessWidget {
  const _PlaceKey(
    this.sign,
    this.name, {
    required this.states,
    this.waits = 0,
    this.phone = false,
    this.most = _mostGrown,
  });

  /// The glass when null.
  final StudioSign? sign;
  final String name;
  final Set<WidgetState> states;
  final int waits;
  final bool phone;

  /// How much larger large type makes its word at the most.
  final double most;

  static const _round = 36.0, _mostGrown = 1.3;

  static TextStyle _word(GlossThemeData t, {required bool open}) => _set(
    t.textTheme.caption.copyWith(
      height: 16 / 13,
      letterSpacing: 0,
      color: open ? t.colors.jadeText : t.colors.text,
    ),
    open ? FontWeight.w600 : FontWeight.w500,
  );

  /// How wide the key [name] is, its sign or its word.
  static double widthOf(
    BuildContext context,
    String name, [
    double most = _mostGrown,
  ]) => math.max(
    _round,
    (TextPainter.computeWidth(
              text: TextSpan(
                text: name,
                style: _word(context.glossTheme, open: true),
              ),
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: most),
            ) +
            1)
        .ceilToDouble(),
  );

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme, c = t.colors;
    final open = states.contains(WidgetState.selected);
    final face = open
        ? GlossSurfaceDecoration.gel(c, radius: t.roundEnd(18))
        : GlossSurfaceDecoration.pearl(c, radius: t.roundEnd(18));
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: most,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              SizedBox.square(
                dimension: _round,
                child: AnimatedGlossSurface(
                  decoration: _lit(
                    c,
                    face,
                    // A phone's bar has no answer to a pointer that only rests.
                    phone ? states.difference({WidgetState.hovered}) : states,
                  ),
                  child: Icon(
                    sign == null ? LucideIcons.search : _signs[sign],
                    size: 19,
                  ),
                ),
              ),
              if (waits > 0)
                PositionedDirectional(top: -4, end: -9, child: _Bead(waits)),
            ],
          ),
          StintTitle(
            name,
            alignment: Alignment.center,
            style: _word(t, open: open),
          ),
        ],
      ),
    );
  }
}

/// The places along a phone's foot.
class _PhoneBar extends StatelessWidget {
  const _PhoneBar({required this.keys});

  final List<Widget> keys;

  @override
  Widget build(BuildContext context) => GlossBar(
    edge: AxisDirection.up,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 5, 4, 5),
        child: SizedBox(
          height: 60,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final key in keys) Expanded(child: key)],
          ),
        ),
      ),
    ),
  );
}

/// The toolbar over the whole window: the app's name at its start, the search in
/// the middle of the window, and at its end the places on round keys, what begins
/// something new a little apart from them.
class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.beside});

  /// Whether the source list stands under it, with the projects and the chats.
  final bool beside;

  /// What it leaves free at both ends, to the name and to the last key.
  static const _edge = 22.0;
  static const _apart = 18.0;

  /// The name is no larger than this in large type.
  static const _mostGrown = 1.4;

  @override
  Widget build(BuildContext context) {
    final host = context.device, c = context.crew.c, w = c.words;
    final t = context.glossTheme;
    final places = beside
        ? const [Place.today, Place.tasks, Place.time]
        : [...Place.tabs, Place.settings];
    final last = w.startNew;
    // A key's slot is wider than its sign or its word.
    double keysEnd(_KeyRoom room) => math.max(
      0,
      _edge -
          (_ToolKey.widthOf(context, last, room) -
                  _PlaceKey.widthOf(context, last, room.most)) /
              2,
    );
    double keysWidth(_KeyRoom room, {required bool search}) =>
        [
          for (final place in places) w.nameOf(place),
          if (search) w.searchOrAsk,
          last,
        ].fold(
          _apart + keysEnd(room),
          (sum, name) => sum + _ToolKey.widthOf(context, name, room),
        );
    final nameWidth =
        _edge +
        TextPainter.computeWidth(
          text: TextSpan(text: 'Stint', style: t.textTheme.headline),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context)
              .clamp(maxScaleFactor: _mostGrown),
        ).ceilToDouble();
    final name = MediaQuery.withClampedTextScaling(
      maxScaleFactor: _mostGrown,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: _edge),
        child: StintTitle('Stint', style: t.textTheme.headline),
      ),
    );
    Widget keys(_KeyRoom room, {required bool search}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final place in places)
          () {
            final waits = host.waitingIn(place);
            return _ToolKey(
              sign: signOfPlace(place),
              name: w.nameOf(place),
              open: c.place == place,
              waits: waits,
              spoken: waits > 0 ? host.waitingWords(place) : null,
              room: room,
              onPressed: () => host.go(place),
            );
          }(),
        const SizedBox(width: _apart),
        if (search)
          KeyedSubtree(
            key: host.commandSpot,
            child: _ToolKey(
              sign: null,
              name: w.searchOrAsk,
              room: room,
              onPressed: host.openSearch,
            ),
          ),
        Builder(
          builder: (anchor) => _ToolKey(
            sign: StudioSign.add,
            name: last,
            room: room,
            onPressed: () => host.startNew(anchor),
          ),
        ),
        SizedBox(width: keysEnd(room)),
      ],
    );
    return GlossBar(
      child: SafeArea(
        bottom: false,
        child: StintGroup(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: LayoutBuilder(
              builder: (context, box) {
                // As wide as the keys let it be in the middle of the window; where
                // its words have no room it is a key among them.
                final room =
                    box.maxWidth -
                    2 * (keysWidth(_ToolKey.ample, search: false) + 20);
                final search = math.min(400 * _grown(context), room);
                if (search < _SearchKey.leastWidth(context)) {
                  // In a narrow window the keys stand closer together; where
                  // that isn't enough Stint's name makes room, and at last
                  // their words grow less with large type.
                  final (least: _, :free, :most) = _ToolKey.ample;
                  final (named, keyRoom) =
                      [
                        for (final named in [true, false]) ...[
                          for (final least in [68.0, 60.0, 54.0, 48.0])
                            (named, (least: least, free: free, most: most)),
                          (named, (least: 44.0, free: 4.0, most: most)),
                        ],
                        for (final most in [1.15, 1.0])
                          (false, (least: 44.0, free: 4.0, most: most)),
                      ].firstWhere(
                        (it) =>
                            keysWidth(it.$2, search: true) <=
                            box.maxWidth - (it.$1 ? nameWidth + 12 : 0),
                        orElse: () =>
                            (false, (least: 44.0, free: 4.0, most: 1.0)),
                      );
                  return Row(
                    children: [
                      Expanded(child: named ? name : const SizedBox()),
                      keys(keyRoom, search: true),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: name),
                    SizedBox(
                      key: host.commandSpot,
                      width: search,
                      child: const _SearchKey(),
                    ),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: keys(_ToolKey.ample, search: false),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// What a key takes of the bar at the least, what it leaves free beside its word,
/// and how much larger large type makes that at the most.
typedef _KeyRoom = ({double least, double free, double most});

class _ToolKey extends StatelessWidget {
  const _ToolKey({
    required this.sign,
    required this.name,
    this.open,
    this.waits = 0,
    this.spoken,
    required this.room,
    required this.onPressed,
  });

  /// The room of a key in a bar with room for all of them.
  static const _KeyRoom ample = (
    least: 68,
    free: 6,
    most: _PlaceKey._mostGrown,
  );

  /// How wide the place of the key [name] is in [room].
  static double widthOf(BuildContext context, String name, _KeyRoom room) =>
      math.max(
        room.least,
        _PlaceKey.widthOf(context, name, room.most) + 2 * room.free,
      );

  /// The glass when null.
  final StudioSign? sign;
  final String name;

  /// Whether its place is open; null where it is no place.
  final bool? open;
  final int waits;
  final String? spoken;
  final _KeyRoom room;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    selected: open ?? false,
    semanticSelected: (open ?? false) ? true : null,
    excludeSemantics: true,
    semanticLabel: open == null
        ? spoken ?? name
        : [name, ?spoken].join(context.words.listSeparator),
    builder: (context, states, _) => SizedBox(
      width: widthOf(context, name, room),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: room.free),
        child: _PlaceKey(
          sign,
          name,
          states: states,
          waits: waits,
          most: room.most,
        ),
      ),
    ),
  );
}

/// The field that opens Search, a pill in the middle of the toolbar.
class _SearchKey extends StatelessWidget {
  const _SearchKey();

  // Its glass and what it leaves free.
  static const _taken = 13 + 19 + 8 + 13.0;

  static TextStyle _hint(GlossThemeData t) =>
      t.textTheme.body.copyWith(color: t.colors.textSecondary);

  /// The least it takes to say its words.
  static double leastWidth(BuildContext context) =>
      _taken +
      widestOf(
        context,
        [context.words.searchOrAsk],
        _hint(context.glossTheme),
        least: 0,
      );

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme, w = context.words;
    final keys = stintShortcut(context, LogicalKeyboardKey.keyK);
    final hint = _hint(t);
    final both =
        leastWidth(context) + 8 + widestOf(context, [keys], hint, least: 0);
    return RawButton(
      onPressed: context.device.openSearch,
      semanticLabel: '${w.searchOrAsk}${w.dot}$keys',
      excludeSemantics: true,
      builder: (context, states, _) => LayoutBuilder(
        builder: (context, box) => AnimatedGlossSurface(
          decoration: _lit(
            t.colors,
            GlossSurfaceDecoration.well(t.colors, radius: t.corner(20)),
            states,
          ),
          // As high as the field that finds a task, on the page under it.
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
              child: Row(
                spacing: 8,
                children: [
                  Icon(
                    LucideIcons.search,
                    size: 19,
                    color: t.colors.textSecondary,
                  ),
                  Expanded(
                    child: Text(
                      w.searchOrAsk,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: hint,
                    ),
                  ),
                  if (box.maxWidth >= both)
                    Text(keys, textDirection: TextDirection.ltr, style: hint),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How much wider what holds words beside a page is with larger text.
double _grown(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.5);

/// The source list beside every page of a wide window: the projects, the chats,
/// and at its foot the task that runs.
class _SourceList extends StatelessWidget {
  const _SourceList();

  static double widthIn(BuildContext context) => 244 * _grown(context);

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.device;
    final t = context.glossTheme, colors = t.colors;
    Widget heading(String text, String add, VoidCallback act) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 2, 2),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                text,
                style: t.textTheme.caption.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ),
          _SignAct(icon: LucideIcons.plus, label: add, act: act),
        ],
      ),
    );
    return Container(
      width: widthIn(context),
      decoration: BoxDecoration(
        color: Color.lerp(colors.page, colors.barBottom, .7),
        border: BorderDirectional(end: BorderSide(color: colors.barEdge)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  heading(w.projects, w.newProject, host.newProject),
                  for (final project in c.projects)
                    _Source(
                      c.projectName(project.id),
                      sign: _projectSigns[project.id] ?? LucideIcons.folder,
                      selected:
                          c.place == Place.projects &&
                          c.openedProject == project.id,
                      count: crew.roomOf(project.id).unread,
                      onPressed: () => host.openRoom(project.id),
                    ),
                  _Source(
                    w.allProjects,
                    sign: LucideIcons.folders,
                    selected:
                        c.place == Place.projects && c.openedProject == null,
                    onPressed: () => host.go(Place.projects),
                  ),
                  heading(w.nameOf(Place.chats), w.newChat, host.newChat),
                  GlossAnimatedRows<Talk>(
                    items: crew.chats,
                    keyOf: (talk) => talk.id,
                    itemBuilder: (context, talk) {
                      final agent = switch (talk.only) {
                        final who? => agentOf(who),
                        null => null,
                      };
                      return _Source(
                        agent?.name ?? crew.titleOf(talk),
                        sign: agent == null
                            ? talk.only == null
                                  ? LucideIcons.usersRound
                                  : LucideIcons.userRound
                            : _agentSigns[agent.id]!,
                        selected:
                            c.place == Place.chats && c.openedChat == talk.id,
                        count: talk.unread,
                        state: agent == null ? null : crew.stateOf(agent.id),
                        onPressed: () => host.openTalk(talk.id),
                      );
                    },
                  ),
                  if (c.place == Place.chats &&
                      (c.openedChat == null || c.openedChat == 'new'))
                    _Source(
                      w.newChat,
                      sign: LucideIcons.squarePen,
                      selected: true,
                      onPressed: host.newChat,
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                // Today has the large one.
                if (c.place != Place.today) const _RunningTask(small: true),
                _Source(
                  c.personName('maya'),
                  spoken: [
                    w.settings,
                    c.personName('maya'),
                  ].join(w.listSeparator),
                  sign: LucideIcons.slidersHorizontal,
                  selected: c.place == Place.settings,
                  onPressed: () => host.go(Place.settings),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A line of the source list: its sign, its name, and what is new there. The one
/// that is open lies on a stripe of gel.
class _Source extends StatelessWidget {
  const _Source(
    this.label, {
    required this.sign,
    required this.selected,
    required this.onPressed,
    this.count = 0,
    this.state,
    this.spoken,
  });

  final String label;
  final IconData sign;
  final bool selected;
  final VoidCallback onPressed;
  final int count;

  /// What an agent is at.
  final RawWorkState? state;
  final String? spoken;

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme, c = t.colors, w = context.words;
    final marked = switch (state) {
      RawWorkState.working ||
      RawWorkState.needsYou ||
      RawWorkState.paused => true,
      _ => false,
    };
    return StintOpenRow(
      open: selected,
      child: RawButton(
        onPressed: onPressed,
        selected: selected,
        semanticSelected: selected ? true : null,
        excludeSemantics: true,
        semanticLabel: [
          spoken ?? label,
          if (count > 0) w.unreadCount(count),
          if (marked) w.agentState(state!),
        ].join(w.listSeparator),
        builder: (context, states, _) {
          final line = ConstrainedBox(
            constraints: BoxConstraints(minHeight: t.density.height(34)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              child: Row(
                spacing: 10,
                children: [
                  Icon(sign, size: 17, color: selected ? c.onJade : c.jadeText),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _name(t)
                          .copyWith(color: selected ? c.onJade : null),
                    ),
                  ),
                  if (marked)
                    selected
                        ? Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: c.page,
                              shape: BoxShape.circle,
                            ),
                            child: GlossWorkMark(
                              state: state!,
                              size: 14,
                              semanticLabel: '',
                            ),
                          )
                        : GlossWorkMark(
                            state: state!,
                            size: 16,
                            semanticLabel: '',
                          ),
                  if (count > 0) _Bead(count, on: selected ? c.jadeText : null),
                ],
              ),
            ),
          );
          return selected
              ? AnimatedGlossSurface(
                  decoration: _lit(
                    c,
                    GlossSurfaceDecoration.gel(
                      c,
                      radius: context.glossTheme.corner(9),
                    ).copyWith(lift: .15),
                    states,
                  ),
                  child: line,
                )
              : _RowFace(states, radius: 9, child: line);
        },
      ),
    );
  }
}
