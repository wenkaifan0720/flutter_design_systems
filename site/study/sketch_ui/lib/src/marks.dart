part of '../stint_sketch.dart';

extension _Look on BuildContext {
  /// The app round the page, as Sketch has it.
  _WorkspaceState get book => host as _WorkspaceState;
  SketchColors get inks => sketchTheme.colors;
}

/// The marker one goes over what is open or chosen with.
Color _markerOf(BuildContext context) =>
    context.inks.accent.withValues(alpha: .15);

/// The [i]th pencil of the box, for a teammate or a project.
Color _pencilAt(BuildContext context, int i) {
  final c = context.inks;
  final box = [
    c.accent,
    c.danger,
    c.success,
    c.warning,
    c.info,
    SketchColors.mix(c.danger, .5, c.accent),
    SketchColors.mix(c.warning, .5, c.success),
    c.pencil,
  ];
  return box[math.max(0, i) % box.length];
}

/// Whose pencil it is: round their face and in a bar.
Color _pencilOf(BuildContext context, String who) =>
    _pencilAt(context, everybody.indexOf(who));

const _agentSigns = <String, IconData>{
  'quill': LucideIcons.feather,
  'tally': LucideIcons.tally5,
  'pin': LucideIcons.pin,
};

/// A teammate's face: a person's in a circle of their own colour, an agent's in
/// dashes, as everything of theirs is.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '';

  final String who;
  final int more;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme, c = t.colors;
    final name = nameOnFace(context, who, more: more), sign = _agentSigns[who];
    final pencil = _pencilOf(context, who);
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: sign == null
            ? SketchAvatar(
                name: context.words.avatarName(name),
                size: size,
                style: SketchStyle(
                  backgroundColor: WidgetStatePropertyAll(
                    SketchColors.mix(pencil, .13, c.surface),
                  ),
                  sideColor: WidgetStatePropertyAll(pencil),
                ),
              )
            : SizedBox.square(
                dimension: size,
                child: CustomPaint(
                  painter: SketchDashedBox(
                    color: c.pencil,
                    stroke: size < 30 ? 1.3 : 1.6,
                    roughness: t.effects.line,
                    fill: c.surface,
                    seed: 0x3a + who.length,
                    round: true,
                  ),
                  child: Center(
                    child: SketchIcon(sign, size: size * .54, color: c.text),
                  ),
                ),
              ),
      ),
    );
  }
}

/// A sign in a small box of its own.
class _Box extends StatelessWidget {
  const _Box(this.icon, {this.color, this.size = 36});

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme, c = t.colors, ink = color ?? c.pencil;
    return SizedBox.square(
      dimension: size,
      child: SketchFrame(
        seed: 0x2c1,
        decoration: SketchDecoration(
          fill: SketchColors.mix(ink, .13, c.surface),
          edge: ink,
          stroke: size < 30 ? 1.3 : t.stroke,
        ),
        child: Center(
          child: SketchIcon(
            icon,
            size: size * .54,
            color: color == null ? c.text : ink,
          ),
        ),
      ),
    );
  }
}

const _projectIcons = [
  LucideIcons.panelsTopLeft,
  LucideIcons.bookOpen,
  LucideIcons.shapes,
  LucideIcons.signpost,
  LucideIcons.printer,
];

/// The signs a new project can have.
const _projectSigns = [
  LucideIcons.leaf,
  LucideIcons.map,
  LucideIcons.camera,
  LucideIcons.palette,
  LucideIcons.bird,
  LucideIcons.trees,
  LucideIcons.megaphone,
  LucideIcons.store,
];

/// A project's sign and its pencil.
(IconData, Color) _projectOf(BuildContext context, String project) =>
    switch (context.crew.signOf(project)) {
      (:final sign, :final hue)? => (
        _projectSigns[sign],
        _pencilAt(context, hue),
      ),
      null => () {
        final i = math.max(0, everyProject.indexWhere((p) => p.id == project));
        // Green, blue and orange, as the three of the study are everywhere.
        const hues = [2, 0, 3, 5, 4];
        return (_projectIcons[i], _pencilAt(context, hues[i % hues.length]));
      }(),
    };

