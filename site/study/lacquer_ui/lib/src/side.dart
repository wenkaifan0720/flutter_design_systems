part of '../stint_lacquer.dart';

/// A place in a phone's bar or a narrow window's rail: its sign on the red plaque
/// while it is open, and a letter on it while something waits there.
class _PlaceKey extends StatelessWidget {
  const _PlaceKey(this.place, {required this.states, this.named = true});

  final Place place;
  final Set<WidgetState> states;

  /// Whether its name stands under the sign.
  final bool named;

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme, c = t.colors;
    final open = states.contains(WidgetState.selected);
    final waits = context.host.waitingIn(place);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 4,
        children: [
          SizedBox(
            width: named ? 58 : 52,
            height: named ? 32 : 44,
            child: _Plaque(
              // A bar has no answer to a pointer that only rests on it.
              named ? states.difference({WidgetState.hovered}) : states,
              on: open,
              builder: (context, ink) => Stack(
                clipBehavior: Clip.none,
                children: [
                  Center(
                    child: context.kit.sign(
                      signOfPlace(place),
                      size: 21,
                      color: ink,
                    ),
                  ),
                  if (waits > 0)
                    PositionedDirectional(
                      top: named ? -2 : 2,
                      end: named ? -7 : -4,
                      child: _Letter(waits),
                    ),
                ],
              ),
            ),
          ),
          if (named)
            StintTitle(
              context.words.nameOf(place),
              alignment: Alignment.center,
              style: t.textTheme.secondary.copyWith(
                fontSize: 12,
                height: 15 / 12,
                fontWeight: FontWeight.w500,
                color: open ? c.accent : c.text,
              ),
            ),
        ],
      ),
    );
  }
}

/// The places along a phone's foot, or down a narrow window's side.
class _PlaceKeys extends StatelessWidget {
  const _PlaceKeys({required this.keys, required this.rail});

  final List<Widget> keys;
  final bool rail;

  static const railWidth = 80.0;

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme;
    final line = BorderSide(color: t.colors.metal.withValues(alpha: .5));
    return rail
        ? Container(
            width: railWidth + RawNavigationSafeArea.widthOf(context),
            decoration: BoxDecoration(
              color: t.placesGround,
              border: BorderDirectional(end: line),
            ),
            child: RawNavigationSafeArea(
              child: SafeArea(
                child: SingleChildScrollView(
                  primary: false,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      for (final key in keys)
                        SizedBox(
                          height: 52,
                          width: double.infinity,
                          child: key,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          )
        : DecoratedBox(
            decoration: BoxDecoration(
              color: t.placesGround,
              border: Border(top: line),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
                child: SizedBox(
                  height: 56,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [for (final key in keys) Expanded(child: key)],
                  ),
                ),
              ),
            ),
          );
  }
}

/// The rack behind the desk, beside every page of a wide window: the places, a
/// hole for each project and each chat with the letters that wait in it, and at
/// the foot the clock with the task that runs.
class _Rack extends StatelessWidget {
  const _Rack();

