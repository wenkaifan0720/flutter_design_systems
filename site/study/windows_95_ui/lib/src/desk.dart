part of '../stint_windows_95.dart';

/// The ground of the screen behind the windows.
class _Screen extends StatelessWidget {
  const _Screen({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: context.look.colors.desktop, child: child);
}

/// The desk of a large screen: Stint's own window, a talk in a window over it, the
/// projects as folders beside them and the task bar under all of it. On a middling
/// screen Stint's window takes all there is, and a talk is a page in it.
class _Desk extends StatefulWidget {
  const _Desk(this.host);

  final _WorkspaceState host;

  @override
  State<_Desk> createState() => _DeskState();
}

class _DeskState extends State<_Desk> {
  _WorkspaceState get host => widget.host;
  StintController get c => host.c;

  /// The page behind a talk, and the talk behind a page: the controller keeps
  /// only the one in front.
  (Place, String?) page = (Place.today, null);
  String? talk;

  /// Where a window was put, once it was moved.
  Rect? pageAt, talkAt;

  /// Whether the large window takes the whole desk.
  bool whole = false;

  /// The windows that are only on the task bar, and what was open as they went
  /// there: once something else is, they are back.
  bool pageLow = false, talkLow = false;
  Object? _shown;

  bool get beside => host.beside;
  bool get talking => beside && c.place == Place.chats;

  void _toPage() {
    setState(() => pageLow = false);
    if (!talking) return;
    switch (page) {
      case (Place.projects, final project?):
        c.showProject(project);
      case (final place, _):
        c.navigate(place);
    }
  }

  void _toTalk() {
    setState(() => talkLow = false);
    c.navigate(Place.chats);
    c.openChat(talk);
  }

  void _shutTalk() {
    final front = talking;
    setState(() {
      talk = null;
      talkAt = null;
      talkLow = false;
    });
    if (front) _toPage();
  }

  void _lowerTalk() {
    setState(() => talkLow = true);
    if (talking) _toPage();
  }

  /// Whether the screen is as low as a phone on its side: the page has the room of
  /// the bars then. All that they have is in the menus.
  bool get _isLow =>
      !beside &&
      MediaQuery.sizeOf(context).height <
          480 * StintTextSize.of(context).clamp(1.0, 1.4);