class _ProjectMark extends StatelessWidget {
  const _ProjectMark(this.project, {this.small = false});

  final String project;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _projectOf(context, project);
    return _Box(icon, color: color, size: small ? 26 : 36);
  }
}

/// Gone over with [color], and drawn round while it has the [focused] keys.
class _Marked extends StatelessWidget {
  const _Marked({
    required this.color,
    this.focused = false,
    required this.child,
  });

  final Color? color;
  final bool focused;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme;
    return CustomPaint(
      foregroundPainter: focused
          ? SketchDecorationPainter(
              decoration: SketchDecoration(
                edge: t.colors.accent,
                stroke: t.stroke,
                emphasis: 1,
              ),
              seed: 0xf0c,
              textDirection: Directionality.of(context),
              effects: t.effects,
              pen: t.pen,
            )
          : null,
      child: SketchHandHighlight(color: color, child: child),
    );
  }
}

/// What is pressed as a whole: a line, a face, a name.
class _Press extends StatelessWidget {
  const _Press({
    super.key,
    required this.onPressed,
    this.label,
    this.selected = false,
    this.checked,
    this.expanded,
    this.role = RawButtonRole.button,
    required this.child,
  });

  final VoidCallback? onPressed;
  final String? label;
  final bool selected;
  final bool? checked, expanded;
  final RawButtonRole role;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.inks;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      semanticSelected: selected ? true : null,
      checked: checked,
      expanded: expanded,
      role: role,
      excludeSemantics: label != null,
      builder: (context, states, _) => _Marked(
        focused: states.contains(WidgetState.focused),
        color: states.contains(WidgetState.pressed)
            ? c.pressOverlay
            : selected
            ? _markerOf(context)
            : states.contains(WidgetState.hovered)
            ? c.hoverOverlay
            : null,
        child: child,
      ),
    );
  }
}

/// A sign one presses, its words beside it under a pointer.
class _IconAct extends StatelessWidget {
  const _IconAct({
    required this.icon,
    required this.label,
    required this.act,
    this.hint,
    this.badge,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback? act;
  final (int, String)? badge;

  @override
  Widget build(BuildContext context) => SketchTooltip(
    message: hint ?? label,
    child: SketchIconButton(
      icon: switch (badge) {
        (final count, final said) when count > 0 => SketchBadge(
          count: count,
          semanticLabel: said,
          child: SketchIcon(icon),
        ),
        _ => SketchIcon(icon),
      },
      semanticLabel: label,
      onPressed: act,
    ),
  );
}

/// The corners of a field in the style worn: a line of field and key share them.
BorderRadiusDirectional _cornersOf(BuildContext context) {
  final t = context.sketchTheme;
  return t.radiiFor(
    const RawCorners.all(RawCorner.small),
    Size(64, t.metrics.fieldHeight),
  );
}

/// The key after a talk's field, as high as the field: [main] once there are
/// words to send.
class _FieldKey extends StatelessWidget {
  const _FieldKey({
    required this.icon,
    required this.label,
    required this.act,
    required this.main,
  });

  final IconData icon;
  final String label;
  final VoidCallback? act;
  final bool main;

  /// A field's height, which grows with the reader's text.
  static double heightOf(BuildContext context) => math.max(
    context.sketchTheme.metrics.fieldHeight,
    MediaQuery.textScalerOf(context).scale(24) + 24,
  );

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme, c = t.colors;
    final ink = act == null
        ? c.disabledText
        : main
        ? c.onAccent
        : c.text;
    return SketchTooltip(
      message: label,
      child: _Press(
        onPressed: act,
        label: label,
        child: SizedBox.square(
          dimension: heightOf(context),
          child: SketchFrame(
            seed: 0x5e4d,
            decoration: SketchDecoration(
              fill: act == null
                  ? c.disabledFill
                  : main
                  ? c.accent
                  : c.surface,
              edge: act == null
                  ? c.disabledLine
                  : main
                  ? c.accent
                  : c.pencil,
              stroke: t.stroke,
              radii: _cornersOf(context),
            ),
            child: Center(child: SketchIcon(icon, size: 20, color: ink)),
          ),
        ),
      ),
    );
  }
}

/// Moves a sign to the end of its line by what it keeps free round itself, so
/// that the sign ends there, not its room. A [StintRoom] round the line hears a
/// press past it.
class _ToEdge extends StatelessWidget {
  const _ToEdge({required this.child});

