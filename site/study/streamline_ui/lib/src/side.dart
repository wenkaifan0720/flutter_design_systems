part of '../stint_streamline.dart';

/// Stint's mark: the express on a plate of the accent, the name beside it.
class _StintMark extends StatelessWidget {
  const _StintMark();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Stint',
    excludeSemantics: true,
    // The mark where the places' signs start, the name where their words do.
    child: Padding(
      padding: const EdgeInsetsDirectional.only(start: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 9,
        children: [
          _Inlay(_Glyphs.train, color: context.accent, size: 24),
          Text(context.capitals('Stint'), maxLines: 1),
        ],
      ),
    ),
  );
}

/// Search, in words with its keys.
class _SearchKey extends StatelessWidget {
  const _SearchKey({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final w = context.words, type = context.look.textTheme;
    final keys = stintShortcut(context, LogicalKeyboardKey.keyK);
    final soft = type.small.copyWith(color: context.colors.inkSoft);
    return RawButton(
      onPressed: onPressed,
      semanticLabel: w.searchOrAsk,
      excludeSemantics: true,
      builder: (context, states, _) => _Well(
        child: _Lit(
          states,
          radius: context.look.shapes.field,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: context.look.density.height(46),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                spacing: 8,
                children: [
                  StreamlineIcon(
                    StreamlineIcons.search,
                    size: 18,
                    color: context.colors.inkSoft,
                  ),
                  Expanded(
                    child: Text(
                      w.searchOrAsk,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: soft,
                    ),
                  ),
                  if (!largeText(context))
                    Text(keys, textDirection: TextDirection.ltr, style: soft),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What stands at the foot of a wide window's side: the way to every project
/// and every chat, and Maya's own place.
class _Links extends StatelessWidget {
  const _Links(this.host);

  final _WorkspaceState host;

  /// What the head, the two keys and the places leave of the window's height; null
  /// where that is too little for a list.
  static double? _roomOf(BuildContext context) {
    final scale = math.max(1.0, MediaQuery.textScalerOf(context).scale(1));
    final room =
        MediaQuery.sizeOf(context).height -
        MediaQuery.paddingOf(context).vertical -
        (196 + 5 * (50 + 26 * (scale - 1)));
    return room < 170 * scale ? null : room;
  }

  @override
  Widget build(BuildContext context) {
    final c = host.c, crew = host.crew, w = c.words;
    final room = _roomOf(context);
    final links = [
      _LinksHead(w.projects),
      for (final project in c.projects)
        _Link(
          sign: _ProjectTile(project.id, size: 22),
          name: c.projectName(project.id),
          unread: crew.roomOf(project.id).unread,
          isOpen: c.place == Place.projects && c.openedProject == project.id,
          onPressed: () => host.openRoom(project.id),
        ),
      const SizedBox(height: 10),
      _LinksHead(w.nameOf(Place.chats)),
      for (final talk in crew.chats)
        _Link(
          key: ValueKey(talk.id),
          sign: TalkFace(talk, size: 22),
          name: switch (talk.only) {
            final who? => crew.shortName(who),
            null => crew.titleOf(talk),
          },
          unread: talk.unread,
          isOpen: c.place == Place.chats && c.openedChat == talk.id,
          onPressed: () => host.openTalk(talk.id),
        ),
    ];
    final open = c.place == Place.settings, colors = context.colors;
    final own = StintRowSemantics(
      label: [w.settings, c.personName('maya')].join(w.listSeparator),
      onTap: () => host.go(Place.settings),
      child: _Latched(
        open: open,
        radius: context.look.shapes.row,
        child: StreamlineListTile(
          // Its picture where the places' signs start, its name where their words do.
          leading: const StintSideAvatar(
            start: 6,
            width: 19,
            child: _Face('maya', size: 24),
          ),
          title: Text(
            c.personName('maya'),
            style: open
                ? TextStyle(color: colors.accent, fontWeight: FontWeight.w600)
                : null,
          ),
          subtitle: Text(
            w.settings,
            style: open ? TextStyle(color: colors.ink) : null,
          ),
          onTap: () => host.go(Place.settings),
        ),
      ),
    );
    // They follow the places as far as there is room for them.
    return room == null
        ? own
        : SizedBox(
            height: room,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: links,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                own,
              ],
            ),
          );
  }
}

/// The ground of a row whose place is open: it is pressed into the enamel, as
/// the places over it are.
class _Latched extends StatelessWidget {
  const _Latched({
    required this.open,
    required this.radius,
    required this.child,
  });

  final bool open;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => StreamlinePaint(
    painter: open
        ? _LatchedPainter(radius, context.colors.enamel, dark: context.isDark)
        : null,
    child: child,
  );
}

class _LatchedPainter extends CustomPainter {
  const _LatchedPainter(this.radius, this.enamel, {required this.dark});

  final double radius;
  final Color enamel;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final row = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(math.min(radius, size.height / 2)),
    );
    const black = Color(0xFF000000);
    StreamlineCanvas(canvas)
      ..box(row, color: Color.lerp(enamel, black, dark ? .24 : .07))
      ..shade(
        row,
        BoxShadow(
          color: black.withValues(alpha: dark ? .55 : .2),
          offset: const Offset(0, 3.5),
          blurRadius: 5,
        ),
      );
  }

  @override
  bool shouldRepaint(_LatchedPainter old) =>
      radius != old.radius || enamel != old.enamel || dark != old.dark;
}

class _LinksHead extends StatelessWidget {
  const _LinksHead(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(18, 6, 8, 4),
    child: Semantics(
      header: true,
      child: Text(
        context.capitals(title),
        semanticsLabel: title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.look.textTheme.overline,
      ),
    ),
  );
}

/// The way to a project or a chat.
class _Link extends StatelessWidget {
  const _Link({
    super.key,
    required this.sign,
    required this.name,
    required this.unread,
    required this.isOpen,
    required this.onPressed,
  });

  final Widget sign;
  final String name;
  final int unread;
  final bool isOpen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, w = context.words;
    // As round as the places.
    final radius = _along(context, context.look.shapes.key ?? 17);
    return StintOpenRow(
      open: isOpen,
      child: RawButton(
        onPressed: onPressed,
        selected: isOpen,
        semanticLabel: [
          name,
          if (unread > 0) w.unreadCount(unread),
        ].join(w.listSeparator),
        excludeSemantics: true,
        builder: (context, states, _) => _Lit(
          states,
          radius: radius,
          child: _Latched(
            open: isOpen,
            radius: radius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 34),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(18, 4, 10, 4),
                child: Row(
                  spacing: 11,
                  children: [
                    MediaQuery.withNoTextScaling(child: sign),
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.look.textTheme.body.copyWith(
                          color: isOpen ? c.accent : null,
                          fontWeight: isOpen ? FontWeight.w600 : null,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (unread > 0)
                      Text(
                        w.number(unread),
                        style: context.look.textTheme.label.copyWith(
                          color: c.accent,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
