part of '../stint_polariscope.dart';

extension _Field on BuildContext {
  PolariscopeThemeData get polar => PolariscopeTheme.of(this);
}

/// How much a task bears on whoever has it: a question all it can, what is due
/// today as much, then less for each day there is still; what is done nothing.
double _loadOf(BuildContext context, Task task) {
  if (task.done) return 0;
  if (context.crew.stageOf(task) == Stage.needsYou) return 1;
  final days = task.due.difference(studyToday).inDays;
  return days <= 0 ? 1 : (.55 - .06 * days).clamp(0, 1);
}

/// How full a teammate's week is, beside the fullest in the team.
double _weekLoadOf(BuildContext context, String who) {
  final crew = context.crew;
  final fullest = [for (final person in team) crew.weekOf(person.id)]
      .reduce(math.max);
  return fullest == 0 ? 0 : crew.weekOf(who) / fullest;
}

/// The bands of a piece that bears [load], from none at 0 to all it can at 1: the
/// more, the closer they stand, the more colours they go through, and the
/// further they reach in.
PolariscopeBands _bandsOf(BuildContext context, double load) {
  final own = context.polar.effects.bands, at = load.clamp(0.0, 1.0);
  return own.copyWith(
    strength: (own.strength * 1.15 * at).clamp(0, 1),
    cover: .2 + .75 * at,
    width: 1.5 - .6 * at,
    colors: .7 + .5 * at,
  );
}

/// A piece of clear plastic. Its bands say how much it bears; they come and go as
/// the [load] does. A piece that stands for no work has the look's own.
class _Piece extends StatelessWidget {
  const _Piece({
    this.load = 0,
    this.focused = false,
    this.padding = const EdgeInsets.all(20),
    this.radius,
    required this.child,
  });

  /// From 0, and clear, to 1; null for what stands for no work.
  final double? load;

  /// Whether the keyboard is on it.
  final bool focused;
  final EdgeInsetsGeometry padding;
  final double? radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: load?.clamp(0, 1) ?? 0),
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, now, child) => PolariscopeCard(
        bands: load == null ? null : _bandsOf(context, now),
        focused: focused,
        padding: EdgeInsets.zero,
        style: PolariscopeStyle(
          borderRadius: switch (radius) {
            final radius? => WidgetStatePropertyAll(
              BorderRadius.circular(radius),
            ),
            null => null,
          },
        ),
        child: child!,
      ),
      child: StintRoom(padding: padding, child: child),
    );
  }
}