  final Widget child;

  static const by = 12.0;

  @override
  Widget build(BuildContext context) => context.kit.toEdge(context, by, child);
}

/// How much is new.
class _Count extends StatelessWidget {
  const _Count(this.count, {this.label});

  final int count;

  /// The same in words.
  final String? label;

  @override
  Widget build(BuildContext context) =>
      SketchBadge(count: count, semanticLabel: label);
}

/// Something waits there: the page says what.
class _Spot extends StatelessWidget {
  const _Spot();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 9,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.inks.danger,
        shape: BoxShape.circle,
        border: Border.all(color: context.inks.paper, width: 1.2),
      ),
    ),
  );
}

/// What a part of a page is written on.
enum _GroundKind {
  /// The page itself.
  page,

  /// Its margin, or a sheet that has risen: narrower, its headings smaller.
  margin,

  /// A loose sheet with an edge of its own.
  sheet,
}

class _Ground extends InheritedWidget {
  const _Ground(this.kind, {required super.child});

  final _GroundKind kind;

  static _GroundKind of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Ground>()?.kind ??
      _GroundKind.page;

  @override
  bool updateShouldNotify(_Ground old) => kind != old.kind;
}

/// A title over a part of a page with a line drawn under it, and what stands at
/// its end.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.end});

  final String title;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          // A sign at a heading's end makes it no higher than its neighbour.
          constraints: const BoxConstraints(minHeight: 36),
          child: Row(
            spacing: SketchSpacing.medium,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: _Ground.of(context) == _GroundKind.margin
                        ? t.textTheme.title
                        : t.textTheme.headline,
                  ),
                ),
              ),
              if (end case final end?)
                DefaultTextStyle.merge(
                  style: t.textTheme.bodySmall,
                  child: end,
                ),
            ],
          ),
        ),
        SketchRule(
          color: t.colors.pencil,
          width: 1.4,
          seed: title.length,
          child: const SizedBox(height: 4, width: double.infinity),
        ),
      ],
    );
  }
}

/// A part of a page under its title.
class _Section extends StatelessWidget {
  const _Section(this.title, {this.end, required this.child});

  final String title;
  final Widget? end;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Heading(title, end: end),
      const SizedBox(height: SketchSpacing.medium),
      child,
    ],
  );
}

/// The corners of a sheet, a card's in the style that is on.
BorderRadiusDirectional _sheetCornersOf(BuildContext context) => context
    .sketchTheme
    .radiiFor(const RawCorners.all(RawCorner.medium), const Size(320, 120));

/// A sheet with an edge: in pen, or [pencilled] in dashes while it only is a
/// suggestion. [kept], somebody has gone over it.
class _Sheet extends StatelessWidget {
  const _Sheet({
    this.padding = const EdgeInsets.all(SketchSpacing.regular),
    this.pencilled = false,
    this.kept = false,
    this.seed = 0x5ee7,
    required this.child,
  });

  final EdgeInsetsGeometry padding;
  final bool pencilled, kept;
  final int seed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme, c = t.colors;
    final body = StintRoom(
      padding: padding,
      child: _Ground(_GroundKind.sheet, child: child),
    );
    if (pencilled && !kept) {
      return CustomPaint(
        painter: SketchDashedBox(
          color: c.pencil,
          stroke: t.stroke,
          roughness: t.effects.line,
          fill: c.surface,
          seed: seed,
          radii: _sheetCornersOf(context),
        ),
        child: body,
      );
    }
    return SketchFrame(
      seed: seed,
      decoration: SketchDecoration(
        fill: c.surface,
        edge: kept ? c.accent : c.pencil,
        emphasis: kept ? 1 : 0,
        stroke: t.stroke,
        wobbleScale: 1.1,
        radii: _sheetCornersOf(context),
      ),
      child: body,
    );
  }
}

