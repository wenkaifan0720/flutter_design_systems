part of '../stint_liquid_glass_design.dart';

// Stint in a desktop's window: a Mac app's pages, side by side in columns, at a Mac's sizes. The package's parts take theirs from GlassSizes;
// what the pages draw themselves is here. Its text styles are macOS's own (Human Interface Guidelines, Typography, "macOS built-in text
// styles"), its colours AppKit's, and its rows stand as the sidebar's.

/// Whether this is a desktop's window, wide enough for the sidebar.
bool _mac(BuildContext context) => switch (defaultTargetPlatform) {
  TargetPlatform.macOS || TargetPlatform.windows || TargetPlatform.linux => _tabsFor(context) == _Tabs.sidebar,
  TargetPlatform.android || TargetPlatform.fuchsia || TargetPlatform.iOS => false,
};

/// A value and its stepper as a Mac lays out a date field and its arrows: the value first, the arrows 4 after it, and in one place
/// whatever the value, as the value has the room of the widest of [values].
Widget _macStepped(String value, Iterable<String> values, Widget stepper) => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 4,
  children: [
    IndexedStack(alignment: AlignmentDirectional.centerStart, children: [Text(value), for (final v in values) Text(v)]),
    stepper,
  ],
);

abstract final class _Mac {
  // Title 3 emphasised (the page's name in the bar), Title 2, Headline, Body, Subheadline, Large Title.
  static const name = TextStyle(fontSize: 15, height: 20 / 15, fontWeight: FontWeight.w600);
  static const title = TextStyle(fontSize: 17, height: 22 / 17, fontWeight: FontWeight.w700);
  static const headline = TextStyle(fontSize: 13, height: 16 / 13, fontWeight: FontWeight.w700);
  static const body = TextStyle(fontSize: 13, height: 16 / 13);
  static const small = TextStyle(fontSize: 11, height: 14 / 11);
  static const figure = TextStyle(fontSize: 26, height: 32 / 26, fontFeatures: [FontFeature.tabularFigures()]);

  // The window, the words after the first, the line between rows; a card's fill is the system's tertiary fill.
  static const ground = _Pair(Color(0xFFFFFFFF), Color(0xFF1E1E1E));
  static const second = _Pair(Color(0x80000000), Color(0x8CFFFFFF));
  static const line = _Pair(Color(0x1A000000), Color(0x1FFFFFFF));
  static const card = _Pair(Color(0x0C000000), Color(0x0CFFFFFF));

  // A row's least height, a card's corners, the room between cards, and between a card's edge and its words.
  static const row = 32.0, round = 12.0, gap = 20.0, inset = 12.0;

  // The room at the start of a bar that the split view's Show Sidebar takes, with the gap after it.
  static const sidebar = 36.0 + 8.0;

  // How wide a page's content gets, and a form's, in the middle of the room beside the sidebar.
  static const most = 1200.0;
  static const form = 760.0;
}

// How far the sidebar has moved the page's start in from the window's.
double _edgeOf(BuildContext context) => switch (Directionality.of(context)) {
  TextDirection.ltr => MediaQuery.paddingOf(context).left,
  TextDirection.rtl => MediaQuery.paddingOf(context).right,
};

Color _groundOf(BuildContext context) => (_mac(context) ? _Mac.ground : _Ink.ground).at(context);

/// What has just been done, in quiet words in a bar: heard once, and gone after a few seconds.
class _MacSaid extends StatefulWidget {
  const _MacSaid(this.words, {required this.onGone});
  final String words;
  final VoidCallback onGone;
  @override
  State<_MacSaid> createState() => _MacSaidState();
}

class _MacSaidState extends State<_MacSaid> {
  late final Timer _going;

  @override
  void initState() {
    super.initState();
    _going = Timer(const Duration(seconds: 4), widget.onGone);
  }

  @override
  void dispose() {
    _going.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    child: Text(widget.words, style: _Mac.body.copyWith(color: _Mac.second.at(context))),
  );
}

/// A group of rows or a figure on the window: a quiet fill, small corners.
class _MacPlate extends StatelessWidget {
  const _MacPlate({required this.padding, required this.child});
  final EdgeInsetsGeometry padding;
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: _Mac.card.at(context),
      shape: const RoundedSuperellipseBorder(borderRadius: BorderRadius.all(Radius.circular(_Mac.round))),
    ),
    child: Padding(padding: padding, child: child),
  );
}

/// A plate with its heading over it.
class _MacCard extends StatelessWidget {
  const _MacCard({super.key, this.header, this.note, this.padding = const EdgeInsets.all(_Mac.inset), required this.child});
  final String? header, note;
  final EdgeInsetsGeometry padding;
  final Widget child;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (header case final header?)
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(_Mac.inset, 0, _Mac.inset, 8),
          // The note at the end of the heading's line, or under it where they don't both fit on one.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              Semantics(header: true, child: Text(header, style: _Mac.headline)),
              if (note case final note?) Text(note, style: _Mac.small.copyWith(color: _Mac.second.at(context))),
            ],
          ),
        ),
      _MacPlate(padding: padding, child: child),
    ],
  );
}

/// A group of rows, a line between each two from where their words start.
class _MacRows extends StatelessWidget {
  const _MacRows({required this.header, this.note, this.start = 0, required this.children});
  final String header;
  final String? note;
  final double start;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => _MacCard(
    header: header,
    note: note,
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[if (i > 0) _MacLine(start: start), child],
      ],
    ),
  );
}

class _MacLine extends StatelessWidget {
  const _MacLine({this.start = 0});
  final double start;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.fromSTEB(_Mac.inset + start, 0, _Mac.inset, 0),
    child: SizedBox(height: 1, child: ColoredBox(color: _Mac.line.at(context))),
  );
}

/// Whether the pointer holds a row by its handle.
final _macHeld = ValueNotifier(false);

/// What answers a click: the hand over all of it, and nothing about it changes. Tab reaches it, and Enter or Space does as a click.
class _MacTap extends StatefulWidget {
  const _MacTap({this.shape = const GlassShape.rounded(8), this.inside = true, this.node, required this.onTap, required this.child});
  final GlassShape shape;

  /// What takes the keyboard, where a list leads it from row to row; one of its own when null.
  final FocusNode? node;

  /// Whether the keyboard's ring lies within its edge: a row has no room round it.
  final bool inside;
  final VoidCallback onTap;
  final Widget child;
  @override
  State<_MacTap> createState() => _MacTapState();
}

class _MacTapState extends State<_MacTap> {
  // The node itself, not whether the keyboard is anywhere in it: a row's circle has a ring of its own.
  late final _node = (widget.node ?? FocusNode())..addListener(_moved);
  late final _focus = RawFocusShown((shown) => setState(() => _ringed = shown));
  bool _ringed = false;

  void _moved() => _focus.onFocusChange(_node.hasPrimaryFocus);

  @override
  void dispose() {
    _node.removeListener(_moved);
    if (widget.node == null) _node.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FocusableActionDetector(
    focusNode: _node,
    mouseCursor: SystemMouseCursors.click,
    shortcuts: const {SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(), SingleActivator(LogicalKeyboardKey.space): ActivateIntent()},
    actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap())},
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: GlassFocusRing(shown: _ringed, shape: widget.shape, inside: widget.inside, child: widget.child),
    ),
  );
}

/// Rows that are one stop for Tab, which goes from the row to what lies on it and then past them all, and comes back to the row it left. The
/// arrows go from row to row, Home and End to the first and the last.
class _MacKeyRows extends StatefulWidget {
  const _MacKeyRows({required this.at, required this.controller, required this.padding, required this.count, required this.row});

  /// The row that has the keyboard, or had it last; kept by the page, so that it is still the one after a visit to a task.
  final ValueNotifier<int> at;
  final ScrollController controller;
  final EdgeInsets padding;
  final int count;

  /// The row at an index, whose [_MacTap] takes the node.
  final Widget Function(int i, FocusNode node) row;
  @override
  State<_MacKeyRows> createState() => _MacKeyRowsState();
}

class _MacKeyRowsState extends State<_MacKeyRows> {
  final _nodes = <FocusNode>[];
  late final _policy = _MacRowPolicy(() => _node(_at));

  int get _at => math.min(widget.at.value, widget.count - 1);

  FocusNode _node(int i) {
    while (_nodes.length <= i) {
      final at = _nodes.length, node = FocusNode();
      node.addListener(() {
        if (node.hasFocus) widget.at.value = at;
      });
      _nodes.add(node);
    }
    return _nodes[i];
  }