  static double widthIn(BuildContext context) =>
      272 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.35);

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.desk;
    final t = context.lacquerTheme, needs = crew.needs.length;
    Widget heading(String text, String add, VoidCallback act) => Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                upperCaseFor(text, Localizations.maybeLocaleOf(context)),
                semanticsLabel: text,
                style: t.textTheme.label.copyWith(color: t.colors.accent),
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
        color: t.placesGround,
        border: BorderDirectional(
          end: BorderSide(color: t.colors.metal.withValues(alpha: .5)),
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Cornice(
              padding: const EdgeInsetsDirectional.only(start: 16, end: 11),
              children: [
                Expanded(
                  child: StintTitle(
                    'Stint',
                    style: t.textTheme.display.copyWith(
                      fontSize: 27,
                      height: 34 / 27,
                    ),
                  ),
                ),
                Builder(
                  builder: (anchor) => context.kit.signButton(
                    context,
                    StudioSign.add,
                    w.startNew,
                    () => host.startNew(anchor),
                  ),
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    KeyedSubtree(
                      key: host.commandSpot,
                      child: const _SearchKey(),
                    ),
                    const SizedBox(height: 10),
                    for (final place in const [
                      Place.today,
                      Place.tasks,
                      Place.time,
                    ])
                      _SidePlace(
                        place,
                        waits: place == Place.today ? needs : 0,
                      ),
                    heading(w.projects, w.newProject, host.newProject),
                    _Holes([
                      for (final project in c.projects)
                        _Hole(
                          c.projectName(project.id),
                          selected:
                              c.place == Place.projects &&
                              c.openedProject == project.id,
                          count: crew.roomOf(project.id).unread,
                          onPressed: () => host.openRoom(project.id),
                        ),
                      _Hole(
                        w.allProjects,
                        selected:
                            c.place == Place.projects &&
                            c.openedProject == null,
                        onPressed: () => host.go(Place.projects),
                      ),
                    ]),
                    heading(w.nameOf(Place.chats), w.newChat, host.newChat),
                    _Holes([
                      for (final talk in host.rack)
                        () {
                          final agent = switch (talk.only) {
                            final who? => agentOf(who),
                            null => null,
                          };
                          return _Hole(
                            agent?.name ?? crew.titleOf(talk),
                            key: ValueKey(talk.id),
                            selected:
                                c.place == Place.chats &&
                                c.openedChat == talk.id,
                            count: talk.unread,
                            state: agent == null
                                ? null
                                : crew.stateOf(agent.id),
                            onPressed: () => host.openTalk(talk.id),
                          );
                        }(),
                      if (c.place == Place.chats &&
                          (c.openedChat == null || c.openedChat == 'new'))
                        _Hole(
                          w.newChat,
                          selected: true,
                          onPressed: host.newChat,
                        ),
                    ]),
                  ],
                ),
              ),
            ),
            const _Seam(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: _Account(open: c.place == Place.settings),
            ),
          ],
        ),
      ),
    );
  }
}

/// One of the three places Maya works in, on the red plaque while it is open.
class _SidePlace extends StatelessWidget {
  const _SidePlace(this.place, {required this.waits});