/// A row of a list: a picture, words, and what stands at its end. Under the
/// pointer it is gone over past the words at either side.
class _Row extends StatelessWidget {
  const _Row({
    super.key,
    this.leading,
    this.trailing,
    this.act,
    this.selected = false,
    required this.onPressed,
    required this.child,
  });

  final Widget? leading, trailing;

  /// A key at the row's end, with its own press.
  final Widget? act;
  final bool selected;
  final VoidCallback? onPressed;
  final Widget child;

  static const reach = SketchSpacing.medium;

  @override
  Widget build(BuildContext context) {
    // Large words need the end's room.
    final under = trailing != null && context.isPhone && largeText(context);
    final line = Padding(
      padding: const EdgeInsets.symmetric(horizontal: reach, vertical: 10),
      child: Row(
        spacing: SketchSpacing.medium,
        children: [
          if (leading case final leading?)
            // Marks of any size stand on one line, and the words after them.
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 36),
              child: Center(widthFactor: 1, child: leading),
            ),
          Expanded(
            child: under
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: SketchSpacing.tight,
                    children: [child, trailing!],
                  )
                : child,
          ),
          if (!under) ?trailing,
          if (act != null) const StintRowSpace(),
        ],
      ),
    );
    return StintRow(
      reach: const EdgeInsets.symmetric(horizontal: reach),
      // A face and a button with words end where the row does; a sign, not the
      // room round it.
      past: act is GiveTo || act is SketchButton ? 0 : _ToEdge.by,
      control: act,
      row: onPressed == null
          ? MergeSemantics(child: line)
          : _Press(onPressed: onPressed, selected: selected, child: line),
    );
  }
}

/// Words over quieter ones.
class _TwoLines extends StatelessWidget {
  const _TwoLines(this.first, this.second, {this.lines = 2, this.under});

  final String first;
  final String? second;
  final int lines;
  final int? under;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          first,
          maxLines: lines,
          overflow: TextOverflow.ellipsis,
          style: text.row,
        ),
        if (second case final second?)
          Text(
            second,
            maxLines: under ?? 3,
            overflow: TextOverflow.ellipsis,
            style: text.quiet,
          ),
      ],
    );
  }
}

/// A few days' minutes as hatched columns, how many over each; an empty day is a
/// line. With [onPressed] a day can be picked.
class _DayBars extends StatelessWidget {
  const _DayBars({
    required this.label,
    required this.names,
    required this.minutes,
    required this.lit,
    this.height = 96,
    this.onPressed,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;

  /// The day that is lit.
  final int lit;
  final double height;
  final ValueChanged<int>? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme, c = t.colors, w = context.words;
    final most = math.max(1, minutes.reduce(math.max));
    final quiet = t.textTheme.bodySmall;
    // Where one figure needs to be smaller, all of them are.
    double widestOf(Iterable<String> words) => [
      for (final word in words)
        widthOfAll(context, [TextSpan(text: word)], quiet),
    ].reduce(math.max).ceilToDouble();
    final figures = widestOf([
      for (final day in minutes) day == 0 ? '' : w.hours(day),
    ]);
    final days = widestOf(names);
    Widget fitted(String word, double width, {Color? color}) => FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: width,
        child: Text(
          word,
          maxLines: 1,
          softWrap: false,
          textAlign: TextAlign.center,
          style: quiet.copyWith(color: color),
        ),
      ),
    );
    Widget column(int i) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        fitted(minutes[i] == 0 ? '' : w.hours(minutes[i]), figures),
        const SizedBox(height: SketchSpacing.tight),
        if (minutes[i] == 0)
          SketchRule(
            color: c.pencil,
            seed: i,
            child: const SizedBox(height: 4, width: double.infinity),
          )
        else
          SizedBox(
            height: math.max(8, height * minutes[i] / most),
            child: SketchFrame(
              seed: 0x6a2 + i,
              decoration: SketchDecoration(
                fill: c.surface,
                edge: i == lit ? c.accent : c.pencil,
                hatch: i == lit ? c.accent : c.pencil.withValues(alpha: .45),
                stroke: t.stroke,
              ),
            ),
          ),
        const SizedBox(height: SketchSpacing.tight),
        fitted(names[i], days, color: i == lit ? c.accent : null),
      ],
    );
    String said(int i) => '${names[i]} ${w.duration(minutes[i])}';
    final bars = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: SketchSpacing.small,
      children: [
        for (var i = 0; i < minutes.length; i++)
          Expanded(
            child: onPressed == null
                ? column(i)
                : _Press(
                    onPressed: () => onPressed!(i),
                    label: said(i),
                    child: column(i),
                  ),
          ),
      ],
    );
    return Semantics(
      container: onPressed != null,
      explicitChildNodes: onPressed != null,
      image: onPressed == null ? true : null,
      excludeSemantics: onPressed == null,
      label: onPressed != null
          ? label
          : [
              label,
              for (var i = 0; i < minutes.length; i++) said(i),
            ].join(w.listSeparator),
      child: bars,
    );
  }
}

