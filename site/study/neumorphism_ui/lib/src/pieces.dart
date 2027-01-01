part of '../stint_neumorphism.dart';

/// How something stands on the sheet, which is how it stands with the work: what
/// runs is [out] of it, what waits for Maya is a [hollow] to fill, and the rest
/// is [level].
enum _Relief { out, level, hollow }

class _Shaped extends StatefulWidget {
  const _Shaped(
    this.relief, {
    this.padding = EdgeInsets.zero,
    this.radius,
    this.states = const {},
    this.high = false,
    this.low = false,
    required this.child,
  });

  final _Relief relief;
  final EdgeInsets padding;
  final double? radius;
  final Set<WidgetState> states;

  /// Furthest out: the timer, and a task in the hand.
  final bool high;

  /// Out a little only, where many stand close.
  final bool low;
  final Widget child;

  @override
  State<_Shaped> createState() => _ShapedState();
}

class _ShapedState extends State<_Shaped> {
  // What is in it stays itself as the relief changes. A card swells while it
  // has the focus: built anew as Tab went on to the person on it, that lost the
  // focus to the card again, and Tab never left the board.
  final _inside = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final inside = StintRoom(
      key: _inside,
      padding: widget.padding,
      child: widget.child,
    );
    return switch (widget.relief) {
      _Relief.level => inside,
      _Relief.out => NeumorphicSurface(
        cast: widget.high
            ? NeumorphicSurfaceLevel.casting
            : NeumorphicSurfaceLevel.slab,
        radius: widget.radius,
        states: widget.states,
        // Close together their shades would run into each other.
        style: widget.low && !widget.high
            ? const NeumorphicReliefStyle(distance: .55, blur: .8).asStyle()
            : null,
        padding: EdgeInsets.zero,
        child: inside,
      ),
      _Relief.hollow => NeumorphicSurface(
        cast: NeumorphicSurfaceLevel.well,
        radius: widget.radius,
        states: widget.states,
        padding: EdgeInsets.zero,
        child: inside,
      ),
    };
  }
}

/// The rows under it run: each stands out of the sheet.
class _Runs extends InheritedWidget {
  const _Runs({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Runs>() != null;

  @override
  bool updateShouldNotify(_Runs oldWidget) => false;
}

/// A line engraved in the sheet.
class _Rule extends StatelessWidget {
  const _Rule({this.indent = 0});

  final double indent;

  @override
  Widget build(BuildContext context) =>
      NeumorphicDivider(space: 2, indent: indent);
}

/// A title over a part of a page, and what stands at its end.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.end});

  final String title;
  final Widget? end;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(title, style: context.kit.text(context).title),
        ),
      ),
      if (end case final end?)
        DefaultTextStyle.merge(
          style: context.kit.text(context).quiet,
          child: end,
        ),
    ],
  );
}

/// A row on the sheet: it swells under a pointer, sinks under a press and stays
/// down while it is chosen.
class _Line extends StatelessWidget {
  const _Line({
    super.key,
    this.leading,
    required this.title,
    this.titleLines = 2,
    this.facts,
    this.factLines,
    this.trailing,
    this.act,
    this.selected = false,
    this.onPressed,
    this.onHold,
  });

  final Widget? leading;
  final String title;
  final int titleLines;
  final String? facts;
  final int? factLines;
  final Widget? trailing;

  /// What stands on the row's end and is pressed by itself.
  final Widget? act;
  final bool selected;
  final VoidCallback? onPressed, onHold;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context), runs = _Runs.of(context);
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: titleLines,
          overflow: TextOverflow.ellipsis,
          style: text.row,
        ),
        if (facts case final facts?)
          Text(
            facts,
            maxLines: factLines ?? 3,
            overflow: TextOverflow.ellipsis,
            style: text.quiet,
          ),
      ],
    );
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: runs ? 16 : 0),
        child: Row(
          spacing: 14,
          children: [
            ?leading,
            Expanded(
              child: onHold == null
                  ? words
                  : Semantics(onLongPress: onHold, child: words),
            ),
            ?trailing,
            if (act != null) const StintRowSpace(),
          ],
        ),
      ),
    );
    if (onPressed == null) {
      return _whole(runs ? _Shaped(_Relief.out, child: row) : row);
    }
    final shape = context.plaster.shapes;
    final pressed = NeumorphicTap(
      onPressed: onPressed,
      selected: selected,
      pressRelief: !selected,
      radius: runs ? shape.slab : shape.control,
      surfaceOutset: EdgeInsets.symmetric(horizontal: runs ? 0 : 12),
      child: row,
    );
    return _whole(
      runs
          ? _Shaped(_Relief.out, child: pressed)
          // Chosen or not, the row keeps its place here and with it the focus.
          : Stack(
              clipBehavior: Clip.none,
              children: [
                if (selected)
                  const Positioned(
                    left: -12,
                    right: -12,
                    top: 0,
                    bottom: 0,
                    child: NeumorphicSurface(
                      cast: NeumorphicSurfaceLevel.groove,
                    ),
                  ),
                pressed,
              ],
            ),
    );
  }

  Widget _whole(Widget row) => act == null
      ? row
      : StintRow(
          row: row,
          control: act,
          // A row's dots end where the words over the list do.
          past: act is Row ? _Key.inset : 0,
        );
}