  final Place place;
  final int waits;

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme, w = context.words, host = context.desk;
    final open = host.c.place == place;
    return RawButton(
      onPressed: () => host.go(place),
      selected: open,
      semanticSelected: open ? true : null,
      excludeSemantics: true,
      semanticLabel: [
        w.nameOf(place),
        if (waits > 0) w.questionCount(waits),
      ].join(w.listSeparator),
      builder: (context, states, _) => _Plaque(
        states,
        on: open,
        builder: (context, ink) => ConstrainedBox(
          constraints: BoxConstraints(minHeight: t.density.height(40)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              spacing: 12,
              children: [
                context.kit.sign(signOfPlace(place), size: 19, color: ink),
                Expanded(
                  child: Text(
                    w.nameOf(place),
                    style: _name(t).copyWith(color: ink),
                  ),
                ),
                if (waits > 0) _Letter(waits),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What opens Search: a field to look at, a key to press.
class _SearchKey extends StatelessWidget {
  const _SearchKey();

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme, w = context.words;
    final keys = stintShortcut(context, LogicalKeyboardKey.keyK);
    return RawButton(
      onPressed: context.desk.openSearch,
      semanticLabel: '${w.searchOrAsk}${w.dot}$keys',
      excludeSemantics: true,
      builder: (context, states, _) => DecoratedBox(
        decoration: BoxDecoration(
          color: t.colors.sunk,
          border: Border.all(color: t.colors.lineStrong),
        ),
        child: _RowFace(
          states,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: t.metrics.controlHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                spacing: 12,
                children: [
                  Icon(LucideIcons.search, size: 18, color: t.colors.accent),
                  Expanded(
                    child: Text(
                      w.searchOrAsk,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _name(t),
                    ),
                  ),
                  Text(
                    keys,
                    textDirection: TextDirection.ltr,
                    style: t.textTheme.secondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pigeon-holes in a brass frame, two beside each other; one where large text
/// needs the room.
class _Holes extends StatelessWidget {
  const _Holes(this.holes);

  final List<Widget> holes;

  @override
  Widget build(BuildContext context) {
    final c = context.lacquerTheme.colors;
    final across = largeText(context) ? 1 : 2;
    final wall = c.metal.withValues(alpha: .6);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(border: Border.all(color: wall)),
      child: Column(
        children: [
          for (var i = 0; i < holes.length; i += across) ...[
            if (i > 0)
              SizedBox(
                height: 1,
                width: double.infinity,
                child: ColoredBox(color: wall),
              ),
            SizedBox(
              height: _Hole.heightIn(context),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = i; j < i + across; j++) ...[
                    if (j > i)
                      SizedBox(width: 1, child: ColoredBox(color: wall)),
                    Expanded(
                      child: j < holes.length
                          ? holes[j]
                          : const _Depth(child: SizedBox.expand()),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The dark of a hole: its ceiling throws a shade into it.
class _Depth extends StatelessWidget {
  const _Depth({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.lacquerTheme.colors;
    final dark = c.brightness == Brightness.dark;
    final shade = dark ? const Color(0xFF000000) : c.metalDark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RawLinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, .32, 1],
          colors: [
            Color.lerp(c.sunk, shade, dark ? .6 : .2)!,
            Color.lerp(c.sunk, shade, dark ? .1 : .08)!,
            c.sunk,
          ],
        ),
      ),
      child: child,
    );
  }
}

/// A project's or a chat's hole: its name on the edge under it, and in it the
/// letters nobody has read, and the mark of an agent that works or asks.
class _Hole extends StatelessWidget {
  const _Hole(
    this.label, {
    super.key,
    required this.selected,
    required this.onPressed,
    this.count = 0,
    this.state,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;
  final int count;

  /// What an agent is at.
  final RawWorkState? state;

  static double heightIn(BuildContext context) =>
      26 + MediaQuery.textScalerOf(context).scale(26);

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme, w = context.words;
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
          label,
          if (count > 0) w.unreadCount(count),
          if (marked) w.agentState(state!),
        ].join(w.listSeparator),
        builder: (context, states, _) => _Depth(
          child: _Plaque(
            states,
            on: selected,
            builder: (context, ink) => Stack(
              children: [
                PositionedDirectional(
                  top: 8,
                  end: 9,
                  child: Row(
                    spacing: 6,
                    children: [
                      if (marked)
                        LacquerWorkMark(
                          state: state!,
                          size: 16,
                          semanticLabel: '',
                          style: selected
                              ? LacquerStyle(
                                  backgroundColor: WidgetStatePropertyAll(
                                    t.colors.onLacquer,
                                  ),
                                  side: WidgetStatePropertyAll(
                                    BorderSide(color: t.colors.onLacquer),
                                  ),
                                )
                              : null,
                        ),
                      if (count > 0) _Letter(count),
                    ],
                  ),
                ),
                PositionedDirectional(
                  start: 10,
                  end: 6,
                  bottom: 6,
                  child: StintTitle(
                    label,
                    style: t.textTheme.secondary.copyWith(
                      height: 18 / 13.5,
                      fontWeight: FontWeight.w500,
                      color: ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Maya, and behind her name the settings.
class _Account extends StatelessWidget {
  const _Account({required this.open});

  final bool open;

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme, c = context.crew.c, w = c.words;
    return RawButton(
      onPressed: () => context.desk.go(Place.settings),
      selected: open,
      semanticSelected: open ? true : null,
      semanticLabel: [w.settings, c.personName('maya')].join(w.listSeparator),
      excludeSemantics: true,
      builder: (context, states, _) => _RowFace(
        states,
        chosen: open,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 27, 6),
          child: Row(
            spacing: 12,
            children: [
              const _Face('maya', size: 32),
              Expanded(child: Text(c.personName('maya'), style: _name(t))),
              Icon(
                _signs[StudioSign.settings],
                size: 18,
                color: t.colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