/// Names and what they are, in two columns.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context);
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (name, value, onPressed) in terms)
            () {
              final line = Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  spacing: SketchSpacing.medium,
                  children: [
                    SizedBox(
                      width: box.maxWidth * .4,
                      child: Text(name, style: text.quiet),
                    ),
                    Expanded(
                      child: Text(
                        value,
                        style: text.row.copyWith(
                          color: onPressed == null ? null : context.inks.accent,
                          decoration: onPressed == null
                              ? null
                              : TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              );
              return onPressed == null
                  ? MergeSemantics(child: line)
                  : _Press(
                      onPressed: onPressed,
                      label: '$name, $value',
                      child: line,
                    );
            }(),
        ],
      ),
    );
  }
}

/// A page's figures beside each other, or on a phone one under the other.
class _Figures extends StatelessWidget {
  const _Figures(this.figures);

  final List<StudioFigure> figures;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme, w = context.words;
    Widget figure(StudioFigure figure) => MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(figure.label, style: t.textTheme.bodySmall),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              figure.value ?? w.duration(figure.minutes!),
              maxLines: 1,
              style: t.textTheme.display,
            ),
          ),
          if (figure.change != 0)
            Facts([
              [
                figure.change > 0 ? '+' : '−',
                w.duration(figure.change.abs()),
                if (figure.beside case final beside?) ' $beside',
              ].join(),
            ])
          else if (figure.note case final note?)
            Facts([note]),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        return width >= 560
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 28,
                children: [
                  for (final one in figures) Expanded(child: figure(one)),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: SketchSpacing.medium,
                children: [
                  for (final (i, one) in figures.indexed) ...[
                    if (i > 0) const SketchDivider(),
                    figure(one),
                  ],
                ],
              );
      },
    );
  }
}

/// Whose hours went into something, in one hatched bar; with a [legend] each part
/// is named under it.
class _HoursBar extends StatelessWidget {
  const _HoursBar({
    required this.label,
    required this.say,
    required this.parts,
    required this.left,
    required this.legend,
  });