/// The board as one relief: what is to do lies level, what is in work stands
/// out, what needs Maya is a hollow, and what is done is level again.
class _Board extends StatelessWidget {
  const _Board({
    required this.label,
    required this.columns,
    required this.canMove,
    required this.onMove,
    required this.onOpen,
    required this.card,
  });

  final String label;
  final List<RawBoardColumn<Task>> columns;
  final bool Function(RawBoardMove<Task> move) canMove;
  final ValueChanged<RawBoardMove<Task>> onMove;
  final ValueChanged<Task> onOpen;
  final Widget Function(Task task) card;

  /// The room a stage has at both sides of its cards.
  static const _side = 16.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.plaster, text = context.kit.text(context);
    final crew = context.crew;
    return LayoutBuilder(
      builder: (context, box) {
        final least = leastStage(context) + 2 * _side;
        final share = (box.maxWidth + 2 * _side) / 4;
        final fits = share >= least;
        // Where the stages don't all fit, they go on to the window's edges.
        final over = fits ? _side : _Page.marginOf(context);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -over,
              right: -over,
              top: 0,
              bottom: 0,
              child: RawBoard<Task>(
                padding: EdgeInsets.symmetric(horizontal: over - _side),
                semanticLabel: label,
                columns: columns,
                columnSpacing: 0,
                columnWidth: math.max(least, share.floorToDouble()),
                itemSpacing: 14,
                keyOf: (task) => task.id,
                labelOf: (task) => context.words.text(task.title),
                canMove: canMove,
                onMove: onMove,
                onActivate: onOpen,
                motion: RawMotion.timed(
                  duration: theme.motion.raise,
                  curve: theme.motion.enter,
                ),
                itemsPadding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                slotBuilder: (_) => NeumorphicSurface(
                  cast: NeumorphicSurfaceLevel.groove,
                  radius: theme.shapes.slab,
                  child: const SizedBox.expand(),
                ),
                columnBuilder: (context, column, cards) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: Row(
                        spacing: 8,
                        children: [
                          Flexible(
                            child: Semantics(
                              header: true,
                              child: Text(
                                column.column.label,
                                style: text.name.copyWith(
                                  color: column.isTarget
                                      ? theme.colors.accentText
                                      : null,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            context.words.number(column.count),
                            style: text.quiet,
                          ),
                        ],
                      ),
                    ),
                    const _Rule(indent: 16),
                    Expanded(child: cards),
                  ],
                ),
                itemBuilder: (context, task, details) {
                  final relief = details.isDragged
                      ? _Relief.out
                      : reliefOf(crew, task);
                  final level = relief == _Relief.level;
                  final near =
                      details.states.contains(WidgetState.hovered) ||
                      details.states.contains(WidgetState.focused);
                  return DefaultTextStyle.merge(
                    child: _Shaped(
                      // Under a pointer a level one swells a little.
                      level && near ? _Relief.out : relief,
                      high: details.isDragged,
                      low: true,
                      states: details.states,
                      radius: theme.shapes.slab,
                      padding: const EdgeInsets.all(14),
                      child: SizedBox(
                        width: double.infinity,
                        child: card(task),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  static _Relief reliefOf(StintCrew crew, Task task) =>
      switch (crew.stageOf(task)) {
        Stage.working => _Relief.out,
        Stage.needsYou => _Relief.hollow,
        _ => _Relief.level,
      };
}