  void _go(int to, ScrollPositionAlignmentPolicy edge) {
    final node = _node(to.clamp(0, widget.count - 1))..requestFocus();
    Scrollable.ensureVisible(node.context!, alignmentPolicy: edge);
  }

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const up = ScrollPositionAlignmentPolicy.keepVisibleAtStart, down = ScrollPositionAlignmentPolicy.keepVisibleAtEnd;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _go(_at - 1, up),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _go(_at + 1, down),
        const SingleActivator(LogicalKeyboardKey.home): () => _go(0, up),
        const SingleActivator(LogicalKeyboardKey.end): () => _go(widget.count - 1, down),
      },
      child: FocusTraversalGroup(
        policy: _policy,
        child: ListView.builder(
          controller: widget.controller,
          padding: widget.padding,
          // All of them are there, a hundred at most: the keyboard's row stays when it is scrolled away, and End reaches the last.
          scrollCacheExtent: const ScrollCacheExtent.pixels(1e5),
          itemCount: widget.count,
          itemBuilder: (context, i) => widget.row(i, _node(i)),
        ),
      ),
    );
  }
}

/// Offers Tab one row alone, and what lies on it.
class _MacRowPolicy extends ReadingOrderTraversalPolicy {
  _MacRowPolicy(this.row);
  final FocusNode Function() row;

  @override
  Iterable<FocusNode> sortDescendants(Iterable<FocusNode> descendants, FocusNode currentNode) {
    final it = row();
    return super.sortDescendants(descendants.where((n) => n == it || n.ancestors.contains(it)), currentNode);
  }
}

/// A row of columns: what leads it, its title, and what else it says beside it rather than under it.
class _MacRow extends StatelessWidget {
  const _MacRow({
    this.leading,
    required this.title,
    this.under,
    this.beside,
    this.besideWide = 120,
    this.trailing,
    this.trailingWide = 44,
    this.muted = false,
    this.action = false,
    this.onTap,
  });
  final double besideWide, trailingWide;
  final bool action;
  final Widget? leading, trailing;
  final String title;
  final String? under, beside;
  final bool muted;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final soft = _Mac.second.at(context), large = largeText(context);
    final under = [?this.under, if (large) ?this.beside].join(' · '), beside = large ? null : this.beside;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _Mac.row),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _Mac.inset, vertical: 5),
        child: Row(
          children: [
            if (leading case final leading?) Padding(padding: const EdgeInsetsDirectional.only(end: 10), child: leading),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: _Mac.body.copyWith(color: action ? _Ink.accent(context) : (muted ? soft : null))),
                  if (under.isNotEmpty) Text(under, style: _Mac.small.copyWith(color: soft)),
                ],
              ),
            ),
            if (beside != null) ...[
              const SizedBox(width: 12),
              SizedBox(
                width: MediaQuery.textScalerOf(context).scale(besideWide),
                child: Text(beside, style: _Mac.body.copyWith(color: soft)),
              ),
              SizedBox(
                width: MediaQuery.textScalerOf(context).scale(trailingWide),
                child: Align(alignment: AlignmentDirectional.centerEnd, child: trailing),
              ),
            ] else if (trailing case final trailing?)
              Padding(padding: const EdgeInsetsDirectional.only(start: 8), child: trailing),
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      child: _MacTap(onTap: onTap!, child: row),
    );
  }
}