  final String label;
  final String Function(int minutes) say;
  final List<RawMeterPart> parts;
  final (int, String)? left;
  final bool legend;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme,
        c = t.colors,
        text = context.kit.text(context);
    final sum = parts.fold(0.0, (sum, part) => sum + part.value);
    return RawPartsMeter(
      parts: parts,
      total: left == null ? null : sum + left!.$1,
      freeLabel: left?.$2,
      formatValue: (minutes) => say(minutes.round()),
      semanticLabel: label,
      builder: (context, details) {
        final all = [...details.parts, ?details.free];
        Color? colorOf(int i) => i < parts.length ? parts[i].color : null;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RawPartsMeterBar(
              child: SizedBox(
                height: 22,
                child: SketchFrame(
                  seed: 0xba5,
                  decoration: SketchDecoration(
                    fill: c.surface,
                    edge: c.pencil,
                    stroke: t.stroke,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 2,
                      children: [
                        for (final (i, part) in all.indexed)
                          if (part.share > 0)
                            Expanded(
                              flex: math.max(1, (part.share * 1000).round()),
                              child: switch (colorOf(i)) {
                                null => const SizedBox(),
                                final color => SketchFrame(
                                  seed: 0xba6 + i,
                                  decoration: SketchDecoration(
                                    fill: SketchColors.mix(
                                      color,
                                      details.active == i ? .4 : .16,
                                      c.surface,
                                    ),
                                    hatch: color,
                                  ),
                                ),
                              },
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (legend)
              for (final (i, part) in all.indexed)
                RawPartsMeterItem(
                  index: i,
                  child: Padding(
                    padding: const EdgeInsets.only(top: SketchSpacing.small),
                    child: Row(
                      spacing: SketchSpacing.small,
                      children: [
                        _Swatch(colorOf(i)),
                        Expanded(child: Text(part.label, style: text.row)),
                        Text(part.valueText, style: text.small),
                      ],
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

/// A colour of a bar, as a small hatched box beside its name.
class _Swatch extends StatelessWidget {
  const _Swatch(this.color);

  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 12,
    child: SketchFrame(
      seed: 0xba9,
      decoration: SketchDecoration(
        edge: color ?? context.inks.pencil,
        hatch: color,
        stroke: 1.2,
      ),
    ),
  );
}

/// A page's views as tabs on a line; on a phone they share its width.
class _Tabs<T> extends StatelessWidget {
  const _Tabs({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.tabs,
  });

  final String label;
  final T value;
  final ValueChanged<T> onChanged;

  /// Each view, its name, and how much is new there and the same in words.
  final List<(T, String, (int, String)?)> tabs;

  @override
  Widget build(BuildContext context) {
    Widget bar(double? room) => SketchTabBar<T>(
      semanticLabel: label,
      value: value,
      onChanged: onChanged,
      style: room == null
          ? null
          : SketchStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: room, vertical: 6),
              ),
            ),
      tabs: [
        for (final (value, name, news) in tabs)
          SketchSegment(
            value: value,
            label: name,
            badge: switch (news) {
              (final count, _) => _Count(count),
              null => null,
            },
            semanticLabel: switch (news) {
              (_, final said) => '$name${context.words.listSeparator}$said',
              null => name,
            },
          ),
      ],
    );
    if (!context.isPhone) return bar(null);
    final style = context.sketchTheme.textTheme.label;
    return LayoutBuilder(
      builder: (context, box) {
        // A badge and the gap before it.
        const badge = 30.0;
        final names = [
          for (final (_, name, news) in tabs)
            widthOfAll(context, [TextSpan(text: name)], style).ceilToDouble() +
                (news == null ? 0 : badge),
        ].fold(0.0, (sum, width) => sum + width);
        final room = (box.maxWidth - names - 1) / (2 * tabs.length);
        return bar(math.max(SketchSpacing.small, room));
      },
    );
  }
}

/// How far a project is: its steps ticked off one by one.
class _Steps extends StatelessWidget {
  const _Steps(this.names, {required this.now});

  final List<String> names;
  final int now;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme.textTheme;
    return Semantics(
      label: names[now],
      value: '${now + 1} / ${names.length}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          for (final (i, name) in names.indexed)
            Row(
              spacing: SketchSpacing.medium,
              children: [
                _Tick(i < now, size: 20),
                Flexible(
                  child: SketchHandHighlight(
                    color: i == now ? _markerOf(context) : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(name, style: i > now ? t.bodySmall : t.body),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Round lines that unfold: they keep a little free at either side, which goes
/// over the page's margin, so that their words begin and end where the line over
/// them does.
class _Unfolding extends StatelessWidget {
  const _Unfolding({required this.child});

  final Widget child;

  /// Without lines of their own between them.
  static const style = SketchStyle(
    side: WidgetStatePropertyAll(BorderSide.none),
  );

  static const _by = SketchSpacing.small;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => OverflowBox(
      fit: OverflowBoxFit.deferToChild,
      minWidth: box.maxWidth + 2 * _by,
      maxWidth: box.maxWidth + 2 * _by,
      child: child,
    ),
  );
}