  @override
  Widget build(BuildContext context) {
    if (talking) {
      talk = c.openedChat ?? 'new';
    } else {
      page = (c.place, c.openedProject);
      if (!beside) talk = null;
    }
    final shown = (c.place, c.openedProject, c.openedChat, host.openTask);
    if (_shown != shown) {
      _shown = shown;
      talking ? talkLow = false : pageLow = false;
    }
    final title = 'Stint - ${_titleOf(context)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => _windows(context, box.biggest, title),
          ),
        ),
        if (!_isLow)
          _TaskBar(
            windows: [
              (
                title: title,
                icon: _Pictures.clock,
                front: !talking && !pageLow,
                onPressed: () => talking || pageLow
                    ? _toPage()
                    : setState(() => pageLow = true),
              ),
              if (talk case final id?)
                (
                  title: _talkTitle(context, id),
                  icon: _talkPicture(context, id),
                  front: talking,
                  onPressed: talking ? _lowerTalk : _toTalk,
                ),
            ],
          ),
      ],
    );
  }

  String _titleOf(BuildContext context) {
    final w = context.words;
    if (c.draft case final draft? when page.$1 == Place.tasks) {
      return draft.isNew ? w.newTask : w.text(draft.task.title);
    }
    return switch (page) {
      (Place.projects, final project?) => c.projectName(project),
      (Place.chats, _) => switch (host.crew.chatOf(c.openedChat ?? '')) {
        final talk? => host.crew.titleOf(talk),
        null => w.nameOf(Place.chats),
      },
      (final place, _) => w.nameOf(place),
    };
  }

  Widget _windows(BuildContext context, Size desk, String title) {
    final edge = context.px(16);
    final large = StintTextSize.of(context).clamp(1.0, 1.4);
    final folders = desk.width >= 1240
        ? (context.px(92) * large).floorToDouble()
        : 0.0;
    final width = math.min(1200.0 * large, desk.width - folders - 2 * edge);
    final height = math.min(1200.0 * large, desk.height - 2 * edge);
    final talkSize = Size(
      math.min(
        420 * StintTextSize.of(context).clamp(1.0, 1.5),
        desk.width - 2 * edge,
      ),
      // The menus and the tool bar of the page stay in sight.
      math.min(
        620 * large,
        height - context.px(30) - 100 * StintTextSize.of(context),
      ),
    );
    // In right-to-left text all of it is the other way round.
    Rect placed(double start, double top, double width, double height) =>
        Rect.fromLTWH(
          Directionality.of(context) == TextDirection.rtl
              ? desk.width - start - width
              : start,
          top,
          width,
          height,
        );
    final start = math.max(
      folders + edge,
      ((desk.width - width) / 2).floorToDouble(),
    );
    final pageOpens = beside
        ? placed(start, edge, width, height)
        : Offset.zero & desk;
    final talkOpens = placed(
      start + width - talkSize.width - context.px(18),
      edge + height - talkSize.height - context.px(30),
      talkSize.width,
      talkSize.height,
    );
    return Stack(
      children: [
        if (folders > 0)
          PositionedDirectional(
            start: context.px(4),
            top: context.px(12),
            bottom: 0,
            width: folders - context.px(4),
            child: const ExcludeSemantics(
              child: ExcludeFocus(child: _DeskFolders()),
            ),
          ),
        _Placed(
          key: const ValueKey('page'),
          desk: desk,
          at: whole || !beside ? null : pageAt ?? pageOpens,
          low: pageLow && !_isLow,
          least: const Size(720, 320),
          onMoved: (at) => setState(() => pageAt = at),
          onLower: _isLow ? null : () => setState(() => pageLow = true),
          onWhole: beside ? () => setState(() => whole = !whole) : null,
          onClose: host.signOut,
          onFront: talking ? _toPage : null,
          builder: (context, at, onPlaced, buttons) => Win95Window(
            title: Text(title),
            icon: const Win95Picture(_Pictures.clock),
            isActive: !talking,
            buttons: buttons,
            place: at,
            onPlaceChanged: onPlaced,
            isResizable: onPlaced != null,
            minSize: const Size(720, 320),
            menuBar: const _MenuBar(),
            toolbar: _isLow ? null : const _ToolBar(),
            statusBar: _isLow ? null : const _StatusBar(),
            child: _PlacesAndPage(
              // What is behind a talk is out of a screen reader's and the keys'
              // way; the places beside it lead back.
              behind: talking,
              child: beside
                  ? StintPane.body(
                      place: page.$1,
                      child: host._pageOf(page.$1, page.$2),
                    )
                  : host._one(),
            ),
          ),
        ),
        // A window that belongs to another stays over it, whichever is worked in.
        if (talk case final id?)
          _Placed(
            key: const ValueKey('talk'),
            desk: desk,
            at: talkAt ?? talkOpens,
            low: talkLow,
            least: const Size(360, 320),
            onMoved: (at) => setState(() => talkAt = at),
            onLower: _lowerTalk,
            onClose: _shutTalk,
            onFront: talking ? null : _toTalk,
            builder: (context, at, onPlaced, buttons) => MediaQuery(
              // What is in it goes by the window's width, not the desk's.
              data: MediaQuery.of(context).copyWith(size: at!.size),
              child: ExcludeFocus(
                excluding: !talking,
                child: ExcludeSemantics(
                  excluding: !talking,
                  child: Win95Window(
                    title: Text(_talkTitle(context, id)),
                    icon: Win95Picture(_talkPicture(context, id)),
                    isActive: talking,
                    buttons: buttons,
                    place: at,
                    onPlaceChanged: onPlaced,
                    minSize: const Size(360, 320),
                    child: _Titled(
                      child: StintPane.side(
                        child: KeyedSubtree(
                          key: ValueKey(id),
                          child: switch (host.crew.chatOf(id)) {
                            final talk? => ChatPage(talk),
                            null => const NewChat(),
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

String _talkTitle(BuildContext context, String id) =>
    switch (context.crew.chatOf(id)) {
      final talk? => context.crew.titleOf(talk),
      null => context.words.newChat,
    };

Win95PictureData _talkPicture(BuildContext context, String id) =>
    switch (context.crew.chatOf(id)) {
      Talk(:final only?) =>
        agentOf(only) == null ? _Pictures.person : _Pictures.agent,
      _ => _Pictures.people,
    };

/// Says to a page that the window round it has its title already.
class _Titled extends InheritedWidget {
  const _Titled({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Titled>() != null;

  @override
  bool updateShouldNotify(_Titled old) => false;
}

/// A window on the desk: where it stands, and the buttons of its title.
class _Placed extends StatelessWidget {
  const _Placed({
    super.key,
    required this.desk,
    required this.at,
    required this.low,
    required this.least,
    required this.onMoved,
    required this.onLower,
    this.onWhole,
    required this.onClose,
    required this.onFront,
    required this.builder,
  });

  final Size desk;

  /// Its place; null for the whole desk.
  final Rect? at;

  /// Whether it is only on the task bar.
  final bool low;
  final Size least;
  final ValueChanged<Rect> onMoved;
  final VoidCallback onClose;

  /// Leaves it on the task bar; null where there is none.
  final VoidCallback? onLower;

  /// Makes it as large as the desk, or as it was.
  final VoidCallback? onWhole;

  /// Called for a press on it while another is in front.
  final VoidCallback? onFront;

  final Widget Function(
    BuildContext context,
    Rect? at,
    ValueChanged<Rect>? onPlaced,
    List<Win95TitleButton> buttons,
  )
  builder;

  /// [at], with its title still in reach.
  Rect _kept(Rect at) {
    final width = math.min(at.width, desk.width),
        height = math.min(at.height, desk.height);
    return Rect.fromLTWH(
      at.left.clamp(120 - width, desk.width - 120).roundToDouble(),
      at.top.clamp(0, math.max(0, desk.height - 40)).roundToDouble(),
      width.roundToDouble(),
      height.roundToDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final at = switch (this.at) {
      final at? => _kept(at),
      null => null,
    };
    return Positioned.fromRect(
      rect: at ?? Offset.zero & desk,
      // On the task bar it keeps all that is in it.
      child: Visibility(
        visible: !low,
        maintainState: true,
        child: Listener(
          onPointerDown: onFront == null ? null : (_) => onFront!(),
          // What a page's own navigator hides from a screen reader ends at its
          // window.
          child: Semantics(
            container: true,
            child: builder(
              context,
              at,
              at == null ? null : (at) => onMoved(_kept(at)),
              [
                if (onLower != null)
                  Win95TitleButton.minimize(
                    semanticLabel: context.words.minimize,
                    onPressed: onLower,
                  ),
                if (onWhole case final onWhole?)
                  at == null
                      ? Win95TitleButton.restore(
                          semanticLabel: context.words.restore,
                          onPressed: onWhole,
                        )
                      : Win95TitleButton.maximize(
                          semanticLabel: context.words.maximize,
                          onPressed: onWhole,
                        ),
                Win95TitleButton.close(onPressed: onClose),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The projects as folders on the desk. They are in the tree of places too, so a
/// screen reader and the keys have them from there.
class _DeskFolders extends StatelessWidget {
  const _DeskFolders();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c;
    return Column(
      spacing: context.px(16),
      children: [
        for (final project in c.projects)
          Flexible(
            child: _DeskIcon(
              label: c.projectName(project.id),
              selected: c.openedProject == project.id,
              onPressed: () => context.host.openRoom(project.id),
            ),
          ),
      ],
    );
  }
}

/// A folder on the desk with its name under it.
class _DeskIcon extends StatelessWidget {
  const _DeskIcon({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: label,
    mouseCursor: SystemMouseCursors.basic,
    child: const SizedBox.shrink(),
    builder: (context, states, _) {
      final c = context.look.colors;
      final on = selected || states.contains(WidgetState.pressed);
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: context.px(2),
        children: [
          const _Folder(),
          Win95Paint(
            painter: (canvas) {
              if (!on) return;
              canvas
                ..rect(0, 0, canvas.width, canvas.height, c.selection)
                ..dots(0, 0, canvas.width, canvas.height, c.focusOnSelection);
            },
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.px(3),
                vertical: context.px(1),
              ),
              child: KitText(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.look.textTheme.body.copyWith(
                  color:
                      RawPalette.contrastRatio(
                            const Color(0xFFFFFFFF),
                            on ? c.selection : c.desktop,
                          ) <
                          3
                      ? const Color(0xFF000000)
                      : const Color(0xFFFFFFFF),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