/// The days so far as a line, 26 high across the middle, [from] a figure's end to the far edge; none where that leaves it no room.
class _MacSpark extends CustomPainter {
  const _MacSpark(this.values, this.color, this.rtl, this.from);
  final List<double> values;
  final Color color;
  final bool rtl;
  final double from;
  @override
  void paint(Canvas canvas, Size size) {
    final wide = size.width - from, top = (size.height - 26) / 2 + 1;
    if (values.length < 2 || wide < 36) return;
    final most = values.reduce(math.max), least = values.reduce(math.min), span = math.max(most - least, .01);
    final path = Path();
    for (final (i, v) in values.indexed) {
      final x = from + wide * i / (values.length - 1), y = top + 24 * (1 - (v - least) / span);
      i == 0 ? path.moveTo(rtl ? size.width - x : x, y) : path.lineTo(rtl ? size.width - x : x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_MacSpark old) => old.color != color || old.rtl != rtl || old.from != from || !listEquals(old.values, values);
}

extension _MacPages on _Desk {
  /// A sheet of [width] by [height], which grows with the text up to an iPad's form sheet.
  Size _macCard(double width, double height) {
    final by = MediaQuery.textScalerOf(context).scale(13) / 13;
    return Size(math.min(width * by, 580), math.min(height * by, 660));
  }

  /// A page of the window: its name at the start of the bar, its keys at the end, what it shows in as many columns as there is room for.
  /// Without its [bar] it leaves the room for one that stands over it, and starts at the page's own edge, below the name there.
  Widget _macPage({
    required ScrollController scroll,
    required String title,
    String? subtitle,
    double? most,
    List<Widget> leading = const [],
    Widget? middle,
    bool bar = true,
    List<Widget> trailing = const [],
    Widget Function(double side)? fills,
    Widget Function(double width, double height)? body,
  }) => Builder(
    builder: (context) {
      final media = MediaQuery.of(context), safe = media.padding;
      return LayoutBuilder(
        builder: (context, box) {
          final room = box.maxWidth - safe.horizontal, widest = most ?? _Mac.most;
          // What is left at each side of the content; the bar's words and keys keep to its edges.
          final over = math.max(0.0, (room - 2 * _Mac.gap - widest) / 2), side = over + _Mac.gap;
          final (start, end) = bar ? (side, side) : (_Mac.gap, 2 * over + _Mac.gap);
          final showSide = bar && sidebarKey(context) && !projectColumns(context);
          final corner = showSide && over >= 60;
          return Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.only(left: safe.left, right: safe.right),
                  child: DefaultTextStyle.merge(
                    style: _Mac.body,
                    child: fills != null
                        ? fills(side)
                        : SingleChildScrollView(
                            controller: scroll,
                            padding: EdgeInsetsDirectional.fromSTEB(start, 72, end, 28),
                            child: body!(room - 2 * side, box.maxHeight - 100),
                          ),
                  ),
                ),
              ),
              if (bar)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: MediaQuery(
                    data: media.copyWith(
                      padding: safe.copyWith(left: safe.left + side - 10, right: safe.right + side - 10),
                    ),
                    child: GlassNavigationBar(
                      controller: scroll,
                      title: middle == null ? null : Semantics(label: title, child: middle),
                      leading: [
                        if (showSide && !corner) sidebarButton(),
                        ...leading,
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // With something in the middle that says the title, it is heard there.
                            ExcludeSemantics(
                              excluding: middle != null,
                              child: Semantics(header: true, child: Text(title, style: _Mac.name)),
                            ),
                            if (subtitle != null) Text(subtitle, style: _Mac.small.copyWith(color: _Mac.second.at(context))),
                          ],
                        ),
                      ],
                      trailing: trailing,
                    ),
                  ),
                ),
              if (corner) PositionedDirectional(top: safe.top + 14, start: 10, child: sidebarButton()),
              // The closed hand wherever the pointer goes while it holds a row.
              Positioned.fill(
                child: ValueListenableBuilder(
                  valueListenable: _macHeld,
                  builder: (context, held, _) => held ? const MouseRegion(cursor: SystemMouseCursors.grabbing) : const SizedBox.shrink(),
                ),
              ),
            ],
          );
        },
      );
    },
  );

  /// [columns] beside each other, each as wide as its share. Tab goes down one, then down the next.
  Widget _macColumns(List<(int, List<Widget>)> columns) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: _Mac.gap,
    children: [
      for (final (share, parts) in columns)
        Expanded(
          flex: share,
          child: FocusTraversalGroup(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: _Mac.gap + 4, children: parts),
          ),
        ),
    ],
  );

  Widget macToday() => _macPage(
    scroll: scrolls[Place.today]!,
    title: w.place(Place.today),
    subtitle: '${w.weekday(studyToday)}${w.dot}${w.shortDate(studyToday)}',
    trailing: [
      KeyedSubtree(
        key: tourTargets[3],
        child: GlassButtonGroup(
          items: [
            GlassBarItem(icon: const Icon(CupertinoIcons.search), semanticLabel: w.commands, onPressed: commands),
            GlassBarItem(icon: const Icon(CupertinoIcons.question), semanticLabel: w.takeTour, onPressed: c.startTour),
          ],
        ),
      ),
    ],
    body: (width, height) => data(() {
      final timer = KeyedSubtree(key: tourTargets[0], child: _macTimer());
      final plan = KeyedSubtree(key: tourTargets[1], child: _macPlan());
      final week = KeyedSubtree(key: tourTargets[2], child: _macWeek());
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Semantics(header: true, child: Text(w.greeting, style: _Mac.title)),
          if (width >= 760)
            _macColumns([
              (9, [timer, plan, _macBlocks(), _macLater(), ?_macNextWeek(height)]),
              (5, [week, _macTeam(), _macFeed()]),
            ])
          else
            _macColumns([
              (1, [timer, week, plan, _macBlocks(), _macLater(), _macTeam(), _macFeed()]),
            ]),
        ],
      );
    }),
  );

  // What runs and for how long, its keys beside it, and a line of it against its estimate.
  Widget _macTimer() {
    final soft = _Mac.second.at(context), timer = c.data.timer, task = c.currentTask('maya');
    final running = task != null && timer != null;
    final (:choices, :pick, running: _) = _timerChoice();
    Widget at(Widget Function(DateTime now) build) => timer == null
        ? build(c.repository.now())
        : StreamBuilder<DateTime>(stream: c.ticks(const Duration(seconds: 1)), initialData: c.repository.now(), builder: (context, now) => build(now.data!));
    return _MacCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 10,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 5,
                    children: [
                      Icon(CupertinoIcons.stopwatch_fill, size: 13, applyTextScaling: true, color: running ? _Ink.orange.at(context) : soft),
                      Text(running ? w.runningTimer : w.stoppedTimer, style: _Mac.small.copyWith(color: soft)),
                    ],
                  ),
                  Text(running ? w.text(task.title) : w.chooseTask, style: _Mac.headline),
                  if (running) Text('${c.projectName(task.project)}${w.dot}${w.since(timer.start)}', style: _Mac.small.copyWith(color: soft)),
                ],
              ),
              // The keys go under the time where large text leaves no room beside it.
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: at((now) {
                      final value = w.elapsed(timer == null ? Duration.zero : now.difference(timer.start));
                      return Semantics(
                        identifier: 'stint-elapsed',
                        label: w.elapsedLabel(value),
                        excludeSemantics: true,
                        child: Text(value, textDirection: TextDirection.ltr, style: _Mac.figure),
                      );
                    }),
                  ),
                  if (running) mainKey(GlassButton(tint: _Ink.red.at(context), icon: const Icon(CupertinoIcons.stop_fill), onPressed: c.stopTimer, child: Text(w.stopTimer))),
                  mainKey(
                    GlassButton(
                      tint: running ? null : _Ink.accent(context),
                      icon: running ? null : const Icon(CupertinoIcons.play_fill),
                      onPressed: pick,
                      child: Text(running ? w.switchTask : w.startTimer),
                    ),
                  ),
                ],
              ),
            ],
          ),
          at((now) {
            final spent = c.estimateAt(now);
            if (spent == null) return const SizedBox.shrink();
            return GlassProgressBar(
              value: spent.estimate == 0 ? 1 : math.min(spent.spent / spent.estimate, 1),
              label: Text(w.againstEstimate, style: _Mac.small.copyWith(color: soft)),
              valueLabel: Text(w.spentOfEstimate(spent.spent, spent.estimate), style: _Mac.small.copyWith(color: soft)),
            );
          }),
        ],
      ),
    );
  }

  // How wide [words] are on one line.
  double _macWide(Text words) {
    final painter = TextPainter(
      text: TextSpan(text: words.data, style: DefaultTextStyle.of(context).style.merge(words.style)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final wide = painter.width;
    painter.dispose();
    return wide;
  }

  Widget _macWeek() {
    final soft = _Mac.second.at(context), week = mondayOf(studyToday), daily = c.dailyMinutes(week);
    Widget tile(String label, String value, String? spoken, VoidCallback onTap, [List<double> line = const []]) {
      final figure = Text(
        value,
        style: _Mac.figure.copyWith(fontSize: 22, height: 26 / 22, fontWeight: FontWeight.w600),
      );
      final wide = _macWide(figure).ceilToDouble();
      return Semantics(
        button: true,
        label: spoken == null ? null : '$label, $value, $spoken',
        excludeSemantics: spoken != null,
        onTap: spoken == null ? null : onTap,
        child: _MacTap(
          shape: const GlassShape.rounded(_Mac.round),
          inside: false,
          onTap: onTap,
          child: _MacPlate(
            padding: const EdgeInsets.fromLTRB(_Mac.inset, 10, _Mac.inset, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(label, style: _Mac.small.copyWith(color: soft)),
                // The figure asks for its whole width, and the days as a line take what it leaves.
                ConstrainedBox(
                  constraints: BoxConstraints(minWidth: wide),
                  child: CustomPaint(
                    painter: line.isEmpty || largeText(context) ? null : _MacSpark(line, _Ink.accent(context), Directionality.of(context) == TextDirection.rtl, wide + 12),
                    child: figure,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return _Even(
      wholeWords: true,
      children: [
        tile(w.openTasks, w.number(c.openTasks.length), null, () => go(Place.tasks)),
        tile(w.hoursThisWeek, w.duration(c.totalMinutes(week)), c.hoursSpoken, () => go(Place.time), [for (final m in daily.take(studyToday.difference(week).inDays + 1)) m / 60]),
      ],
    );
  }

  // The day's plan, put in order by its grabbers.
  Widget _macPlan() {
    final tasks = c.todayTasks, soft = _Mac.second.at(context);
    if (tasks.isEmpty) {
      return _MacRows(
        header: w.todaysPlan,
        children: [_MacRow(title: w.noTasksToday)],
      );
    }
    return _MacCard(
      key: const ValueKey('today-plan'),
      header: w.todaysPlan,
      note: w.progress(tasks.where((t) => t.done).length, tasks.length),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ReorderableList(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        proxyDecorator: (row, _, lift) => AnimatedBuilder(
          animation: lift,
          child: row,
          builder: (context, row) => IgnorePointer(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: _dark(context) ? const Color(0xFF3A3A3C) : const Color(0xFFFFFFFF),
                shape: const RoundedSuperellipseBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
                shadows: [BoxShadow(color: Color.fromRGBO(0, 0, 0, .2 * lift.value), blurRadius: 14 * lift.value, offset: Offset(0, 4 * lift.value))],
              ),
              child: DefaultTextStyle.merge(style: _Mac.body, child: row!),
            ),
          ),
        ),
        itemCount: tasks.length,
        onReorderItem: c.movePlan,
        itemBuilder: (context, i) {
          final task = tasks[i];
          return Column(
            key: ValueKey('plan-${task.id}'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (i > 0) _MacLine(start: 27 * _markGrown),
              _led(
                task.id,
                _MacRow(
                  leading: _macCheck(task),
                  title: w.text(task.title),
                  beside: c.projectName(task.project),
                  muted: task.done,
                  onTap: () => open(task),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 2,
                    children: [
                      if (c.data.timer?.taskId == task.id)
                        Icon(CupertinoIcons.stopwatch_fill, size: 14, applyTextScaling: true, color: _Ink.orange.at(context), semanticLabel: w.runningTimer),
                      ReorderableDragStartListener(
                        index: i,
                        // A press on the handle alone is not one on the row.
                        child: GestureDetector(
                          excludeFromSemantics: true,
                          onTap: () {},
                          child: Listener(
                            onPointerDown: (_) => _macHeld.value = true,
                            onPointerUp: (_) => _macHeld.value = false,
                            onPointerCancel: (_) => _macHeld.value = false,
                            child: MouseRegion(
                              cursor: SystemMouseCursors.grab,
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: Icon(CupertinoIcons.line_horizontal_3, size: 14, applyTextScaling: true, color: soft),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// How much larger a round mark is than at the usual size of text: it grows with the text, up to half as large again.
  double get _markGrown => (MediaQuery.textScalerOf(context).scale(13) / 13).clamp(1.0, 1.5);

  /// A round mark at the start of a row, 17 across, and the room between it and the row's words, which grows with it.
  Widget _macMark(Widget circle) => SizedBox(
    // Without the 10 that a row leaves after what leads it.
    width: 27 * _markGrown - 10,
    height: 22 * _markGrown,
    // The circle keeps 4 round it for the keyboard's ring; they lie outside the column, so the circle starts where the row does.
    child: Transform.translate(
      offset: Offset(Directionality.of(context) == TextDirection.rtl ? 4 : -4, 0),
      child: OverflowBox(alignment: AlignmentDirectional.centerStart, maxWidth: double.infinity, maxHeight: double.infinity, child: circle),
    ),
  );

  /// A task's check.
  Widget _macCheck(Task task) => _macMark(
    GlassCheckCircle(
      value: task.done,
      style: GlassCheckCircleStyle.completion,
      semanticLabel: w.text(task.title),
      onChanged: (done) => c.changeTasks([task.id], done: done),
    ),
  );

  // What stands at the start of a row in a column of its own: a time, a day.
  Widget _macWhen(String text, double width) => ConstrainedBox(
    constraints: BoxConstraints(minWidth: width),
    child: Text(
      text,
      style: _Mac.body.copyWith(color: _Mac.second.at(context), fontFeatures: const [FontFeature.tabularFigures()]),
    ),
  );

  Widget _macBlocks() => _MacRows(
    header: w.timeBlocks,
    children: [
      if (c.todayBlocks.isEmpty) _MacRow(title: w.noBlocks),
      for (final entry in c.todayBlocks)
        _MacRow(leading: _macWhen(w.timeRange(entry), 82), title: w.text(entry.note), beside: c.projectName(entry.project), onTap: _opens(_named(entry.note, entry.project))),
    ],
  );

  Widget _macLater() => _MacRows(
    header: w.laterThisWeek,
    children: [
      if (c.laterThisWeek.isEmpty) _MacRow(title: w.allClear),
      for (final task in c.laterThisWeek)
        _led(task.id, _MacRow(leading: _macWhen(w.weekday(task.due), 82), title: w.text(task.title), beside: c.projectName(task.project), onTap: () => open(task))),
    ],
  );

  // A tall window's room under the day: the coming week's tasks, as many as it holds.
  Widget? _macNextWeek(double height) {
    final monday = addDays(mondayOf(studyToday), 7), sunday = addDays(monday, 7);
    final tasks = c.openTasks.where((t) => !t.due.isBefore(monday) && t.due.isBefore(sunday)).toList();
    final rows = (height - 795 - 56) ~/ (MediaQuery.textScalerOf(context).scale(1) * (_Mac.row + 1));
    if (rows < 3 || tasks.isEmpty) return null;
    return _MacRows(
      header: w.nextWeek,
      children: [
        for (final task in tasks.take(rows))
          _led(task.id, _MacRow(leading: _macWhen(w.weekday(task.due), 82), title: w.text(task.title), beside: c.projectName(task.project), onTap: () => open(task))),
      ],
    );
  }

  Widget _macTeam() => _MacRows(
    header: w.teamActivity,
    start: 34,
    children: [
      for (final person in team)
        _MacRow(
          leading: GlassAvatar(size: 24, initials: w.text(person.name).split(' ').map((s) => s.characters.first).join()),
          title: w.text(person.name),
          under: switch (c.currentTask(person.id)) {
            final task? => w.text(task.title),
            null => w.notTracking,
          },
          onTap: _opens(c.currentTask(person.id)),
        ),
    ],
  );

  Widget _macFeed() => StreamBuilder<DateTime>(
    stream: c.ticks(const Duration(minutes: 1)),
    initialData: c.repository.now(),
    builder: (context, now) => _MacRows(
      header: w.recentActivity,
      children: [
        if (c.data.activity.isEmpty) _MacRow(title: w.noActivity),
        for (final event in c.data.activity)
          _MacRow(
            title: w.eventAction(event, c.personName(event.person)),
            under: w.text(event.subject),
            // Large words need the row's whole width: when it was goes after what it was about.
            beside: largeText(context) ? w.timeAgo(event.at, now.data!) : null,
            onTap: _opens(_named(event.subject)),
            trailing: largeText(context) ? null : Text(w.timeAgo(event.at, now.data!), style: _Mac.small.copyWith(color: _Mac.second.at(context))),
          ),
      ],
    ),
  );

  /// Tasks as a Mac's table across the window: every column in sight, a press on a heading sorts by it.
  Widget macTasks() {
    final on = c.filters.differing;
    return _macPage(
      scroll: scrolls[Place.tasks]!,
      title: c.selecting ? w.selected(c.selected.length) : w.place(Place.tasks),
      subtitle: w.totalTasks(c.visible.length),
      trailing: [
        if (c.selecting) ...[
          GlassButtonGroup(
            items: [GlassBarItem(label: Text(w.complete), onPressed: c.selected.isEmpty ? null : () => c.changeTasks(c.selected, done: true))],
          ),
          GlassButtonGroup(
            items: [GlassBarItem.menu(icon: const Icon(CupertinoIcons.ellipsis), semanticLabel: w.more, menu: _selectItems())],
          ),
          GlassButtonGroup(
            tint: _Ink.accent(context),
            items: [GlassBarItem(icon: const Icon(CupertinoIcons.checkmark), semanticLabel: w.stopSelecting, onPressed: () => c.toggleSelection())],
          ),
        ] else ...[
          _macFilters(
            GlassButtonGroup(
              items: [
                GlassBarItem(
                  icon: const Icon(CupertinoIcons.line_horizontal_3_decrease),
                  selected: on > 0,
                  semanticLabel: on == 0 ? w.filters : '${w.filters}, ${w.filtersOn(on)}',
                  onPressed: () => redraw(() => filtersShown = true),
                ),
                GlassBarItem(icon: const Icon(CupertinoIcons.checkmark_circle), semanticLabel: w.select, onPressed: c.state == DataState.ready ? () => c.toggleSelection() : null),
                GlassBarItem(icon: const Icon(CupertinoIcons.plus), semanticLabel: w.newTask, onPressed: newTask),
              ],
            ),
          ),
          SizedBox(width: 270, child: _searchField()),
        ],
      ],
      fills: (side) => data(() => c.visible.isEmpty ? _macNoTasks() : _macTable(side)),
    );
  }

  // Filters on a Mac: a popover under the keys that changes the list as it goes, and says how many are on.
  Widget _macFilters(Widget keys) => GlassPopover(
    open: filtersShown,
    onOpenChanged: (open) {
      if (!open) redraw(() => filtersShown = false);
    },
    shape: const GlassShape.rounded(20),
    semanticLabel: w.filters,
    place: (keys, glass, room) {
      final rtl = Directionality.of(context) == TextDirection.rtl, key = keys.height / 2;
      return (topLeft: Offset(rtl ? keys.right - glass.width : keys.left, keys.bottom + 8), growsFrom: Offset(rtl ? keys.right - key : keys.left + key, keys.bottom));
    },
    content: (context) => ListenableBuilder(
      listenable: c,
      // Wide enough for Sort by and its longest name beside each other in every language.
      builder: (context, _) => SizedBox(
        width: MediaQuery.textScalerOf(context).scale(272),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height - 90),
          child: _macFilterForm(context),
        ),
      ),
    ),
    child: keys,
  );

  Widget _macFilterForm(BuildContext context) {
    final f = c.filters, on = f.differing, soft = _Mac.second.at(context);
    Set<T> flip<T>(Set<T> set, T value) => set.contains(value) ? ({...set}..remove(value)) : {...set, value};
    Widget check(String label, bool on, VoidCallback toggle) => GlassCheckbox(value: on, onChanged: (_) => c.filter((_) => toggle()), label: Text(label));
    Widget group(String name, List<Widget> checks) => Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Semantics(
              header: true,
              child: Text(name, style: _Mac.small.copyWith(color: soft)),
            ),
          ),
          ...checks,
        ],
      ),
    );
    return DefaultTextStyle.merge(
      style: _Mac.body,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(w.filters, style: _Mac.headline)),
                // Its room is there before it is, so that nothing under it moves as the first one is chosen.
                Visibility(
                  visible: on > 0,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: Text(w.filtersOn(math.max(on, 1)), style: TextStyle(color: soft)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GlassSegmentedControl<TaskStatus>(
              value: f.status,
              semanticLabel: w.status,
              onChanged: (v) => c.filter((f) => f.status = v),
              children: {for (final v in TaskStatus.values) v: Text(w.statusName(v))},
            ),
            const SizedBox(height: 10),
            Row(
              spacing: 12,
              children: [
                Text(w.sort),
                // As wide as its longest name, or as the room beside the word.
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: GlassMenuPicker<TaskSort>(
                      value: f.sort,
                      options: TaskSort.values,
                      labelOf: w.sortName,
                      semanticLabel: w.sort,
                      onChanged: (v) => c.filter((f) => f.sort = v),
                    ),
                  ),
                ),
              ],
            ),
            group(w.project, [for (final p in projects) check(w.text(p.name), f.projects.contains(p.id), () => f.projects = flip(f.projects, p.id))]),
            group(w.assignee, [for (final p in team) check(w.text(p.name), f.assignees.contains(p.id), () => f.assignees = flip(f.assignees, p.id))]),
            group(w.labels, [for (final l in Label.values) check(w.labelName(l), f.labels.contains(l), () => f.labels = flip(f.labels, l))]),
            const SizedBox(height: 16),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: GlassButton(size: GlassButtonSize.small, onPressed: f.narrows || f.sort != TaskSort.due ? clearFilters : null, child: Text(w.reset)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _macNoTasks() => Center(
    child: c.filters.narrows
        ? GlassEmptyState(
            icon: const Icon(CupertinoIcons.search),
            title: Text(w.noMatches),
            description: Text(w.searchHelp),
            actions: [GlassEmptyStateAction(label: w.reset, onPressed: clearFilters)],
          )
        : GlassEmptyState(icon: const Icon(CupertinoIcons.checkmark_circle), title: Text(w.noTasks), description: Text(w.allClear)),
  );

  // How wide each column is beside the others.
  static const _shares = {'title': 9, 'project': 5, 'assignee': 4, 'due': 3, 'estimate': 2};

  // Its rows as wide as the page's content, 10 past it at each side where there is room; the whole of the window scrolls it.
  Widget _macTable(double side) => ListenableBuilder(
    listenable: c.table,
    builder: (context, _) {
      final t = c.table, soft = _Mac.second.at(context), large = largeText(context);
      final columns = large ? const ['title', 'project', 'due'] : taskColumnIds;
      final inner = side > _Mac.gap ? 10.0 : _Mac.gap, outer = EdgeInsets.symmetric(horizontal: side - inner);
      Widget cells(Widget lead, Widget Function(String id) cell, {double vertical = 0}) => Padding(
        padding: EdgeInsets.symmetric(horizontal: inner, vertical: vertical),
        child: Row(
          children: [
            SizedBox(
              width: 27 * _markGrown,
              child: Align(alignment: AlignmentDirectional.centerStart, child: lead),
            ),
            for (final id in columns)
              Expanded(
                flex: _shares[id]!,
                child: Padding(
                  padding: EdgeInsetsDirectional.only(end: id == columns.last ? 0 : 16),
                  child: cell(id),
                ),
              ),
          ],
        ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 64),
          Container(
            height: MediaQuery.textScalerOf(context).scale(26),
            margin: outer,
            child: cells(const SizedBox.shrink(), (id) {
              final sorted = t.column == id;
              return Semantics(
                button: true,
                header: true,
                value: sorted ? RawWidgetsLocalizations.of(context).dataTableSortedHint(t.up ? RawSortDirection.ascending : RawSortDirection.descending) : null,
                child: _MacTap(
                  shape: const GlassShape.rounded(5),
                  inside: false,
                  onTap: () => t.press(id),
                  child: SizedBox(
                    height: MediaQuery.textScalerOf(context).scale(26),
                    child: Row(
                      mainAxisAlignment: id == 'estimate' ? MainAxisAlignment.end : MainAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Flexible(
                          child: Text(
                            taskHeading(w, id),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _Mac.small.copyWith(color: sorted ? null : soft, fontWeight: sorted ? FontWeight.w600 : FontWeight.w500),
                          ),
                        ),
                        if (sorted) Icon(t.up ? CupertinoIcons.chevron_up : CupertinoIcons.chevron_down, size: 9, applyTextScaling: true),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
          Container(height: 1, margin: outer, color: _Mac.line.at(context)),
          Expanded(
            child: _MacKeyRows(
              at: taskRow,
              controller: scrolls[Place.tasks]!,
              padding: outer.copyWith(bottom: 20),
              count: t.pageRows.length,
              row: (i, node) {
                final task = t.pageRows[i], picked = c.selecting && c.selected.contains(task.id);
                return Semantics(
                  key: ValueKey('mac-task-${task.id}'),
                  button: true,
                  selected: c.selecting ? picked : null,
                  child: _MacTap(
                    node: node,
                    onTap: () => c.selecting ? c.toggleSelection(task.id) : open(task),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: picked ? _Ink.accent(context).withValues(alpha: .15) : null,
                        border: Border(bottom: BorderSide(color: _Mac.line.at(context))),
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: _Mac.row),
                        child: cells(
                          vertical: 5,
                          c.selecting ? _macPick(picked, () => c.toggleSelection(task.id)) : _macCheck(task),
                          (id) => switch (id) {
                            'title' => Row(
                              spacing: 6,
                              children: [
                                Flexible(
                                  child: _led(task.id, Text(w.text(task.title), style: _Mac.body.copyWith(color: task.done ? soft : null))),
                                ),
                                if (task.priority == Priority.high)
                                  Icon(
                                    CupertinoIcons.exclamationmark,
                                    size: 13,
                                    applyTextScaling: true,
                                    color: _Ink.orange.at(context),
                                    semanticLabel: w.priorityName(task.priority),
                                  ),
                              ],
                            ),
                            _ => Text(
                              t.textOf(task, id),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: id == 'estimate' ? TextAlign.end : TextAlign.start,
                              style: _Mac.body.copyWith(color: soft, fontFeatures: const [FontFeature.tabularFigures()]),
                            ),
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (t.pageCount > 1)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: GlassPagination(index: t.page, count: t.pageCount, onChanged: t.goToPage),
              ),
            ),
        ],
      );
    },
  );

  Widget _macPick(bool picked, VoidCallback toggle) => ExcludeSemantics(
    child: _macMark(GlassCheckCircle(value: picked, onChanged: (_) => toggle())),
  );

  /// The list beside a project: clients that fold, their projects under them.
  Widget macProjectList() => data(
    () => SingleChildScrollView(
      controller: scrolls[Place.projects],
      padding: const EdgeInsets.fromLTRB(10, 68, 10, 20),
      child: ListenableBuilder(
        listenable: projectTree.controller,
        builder: (context, _) {
          final tree = projectTree.controller;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final client in tree.roots) ...[
                _macFold(projectTree.labelOf(client), tree.isExpanded(client), () => tree.isExpanded(client) ? tree.collapse(client) : tree.expand(client)),
                AnimatedSize(
                  duration: _turn(context),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (tree.isExpanded(client))
                        for (final id in tree.childrenOf(client)) _macProjectRow(c.planOf(id), chosen: tree.isSelected(id), onTap: () => projectTree.activate(id)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          );
        },
      ),
    ),
  );

  /// The bar over Projects' two views, the list's and the team's, with [_macProjectsHead] alone at the page's own [edge].
  Widget macProjectsBar(double edge) => Stack(
    children: [
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: GlassNavigationBar(controller: projectsScroll, leading: [_macProjectsHead(edge)]),
      ),
    ],
  );

  /// The head of Projects, as wide as the list's bar over the list and over the team alike. It gives the room that Show Sidebar takes beside it
  /// where the page's [edge] is at the window's.
  Widget _macProjectsHead(double edge) => SizedBox(
    width: _listWide - 20 - math.max(0, _Mac.sidebar - edge),
    child: Row(
      spacing: 12,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Semantics(header: true, child: Text(w.place(Place.projects), style: _Mac.name)),
            ),
          ),
        ),
        // So wide at most that a long name leaves it room.
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 196), child: _projectViews()),
      ],
    ),
  );

  Widget _macFold(String name, bool open, VoidCallback onTap) => Semantics(
    button: true,
    expanded: open,
    child: _MacTap(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 28),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: _Mac.small.copyWith(fontWeight: FontWeight.w600, color: _Mac.second.at(context)),
                ),
              ),
              AnimatedRotation(
                turns: !open
                    ? 0
                    : Directionality.of(context) == TextDirection.rtl
                    ? -.25
                    : .25,
                duration: _turn(context),
                child: Icon(CupertinoIcons.right_chevron, size: 10, applyTextScaling: true, color: _Mac.second.at(context)),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _macProjectRow(ProjectPlan plan, {required bool chosen, required VoidCallback onTap}) {
    final used = c.minutesOn(plan.project), over = used > plan.budget;
    return Semantics(
      button: true,
      selected: chosen,
      child: _MacTap(
        shape: const GlassShape.rounded(8.5),
        onTap: onTap,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: chosen ? (_dark(context) ? const Color(0x2EFFFFFF) : const Color(0x1A000000)) : null,
            shape: const RoundedSuperellipseBorder(borderRadius: BorderRadius.all(Radius.circular(8.5))),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 1,
              children: [
                Text(c.projectName(plan.project), style: _Mac.body.copyWith(fontWeight: chosen ? FontWeight.w600 : null)),
                Text(
                  w.metaLine([w.stageName(plan.stage), w.usedOfBudget(used, plan.budget)]),
                  style: _Mac.small.copyWith(color: over ? _Ink.red.at(context) : _Mac.second.at(context)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget macNoProject() => _macPage(
    scroll: projectScroll,
    title: '',
    fills: (_) => Center(
      child: GlassEmptyState(icon: const Icon(CupertinoIcons.folder), title: Text(w.chooseProject), description: Text(w.chooseProjectHelp)),
    ),
  );

  /// A project: its stage and hours in the wide column, what is set about it and who is on it beside them.
  Widget macProject(String id) {
    final plan = c.planOf(id), next = plan.stage.next;
    return _macPage(
      scroll: ownOf(id).scroll,
      title: c.projectName(id),
      subtitle: c.clientName(plan.client),
      trailing: [
        if (next != null)
          GlassButtonGroup(
            items: [GlassBarItem(label: Text(w.moveTo(next)), onPressed: () => c.advanceStage(id))],
          ),
      ],
      body: (width, _) => ListenableBuilder(
        listenable: ownOf(id).budget,
        builder: (context, _) {
          final stage = _MacCard(
            header: w.stage,
            note: w.stageName(plan.stage),
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            child: GlassStepProgress(steps: [for (final stage in ProjectStage.values) w.stageName(stage)], index: plan.stage.index),
          );
          final hours = _MacCard(
            header: w.hoursToDate,
            padding: const EdgeInsets.fromLTRB(12, 14, 10, 8),
            child: SizedBox(
              height: _chartHigh(context, 220),
              child: LayoutBuilder(builder: (context, box) => _hoursChart(id, box.maxWidth)),
            ),
          );
          final wide = [stage, hours, _macProjectTasks(id)], side = [_macBudget(id, plan), _macPeople(plan)];
          // Larger words need as much more room to stand in two columns.
          return width >= MediaQuery.textScalerOf(context).scale(640)
              ? _macColumns([(9, wide), (5, side)])
              : _macColumns([
                  (1, [stage, ...side, hours, _macProjectTasks(id)]),
                ]);
        },
      ),
    );
  }

  /// A line of a form: its name, and beside it what is set, with what is wrong with it, if anything is. [bare] says that what is set is words
  /// alone, with no shape round them.
  Widget _macSet(String name, Widget value, {double names = 88, String? error, bool bare = false}) {
    final scaler = MediaQuery.textScalerOf(context), wide = scaler.scale(names);
    return _macWrong(
      error,
      start: _Mac.inset + wide,
      under: bare ? math.max(4, (_Mac.row - scaler.scale(16)) / 2) : 4,
      row: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _Mac.row),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _Mac.inset, vertical: 4),
          child: Align(
            heightFactor: 1,
            child: Row(
              // Typed words stand on the name's line; a control's middle is the name's.
              crossAxisAlignment: bare ? CrossAxisAlignment.baseline : CrossAxisAlignment.center,
              textBaseline: TextBaseline.alphabetic,
              children: [
                SizedBox(
                  width: wide,
                  // A field's line height: a line's foot is drawn on a whole point of its box, so in boxes of two heights the two words part.
                  child: Text(name, style: bare ? _Mac.body.copyWith(height: 1.2) : _Mac.body),
                ),
                Expanded(
                  child: Align(alignment: AlignmentDirectional.centerStart, child: value),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// A form's [row] with its [error] under it, if there is one: from where what is set starts ([start] in), 4 under it and 8 over the line to the
  /// next row. The row keeps [under] below what is set, and nothing in it moves.
  Widget _macWrong(String? error, {required double start, required double under, required Widget row}) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      row,
      if (error != null)
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(start, 0, _Mac.inset, 12 - under),
          child: Transform.translate(
            offset: Offset(0, 4 - under),
            child: Semantics(
              liveRegion: true,
              child: Text(error, style: _Mac.small.copyWith(color: _Ink.red.at(context))),
            ),
          ),
        ),
    ],
  );

  Widget _macBudget(String id, ProjectPlan plan) {
    final used = c.minutesOn(id), over = used > plan.budget, red = _Ink.red.at(context);
    return _MacRows(
      header: w.budget,
      children: [
        _macSet(
          w.budget,
          MouseRegion(
            cursor: SystemMouseCursors.text,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: ownOf(id).budgetFocus.requestFocus,
              child: DefaultTextStyle.merge(style: const TextStyle(fontSize: 13, height: 1.2), child: _budgetField(id)),
            ),
          ),
          error: ownOf(id).budget.error,
          bare: true,
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            children: [
              _macSet(w.hoursUsed, Text(w.usedOfBudget(used, plan.budget), style: TextStyle(color: over ? red : null))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _Mac.inset),
                child: ExcludeSemantics(child: GlassMeter(value: math.min(1, used / math.max(1, plan.budget)), criticalValue: 1)),
              ),
            ],
          ),
        ),
        _macSet(
          w.dates,
          GlassPopover(
            open: datesOpen,
            onOpenChanged: (open) {
              if (!open) redraw(() => datesOpen = false);
            },
            semanticLabel: w.dates,
            content: (context) => SizedBox(
              width: 262,
              child: Padding(padding: const EdgeInsets.all(8), child: _rangeCalendar(id, live: true)),
            ),
            child: Semantics(
              button: true,
              child: _MacTap(
                shape: const GlassShape.rounded(5),
                inside: false,
                onTap: () => redraw(() {
                  datesPicked = RawDateRange(plan.start, plan.end);
                  datesOpen = true;
                }),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(w.dateRange(plan.start, plan.end), style: _Mac.body.copyWith(color: _Ink.accent(context))),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _macPeople(ProjectPlan plan) => _MacRows(
    header: w.team,
    start: 34,
    children: [
      for (final (i, person) in plan.members.indexed)
        _MacRow(
          leading: _avatar(person, 24),
          title: c.personName(person),
          under: w.metaLine([if (i == 0) w.lead, c.roleOf(person)]),
          onTap: () => c.showProjects(ProjectView.team),
        ),
    ],
  );

  Widget _macProjectTasks(String id) {
    final tasks = c.openTasks.where((t) => t.project == id).toList();
    return _MacRows(
      header: w.tasks,
      note: w.openTaskCount(tasks.length),
      children: [
        for (final task in tasks.take(8))
          _MacRow(
            leading: _macCheck(task),
            title: w.text(task.title),
            beside: c.personName(task.assignee),
            trailingWide: 72,
            trailing: Text(w.shortDate(task.due), softWrap: false, style: _Mac.body.copyWith(color: _Mac.second.at(context))),
            onTap: () => open(task),
          ),
        _MacRow(title: w.showTasks, action: true, onTap: () => c.showProjectTasks(id)),
      ],
    );
  }

  /// The team: who, their work, the week's hours and what they are on now, a row each.
  Widget macTeam() => _macPage(
    scroll: teamScroll,
    title: w.place(Place.projects),
    bar: false,
    body: (width, _) => data(
      () => _MacRows(
        header: w.team,
        start: 34,
        children: [
          for (final person in team)
            _MacRow(
              leading: _avatar(person.id, 28),
              title: c.personName(person.id),
              under: c.roleOf(person.id),
              beside: w.weekHours(c.weekMinutesOf(person.id)),
              besideWide: 160,
              trailing: Text(switch (c.currentTask(person.id)) {
                final task? => w.nowOn(w.text(task.title)),
                null => w.noTimerRunning,
              }, style: _Mac.body.copyWith(color: _Mac.second.at(context))),
              trailingWide: width * .4 / MediaQuery.textScalerOf(context).scale(1),
            ),
        ],
      ),
    ),
  );

  List<GlassMenuItem> _selectItems() => [
    GlassMenuItem(label: w.selectAll, icon: const Icon(CupertinoIcons.checkmark_circle), onSelected: c.selectResults),
    if (c.selected.isNotEmpty) ...[
      GlassMenuItem(label: w.reopen, icon: const Icon(CupertinoIcons.arrow_uturn_left), onSelected: () => c.changeTasks(c.selected, done: false)),
      GlassMenuItem(
        label: w.move,
        icon: const Icon(CupertinoIcons.folder),
        onSelected: () async {
          final project = await choose<String>(w.move, {for (final p in projects) p.id: w.text(p.name)});
          if (mounted && project != null) c.changeTasks(c.selected, project: project);
        },
      ),
      GlassMenuItem(label: w.delete, icon: const Icon(CupertinoIcons.trash), destructive: true, onSelected: () => deleteTasks(c.selected)),
    ],
  ];

  Widget _macPicker<T>({required T value, required List<T> options, required String Function(T) labelOf, required String label, required ValueChanged<T> onChanged}) =>
      GlassMenuPicker<T>(value: value, options: options, labelOf: labelOf, semanticLabel: label, onChanged: onChanged);

  /// An open task as a form as wide as it reads well, each name with what is set close beside it; or what the team wrote on it.
  Widget macTask() {
    final d = c.draft!;
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) {
        final comments = !d.isNew && c.taskView == TaskView.comments;
        return _macPage(
          scroll: detailScroll,
          most: _Mac.form,
          title: d.isNew ? w.newTask : w.taskDetail,
          subtitle: d.isNew ? null : c.projectName(d.task.project),
          leading: [_backGroup(back)],
          middle: d.isNew
              ? null
              : GlassSegmentedControl<TaskView>(
                  key: taskViews,
                  value: c.taskView,
                  onChanged: c.showTask,
                  tabs: true,
                  children: {TaskView.details: Text(w.details), TaskView.comments: _macCommentsTab(c.thread(d.task.id).length, c.unread(d.task.id))},
                ),
          trailing: [
            if (d.dirty && !comments)
              GlassButtonGroup(
                tint: _Ink.accent(context),
                items: [GlassBarItem(label: Text(w.save), onPressed: save)],
              )
            else if (identical(savedDraft, d) && !d.dirty)
              _MacSaid(w.saved, onGone: () => redraw(() => savedDraft = null)),
          ],
          fills: comments ? (side) => _macThread(d.task, side) : null,
          body: comments ? null : (width, _) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: _Mac.gap, children: _macForm(d)),
        );
      },
    );
  }

  // How many comments there are, in quieter ink; that some are unread is only heard.
  Widget _macCommentsTab(int count, int unread) => Semantics(
    label: unread == 0 ? null : '${w.comments}${w.unreadSuffix(unread)}',
    excludeSemantics: unread > 0,
    child: Text.rich(
      TextSpan(
        text: w.comments,
        children: [
          if (count > 0)
            TextSpan(
              text: ' ${w.number(count)}',
              style: TextStyle(color: _Mac.second.at(context)),
            ),
        ],
      ),
    ),
  );

  // The phone's thread between the page's edges.
  Widget _macThread(Task task, double side) => Column(
    children: [
      Expanded(child: _threadList(task, EdgeInsets.fromLTRB(side - 16, 64, side - 16, 0), null)),
      Padding(padding: EdgeInsets.fromLTRB(side, 8, side, _Mac.gap), child: _commentField(task)),
    ],
  );

  List<Widget> _macForm(TaskDraft d) {
    final t = d.task, errors = d.submitted ? d.errors(w) : const <String, String>{};
    Widget set(String name, Widget value, {String? error, bool bare = false}) => _macSet(name, value, names: 128, error: error, bare: bare);
    Widget words(String name, String text, {required ValueChanged<String> onChanged, int? min, int? max}) => GlassTextField(
      key: ValueKey('$name-${t.id}'),
      controller: _field(d, name, text),
      hintText: name == 'title' ? w.title : w.notes,
      semanticLabel: name == 'title' ? w.title : w.notes,
      fieldStyle: GlassTextFieldStyle.plain,
      minLines: min,
      maxLines: max ?? 1,
      onChanged: onChanged,
    );
    final now = c.repository.now(), tracked = d.isNew ? 0 : c.trackedOn(t.id, now), o = d.isNew ? null : d.original;
    return [
      _MacCard(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _macWrong(
              errors['title'],
              start: _Mac.inset,
              under: 8,
              row: words('title', w.text(t.title), onChanged: (v) => d.title(v, w.language)),
            ),
            const _MacLine(),
            words('notes', w.text(t.notes), min: 3, max: 6, onChanged: (v) => d.notes(v, w.language)),
          ],
        ),
      ),
      _MacRows(
        header: w.details,
        children: [
          set(
            w.project,
            _macPicker(
              value: t.project,
              options: [for (final p in projects) p.id],
              labelOf: c.projectName,
              label: w.project,
              onChanged: (v) => d.edit(t.copyWith(project: v)),
            ),
            error: errors['project'],
          ),
          set(
            w.assignee,
            _macPicker(
              value: t.assignee,
              options: [for (final p in team) p.id],
              labelOf: c.personName,
              label: w.assignee,
              onChanged: (v) => d.edit(t.copyWith(assignee: v)),
            ),
            error: errors['assignee'],
          ),
          set(
            w.due,
            GlassDatePicker(value: t.due, firstDate: DateTime(2026), lastDate: DateTime(2028), currentDate: studyToday, semanticLabel: w.due, onChanged: d.setDue),
            error: errors['due'],
          ),
          set(
            w.estimate,
            _macStepped(
              w.duration(t.estimate),
              [for (var m = 15; m <= 480; m += 15) w.duration(m)],
              GlassStepper(
                value: t.estimate.toDouble(),
                min: 15,
                max: 480,
                step: 15,
                semanticLabel: w.estimate,
                semanticFormatterCallback: (v) => w.duration(v.round()),
                onChanged: (v) => d.edit(t.copyWith(estimate: v.round())),
              ),
            ),
            error: errors['estimate'],
          ),
          set(
            w.priority,
            GlassSegmentedControl<Priority>(
              value: t.priority,
              onChanged: (v) => d.edit(t.copyWith(priority: v)),
              children: {for (final p in Priority.values) p: Text(w.priorityName(p))},
              semanticLabel: w.priority,
            ),
          ),
          set(
            w.labels,
            GlassChips(
              children: [for (final l in Label.values) GlassChip(label: Text(w.labelName(l)), selected: t.labels.contains(l), onSelected: (_) => d.toggle(l))],
            ),
          ),
          set(
            w.done,
            GlassSwitch(
              value: t.done,
              semanticLabel: w.done,
              onChanged: (v) => d.edit(t.copyWith(done: v)),
            ),
          ),
          set(
            w.reminder,
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                GlassSwitch(
                  value: t.reminder,
                  semanticLabel: w.reminder,
                  onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                ),
                if (t.reminder)
                  GlassDatePicker(
                    value: atMinute(t.due, t.reminderMinute),
                    firstDate: DateTime(2026),
                    lastDate: DateTime(2028),
                    mode: GlassDateWheelMode.time,
                    use24HourFormat: true,
                    semanticLabel: w.reminderTime,
                    onChanged: (v) => d.edit(t.copyWith(reminderMinute: minuteOfDay(v))),
                  ),
              ],
            ),
          ),
        ],
      ),
      if (o != null) ...[
        _macFiles(o),
        _MacCard(
          child: Wrap(
            spacing: 28,
            runSpacing: 10,
            children: [
              for (final (name, value) in [
                (w.createdBy, c.personName(o.createdBy)),
                (w.created, w.stamp(o.created, now)),
                (w.lastEdited, w.stamp(o.edited, now)),
                (w.timeTracked, tracked == 0 ? w.noTimeYet : w.duration(tracked)),
              ])
                MergeSemantics(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: _Mac.small.copyWith(color: _Mac.second.at(context))),
                      Text(value),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ];
  }

  Widget _macFiles(Task t) {
    final files = c.attachments(t.id), shown = files.where((a) => !a.uploading).toList();
    return _MacRows(
      header: w.attachments,
      start: 34,
      children: [
        for (final a in files)
          if (a.uploading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: _Mac.inset, vertical: 6),
              child: GlassUploadRow(
                name: Text(w.text(a.name)),
                progress: a.sent,
                detail: Text(w.uploading(a.sent)),
                onCancel: () => c.removeAttachment(a.id),
                cancelLabel: w.cancelUpload,
              ),
            )
          else
            _MacRow(
              leading: _thumb(a, 24),
              title: w.text(a.name),
              beside: c.personName(a.person),
              trailing: Text(w.fileSize(a.size), softWrap: false, style: _Mac.body.copyWith(color: _Mac.second.at(context))),
              trailingWide: 72,
              onTap: () => _view(shown, shown.indexOf(a)),
            ),
        if (removed case (:final task, :final file) when task == t.id)
          _MacRow(
            title: w.fileRemoved(w.text(file.name)),
            trailing: GlassButton(
              onPressed: () {
                c.restoreAttachment(file);
                redraw(() => removed = null);
              },
              child: Text(w.undo),
            ),
          ),
        FileDropTarget(
          onDrop: (dropped) => c.attach(t.id, dropped),
          builder: (context, over) => Padding(
            padding: const EdgeInsets.all(8),
            child: GlassFileDrop(onChoose: () => c.addFiles(t.id), dragging: over, label: Text(w.dropFiles), buttonLabel: Text(w.addFiles)),
          ),
        ),
      ],
    );
  }

  /// Time: the week named in the bar with the keys that change it; the sheet or the report in two columns.
  Widget macTime() {
    final report = c.timeView == TimeView.report;
    return _macPage(
      scroll: scrolls[Place.time]!,
      title: w.place(Place.time),
      subtitle: w.weekRange(c.week),
      trailing: [
        GlassSegmentedControl<TimeView>(value: c.timeView, onChanged: c.showTime, tabs: true, children: {for (final v in TimeView.values) v: Text(w.timeView(v))}),
        GlassButtonGroup(
          items: [
            GlassBarItem(icon: const Icon(CupertinoIcons.left_chevron), semanticLabel: w.previousWeek, onPressed: () => c.shiftWeek(-1)),
            GlassBarItem(icon: const Icon(CupertinoIcons.right_chevron), semanticLabel: w.nextWeek, onPressed: () => c.shiftWeek(1)),
          ],
        ),
        barButton(w.addEntry, CupertinoIcons.plus, addTime),
      ],
      body: (width, _) => data(() {
        final (wide, side) = report ? _macReport() : _macSheet();
        return width >= 700
            ? _macColumns([(9, wide), (5, side)])
            : _macColumns([
                (1, [...side, ...wide]),
              ]);
      }),
    );
  }

  (List<Widget>, List<Widget>) _macSheet() {
    final week = c.week, daily = c.dailyMinutes(week), days = c.daysWorked(week), open = c.openDays(week, all: true), soft = _Mac.second.at(context);
    final total = c.totalMinutes(week), goal = c.settings.weekTarget, progress = c.weekProgress, entries = c.entriesFor(week);
    final spent = <String, int>{};
    for (final e in entries) {
      spent[e.project] = (spent[e.project] ?? 0) + e.end - e.start;
    }
    return (
      [
        _MacCard(
          header: w.hoursWorked,
          note: w.duration(total),
          padding: const EdgeInsets.fromLTRB(12, 14, 10, 8),
          child: SizedBox(
            height: _chartHigh(context, 170),
            child: GlassBarChart(
              semanticLabel: w.hoursWorked,
              categories: [for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i))],
              series: [
                GlassChartSeries(label: w.hoursWorked, values: [for (final m in daily) m / 60]),
              ],
              valueFormat: RawChartValueFormat.custom((v, _, _) => w.duration((v * 60).round())),
            ),
          ),
        ),
        _MacCard(
          header: w.entries,
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (days.isEmpty) _MacRow(title: w.noEntries),
              for (final (i, day) in days.indexed) ...[
                if (i > 0) const _MacLine(),
                _macFold(
                  '${w.dayHeading(day)}${w.dot}${w.duration(daily[day.weekday - 1])}',
                  open.contains(day),
                  () => c.unfoldDays(week, open.contains(day) ? ({...open}..remove(day)) : {...open, day}),
                ),
                AnimatedSize(
                  duration: _turn(context),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (open.contains(day))
                        for (final e in entries.where((e) => e.date == day))
                          _MacRow(
                            leading: _macWhen(w.timeRange(e), 82),
                            title: w.text(e.note),
                            beside: c.projectName(e.project),
                            trailing: Text(w.duration(e.end - e.start), softWrap: false, style: _Mac.body.copyWith(color: soft)),
                            // "2 h 15 min" and "2 小时 15 分钟" are wider than "2h 15m".
                            trailingWide: switch (w.language) {
                              StintLanguage.zh => 92,
                              StintLanguage.es => 74,
                              _ => 60,
                            },
                          ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
      [
        _MacCard(
          header: w.weekTarget,
          note: w.ofTarget(total, goal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text(
                w.duration(total),
                style: _Mac.figure.copyWith(fontSize: 22, height: 26 / 22, fontWeight: FontWeight.w600),
              ),
              GlassMeter(value: math.min(1, progress.hours / progress.scale), semanticLabel: w.weekTarget),
              Text(w.toTarget(total, goal), style: _Mac.small.copyWith(color: soft)),
            ],
          ),
        ),
        if (spent.isNotEmpty)
          _MacRows(
            header: w.projects,
            children: [
              for (final MapEntry(:key, :value) in spent.entries.toList()..sort((a, b) => b.value - a.value))
                _MacRow(
                  title: c.projectName(key),
                  trailing: Text(w.duration(value), style: _Mac.body.copyWith(color: soft)),
                ),
            ],
          ),
      ],
    );
  }

  (List<Widget>, List<Widget>) _macReport() {
    final review = c.weekReview, grid = c.hoursGrid, measured = c.measuredTasks, soft = _Mac.second.at(context);
    Widget figure(String label, String value, String note, {IconData? sign}) => _MacCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 2,
        children: [
          Text(label, style: _Mac.small.copyWith(color: soft)),
          Text(
            value,
            style: _Mac.figure.copyWith(fontSize: 22, height: 26 / 22, fontWeight: FontWeight.w600),
          ),
          Row(
            spacing: 4,
            children: [
              if (sign != null) Icon(sign, size: 11, applyTextScaling: true, color: soft),
              Expanded(
                child: Text(note, style: _Mac.small.copyWith(color: soft)),
              ),
            ],
          ),
        ],
      ),
    );
    return (
      [
        _MacCard(
          header: w.hoursWorked,
          child: SizedBox(
            height: grid.days.length * (MediaQuery.textScalerOf(context).scale(18) + 14) + MediaQuery.textScalerOf(context).scale(64),
            child: GlassHeatmap(
              semanticLabel: c.hoursSpoken,
              values: grid.minutes,
              rowLabels: grid.days,
              columnLabels: grid.hours,
              valueFormat: RawChartValueFormat.custom((v, _, _) => w.duration(v.round())),
            ),
          ),
        ),
        _MacCard(
          header: w.estimateAndActual,
          child: measured.isEmpty
              ? Text(w.noMeasuredTasks)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    Text(c.estimateSpoken),
                    SizedBox(
                      height: _chartHigh(context, 220),
                      child: GlassScatterChart(
                        semanticLabel: w.estimateAndActualHelp,
                        series: [
                          for (final s in c.estimateSeries) GlassChartSeries(label: s.label, x: [for (final p in s.points) p.x], values: [for (final p in s.points) p.y]),
                        ],
                        valueFormat: RawChartValueFormat.custom((v, _, _) => w.duration(v.round())),
                        formatX: (v) => w.duration(v.round()),
                      ),
                    ),
                  ],
                ),
        ),
      ],
      [
        figure(
          w.weekTotal,
          w.duration(review.total),
          review.change == 0 ? w.weekBefore : '${w.duration(review.change.abs())} ${w.weekBefore}',
          sign: review.change == 0 ? null : (review.change > 0 ? CupertinoIcons.arrow_up : CupertinoIcons.arrow_down),
        ),
        figure(w.averageDay, w.duration(review.average), w.overDays(review.days)),
      ],
    );
  }

  /// Settings, a form.
  Widget macSettings() {
    final s = c.settings;
    Widget set(String name, Widget value) => _macSet(name, value, names: 168);
    return _macPage(
      scroll: scrolls[Place.settings]!,
      most: _Mac.form,
      title: w.place(Place.settings),
      body: (width, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _Mac.gap + 4,
        children: [
          _MacRows(
            header: w.preferences,
            children: [
              set(
                w.appearance,
                _macPicker(value: s.appearance, options: Appearance.values, labelOf: w.appearanceName, label: w.appearance, onChanged: (v) => s.update(() => s.appearance = v)),
              ),
              set(
                w.glass,
                ListenableBuilder(
                  listenable: glassStyle,
                  builder: (context, _) => _macPicker<String>(
                    value: glassStyle.value,
                    options: glassStyles.keys.toList(),
                    labelOf: w.glassStyleName,
                    label: w.glass,
                    onChanged: (v) => glassStyle.value = v,
                  ),
                ),
              ),
              set(
                w.glassParts,
                ListenableBuilder(
                  listenable: glassParts,
                  builder: (context, _) => _macPicker<GlassParts>(
                    value: glassParts.value,
                    options: GlassParts.values,
                    labelOf: w.glassPartsName,
                    label: w.glassParts,
                    onChanged: (v) => glassParts.value = v,
                  ),
                ),
              ),
              set(
                w.textSize,
                _macPicker<double>(value: s.scale ?? 1, options: const [1, 1.5, 2], labelOf: w.percent, label: w.textSize, onChanged: (v) => s.update(() => s.scale = v)),
              ),
              set(
                w.languageLabel,
                _macPicker(
                  value: s.language,
                  options: StintLanguage.values,
                  labelOf: (l) => l.nativeName,
                  label: w.languageLabel,
                  onChanged: (v) => s.update(() => s.language = v),
                ),
              ),
              set(
                w.density,
                Row(
                  spacing: 10,
                  children: [
                    GlassSwitch(value: s.compact, semanticLabel: w.density, onChanged: (v) => s.update(() => s.compact = v)),
                    Text(s.compact ? w.compact : w.standard),
                  ],
                ),
              ),
            ],
          ),
          _MacRows(
            header: w.workWeek,
            children: [
              set(
                w.weekTarget,
                _macStepped(
                  w.duration(s.weekTarget),
                  [for (var hours = 5; hours <= 60; hours++) w.duration(hours * 60)],
                  GlassStepper(
                    value: s.weekTarget / 60,
                    min: 5,
                    max: 60,
                    semanticLabel: w.weekTarget,
                    semanticFormatterCallback: (hours) => w.duration((hours * 60).round()),
                    onChanged: (hours) => s.update(() => s.weekTarget = (hours * 60).round()),
                  ),
                ),
              ),
            ],
          ),
          _MacRows(
            header: w.account,
            children: [
              _MacRow(
                leading: GlassAvatar(initials: w.mayaInitials, size: 32, color: _Ink.accent(context)),
                title: w.text(team.first.name),
                under: w.teamName,
                trailing: GlassButton(onPressed: _macSignOut, child: Text(w.signOut)),
              ),
              _MacRow(title: w.about, under: w.aboutDetail),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _macSignOut() async {
    var yes = false;
    await showGlassAlert(
      context,
      title: w.signOut,
      message: w.signOutMessage,
      actions: [
        GlassAlertAction(label: w.cancel, cancel: true, onPressed: () {}),
        GlassAlertAction(label: w.signOut, destructive: true, onPressed: () => yes = true),
      ],
    );
    if (mounted && yes) c.signIn(false);
  }
}
