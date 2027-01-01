part of '../stint_hyper_design.dart';

/// The island of the phone that the documentation draws round the app
/// ([StintIsland]), grown to hold the agents at work, on every page but Today,
/// which says it itself: a black piece round it, on the line of the phone's
/// signs, with their mark before it and how many they are behind it. The page
/// keeps no room for it. A press opens the agents on a card.
///
/// Where no phone is drawn there is none, and nothing in its place.
class _Island extends StatefulWidget {
  const _Island({required this.place, required this.shows});

  /// Where the phone's own island stands.
  final Rect place;

  /// Whether an agent is at work and the page doesn't say so.
  final bool shows;

  /// Whether an agent is at work and [host]'s page doesn't say so itself.
  static bool hasFor(_WorkspaceState host) =>
      host.c.place != Place.today &&
      host.c.state == DataState.ready &&
      agents(host.crew).isNotEmpty;

  /// The agents at work.
  static List<AtWork> agents(StintCrew crew) => [
    for (final now in crew.atWork)
      if (_agentSigns.containsKey(now.who)) now,
  ];

  @override
  State<_Island> createState() => _IslandState();
}

class _IslandState extends State<_Island> with SingleTickerProviderStateMixin {
  /// How far it reaches beside the phone's own: not to the clock, and not to
  /// the battery.
  static const double _before = 36, _after = 66;

  static const _black = Color(0xFF000000), _lifted = Color(0xFF202022);

  late final _grown = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    // Whether to glide is asked where it starts.
    animationBehavior: AnimationBehavior.preserve,
  );
  late final _reach = CurvedAnimation(
    parent: _grown,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  late final _signs = CurvedAnimation(
    parent: _grown,
    curve: const Interval(.35, 1),
  );

  /// The piece, kept while it goes back into the phone's.
  Widget? _piece;
  ValueChanged<bool>? _tell;
  var _told = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tell = StintIsland.maybeOf(context)?.onGrown;
    _follow();
  }

  @override
  void didUpdateWidget(_Island oldWidget) {
    super.didUpdateWidget(oldWidget);
    _follow();
  }

  void _follow() {
    if (widget.shows == _told) return;
    _told = widget.shows;
    _tell?.call(_told);
    if (rawReduceMotionOf(context)) {
      _grown.value = _told ? 1 : 0;
    } else {
      (_told ? _grown.forward() : _grown.reverse()).ignore();
    }
  }

  @override
  void dispose() {
    if (_told) _tell?.call(false);
    _signs.dispose();
    _reach.dispose();
    _grown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.shows) _piece = _grownPiece(context);
    final place = widget.place;
    // As far to both sides, so that the card opens in the middle of the screen.
    return Positioned(
      left: place.left - _after,
      width: place.width + 2 * _after,
      top: place.top,
      child: IgnorePointer(
        ignoring: !widget.shows,
        child: ExcludeSemantics(
          excluding: !widget.shows,
          child: ExcludeFocus(
            excluding: !widget.shows,
            child: AnimatedBuilder(
              animation: _grown,
              builder: (context, piece) =>
                  _grown.isDismissed ? const SizedBox() : piece!,
              child: _piece,
            ),
          ),
        ),
      ),
    );
  }

  Widget _grownPiece(BuildContext context) {
    final crew = context.crew, w = context.words;
    final agents = _Island.agents(crew);
    final label = [
      w.atWorkNow,
      for (final now in agents) crew.shortName(now.who),
    ].join(w.listSeparator);
    final night = HyperThemeData.dark(
      feel: context.look.feel,
      density: context.look.density,
    );
    return HyperPopover(
      semanticLabel: label,
      width: 344,
      align: RawPopoverAlign.center,
      style: HyperStyle(
        // A black card on a black page wouldn't be seen.
        backgroundColor: WidgetStatePropertyAll(
          context.colors.isDark ? _lifted : _black,
        ),
      ),
      content: (context, close) => HyperTheme(
        data: night,
        child: Builder(
          builder: (context) => DefaultTextStyle.merge(
            style: TextStyle(color: night.colors.ink),
            child: _On(_Ground.card, child: _AgentsCard(close: close)),
          ),
        ),
      ),
      builder: (context, anchor) => Align(
        alignment: Alignment.centerRight,
        heightFactor: 1,
        child: RawButton(
          onPressed: anchor.toggle,
          expanded: anchor.isOpen,
          semanticLabel: label,
          excludeSemantics: true,
          builder: (context, states, _) => RawTapTargetPadding(
            alignment: AlignmentDirectional.topCenter,
            child: ClipRRect(
              clipper: _FromIsland(_reach, widget.place.size, _before),
              child: HyperSurface(
                states: states,
                face: HyperFace(
                  fill: _black,
                  radius: 100,
                  line: states.contains(WidgetState.focused) ? 1 : 0,
                ),
                child: HyperTheme(
                  data: night,
                  child: FadeTransition(
                    opacity: _signs,
                    child: _beside(
                      const HyperWorkMark(
                        state: HyperWorkState.working,
                        size: 20,
                      ),
                      DefaultTextStyle(
                        style: night.textTheme.control.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        child: Text(w.number(agents.length)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// [before] and [after] beside the phone's own island. The phone's signs
  /// stand in one order in every language, and so do these.
  Widget _beside(Widget before, Widget after) => SizedBox(
    width: _before + widget.place.width + _after,
    height: widget.place.height,
    child: Stack(
      children: [
        Positioned(
          left: 8,
          top: 0,
          bottom: 0,
          width: _before - 8,
          child: Align(alignment: Alignment.centerLeft, child: before),
        ),
        Positioned(
          right: 12,
          top: 0,
          bottom: 0,
          width: _after - 12,
          // It is as large as there is room for, whatever the text.
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(fit: BoxFit.scaleDown, child: after),
          ),
        ),
      ],
    ),
  );
}

/// What is to be seen of the grown piece: from the phone's own [island], which
/// begins [before] its left end, to all of it.
class _FromIsland extends CustomClipper<RRect> {
  const _FromIsland(this.reach, this.island, this.before)
    : super(reclip: reach);

  final Animation<double> reach;
  final Size island;
  final double before;

  @override
  RRect getClip(Size size) => RRect.fromRectAndRadius(
    Rect.lerp(Offset(before, 0) & island, Offset.zero & size, reach.value)!,
    Radius.circular(size.height / 2),
  );

  @override
  bool shouldReclip(_FromIsland oldClipper) =>
      oldClipper.reach != reach || oldClipper.island != island;
}

/// The agents at work, opened from the island: each with its task and how far
/// it is.
class _AgentsCard extends StatelessWidget {
  const _AgentsCard({required this.close});

  final VoidCallback close;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: context.crew,
    builder: (context, _) {
      final host = context.host, crew = context.crew, c = crew.c, w = c.words;
      final kit = context.kit;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(w.atWorkNow, style: kit.text(context).heading),
          ),
          const SizedBox(height: 4),
          for (final now in _Island.agents(crew))
            if (c.data.tasks.where((t) => t.id == now.task).firstOrNull
                case final task?)
              SaysHowFar(
                task.id,
                builder: (context) => kit.atWork(
                  context,
                  who: now.who,
                  title: w.text(task.title),
                  facts: [
                    crew.shortName(now.who),
                    if (now.of case final of?) w.countOf(now.done!, of),
                  ].join(w.dot),
                  time: _AtWork.since(context, now),
                  onPressed: () {
                    close();
                    host.open(task);
                  },
                ),
              ),
        ],
      );
    },
  );
}