/// In here a face only says who, not how full their week is.
class _Quiet extends InheritedWidget {
  const _Quiet({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Quiet>() != null;

  @override
  bool updateShouldNotify(_Quiet oldWidget) => false;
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

/// A row on the page. What is under the pointer is loaded a little; what is chosen
/// is printed.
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

  /// How far a row runs into the page's margins, and the room at the sides of
  /// what is in it: the same in every density, so its words stay on the page's
  /// edges.
  static const side = 16.0;

  static EdgeInsets paddingOf(BuildContext context) =>
      context.polar.density.padding(const EdgeInsets.symmetric(vertical: 8)) +
      const EdgeInsets.symmetric(horizontal: side);

  @override
  Widget build(BuildContext context) {
    // In large text the tile puts what is wider than a mark under the words; a
    // button stays beside them.
    final beside = act != null && largeText(context);
    Widget line(Widget words) => beside
        ? Row(
            spacing: 12,
            children: [
              Expanded(child: words),
              const StintRowSpace(),
            ],
          )
        : words;
    final words = line(
      Text(title, maxLines: titleLines, overflow: TextOverflow.ellipsis),
    );
    return StintRow(
      // Its words begin where the page's do.
      reach: const EdgeInsets.symmetric(horizontal: side),
      control: act,
      // A row's dots end where the words over the list do.
      past: act is Row ? _Key.inset : 0,
      // What stands at its end is heard with it.
      row: MergeSemantics(
        child: PolariscopeListTile(
          style: PolariscopeStyle(
            padding: WidgetStatePropertyAll(paddingOf(context)),
            minimumSize: const WidgetStatePropertyAll(Size(0, 60)),
          ),
          leading: leading,
          title: onHold == null
              ? words
              : Semantics(onLongPress: onHold, child: words),
          subtitle: facts == null
              ? null
              : line(
                  Text(
                    facts!,
                    maxLines: factLines ?? 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
          trailing: trailing == null && (act == null || beside)
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    // In a narrow row its words take a second line.
                    if (trailing != null) Flexible(child: trailing!),
                    if (act != null && !beside) const StintRowSpace(),
                  ],
                ),
          selected: selected,
          onTap: onPressed,
        ),
      ),
    );
  }
}

/// The board. The nearer a task is due the more bands run through its piece; what
/// is done is clear again.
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

  static const _side = 16.0, _foot = 24.0;

  @override
  Widget build(BuildContext context) {
    final c = context.polar.colors;
    final text = context.kit.text(context), crew = context.crew;
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth + 2 * _side;
        final least = leastStage(context) + 2 * _side;
        final fits = wide >= 4 * least;
        // Where the stages don't all fit, they go on to the window's edges.
        final over = fits ? _side : _Page.marginOf(context);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -over,
              right: -over,
              top: 0,
              // On to the window's edge: no column ends over it.
              bottom: -_foot,
              child: RawBoard<Task>(
                padding: EdgeInsets.symmetric(horizontal: over - _side),
                semanticLabel: label,
                columns: columns,
                columnSpacing: 0,
                columnWidth: math.max(least, (wide / 4).floorToDouble()),
                itemSpacing: 12,
                keyOf: (task) => task.id,
                labelOf: (task) => context.words.text(task.title),
                canMove: canMove,
                onMove: onMove,
                onActivate: onOpen,
                itemsPadding: const EdgeInsets.fromLTRB(
                  _side,
                  14,
                  _side,
                  32 + _foot,
                ),
                slotBuilder: (_) => DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: c.rule),
                    borderRadius: BorderRadius.circular(
                      context.polar.shapes.plate,
                    ),
                  ),
                ),
                columnBuilder: (context, column, cards) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: _side,
                        vertical: 4,
                      ),
                      child: Row(
                        spacing: 8,
                        children: [
                          Flexible(
                            child: Semantics(
                              header: true,
                              child: Text(
                                column.column.label,
                                style: text.name,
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
                    Expanded(child: cards),
                  ],
                ),
                itemBuilder: (context, task, details) {
                  final stage = crew.stageOf(task);
                  final inside = Padding(
                    padding: const EdgeInsets.all(14),
                    child: SizedBox(
                      width: double.infinity,
                      child: _Quiet(child: card(task)),
                    ),
                  );
                  final piece = _Piece(
                    load: _loadOf(context, task),
                    focused: details.states.contains(WidgetState.focused),
                    padding: EdgeInsets.zero,
                    child: inside,
                  );
                  final touched =
                      details.isDragged ||
                      details.states.contains(WidgetState.hovered) ||
                      details.states.contains(WidgetState.focused);
                  return stage == Stage.done && !touched
                      ? Opacity(opacity: .7, child: piece)
                      : piece;
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The hours of a few days, each a strip as high as its hours, and the fuller the
/// day the more bands in it.
class _Days extends StatelessWidget {
  const _Days({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
    this.height = 132,
    this.figures = false,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;
  final double height;

  /// Whether each day's hours are written over it.
  final bool figures;

  @override
  Widget build(BuildContext context) {
    final c = context.polar.colors, w = context.words;
    final text = context.kit.text(context);
    final scale = weekScale(minutes);
    final most = minutes.fold(1, math.max);
    return Semantics(
      container: true,
      label: [
        label,
        for (final (i, name) in names.indexed)
          '$name ${w.duration(minutes[i])}',
      ].join(w.listSeparator),
      excludeSemantics: true,
      child: BarWords(
        words: w,
        names: names,
        minutes: minutes,
        style: text.small,
        figures: figures,
        builder: (hours) => SizedBox(
          height:
              height * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, name) in names.indexed)
                Expanded(
                  child: Column(
                    spacing: 8,
                    children: [
                      if (figures)
                        Text(
                          hours[i],
                          maxLines: 1,
                          softWrap: false,
                          style: text.small,
                        ),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, box) => Align(
                            alignment: Alignment.bottomCenter,
                            child: SizedBox(
                              width: 32,
                              height: math.max(
                                4,
                                box.maxHeight * minutes[i] / scale,
                              ),
                              child: minutes[i] == 0
                                  ? DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: c.rule,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    )
                                  : _Piece(
                                      load: minutes[i] / most,
                                      radius: context.polar.shapes.small,
                                      padding: EdgeInsets.zero,
                                      child: const SizedBox.expand(),
                                    ),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        name,
                        maxLines: 1,
                        softWrap: false,
                        style: i == today
                            ? text.small.copyWith(color: c.ink)
                            : text.small,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
