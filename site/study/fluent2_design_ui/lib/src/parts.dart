part of '../stint_fluent2_design.dart';

const _agentSigns = <String, IconData>{
  'quill': Fluent2Icons.edit,
  'tally': Fluent2Icons.dataBarVertical,
  'pin': Fluent2Icons.pin,
};

/// Every teammate has a hue of the avatars' own, the agents the brand's.
const _hues = <Fluent2Hue>[
  Fluent2Hue.cornflower,
  Fluent2Hue.pumpkin,
  Fluent2Hue.teal,
  Fluent2Hue.grape,
  Fluent2Hue.brass,
];

/// Every project has a sign and a hue.
const _projectTiles = <(IconData, Fluent2Hue)>[
  (Fluent2Icons.board, Fluent2Hue.teal),
  (Fluent2Icons.book, Fluent2Hue.forest),
  (Fluent2Icons.paintBrush, Fluent2Hue.pumpkin),
  (Fluent2Icons.location, Fluent2Hue.steel),
  (Fluent2Icons.print, Fluent2Hue.plum),
];

/// The signs and the hues a new project can have.
const _newTiles = <IconData>[
  Fluent2Icons.weatherSunny,
  Fluent2Icons.map,
  Fluent2Icons.camera,
  Fluent2Icons.color,
  Fluent2Icons.heart,
  Fluent2Icons.star,
  Fluent2Icons.news,
  Fluent2Icons.building,
];
const _newHues = <Fluent2Hue>[
  Fluent2Hue.lavender,
  Fluent2Hue.magenta,
  Fluent2Hue.marigold,
  Fluent2Hue.seafoam,
  Fluent2Hue.navy,
  Fluent2Hue.cranberry,
];

/// The sign and the hue of a [project].
(IconData, Fluent2Hue) _tileOf(BuildContext context, String project) {
  final at = math.max(0, everyProject.indexWhere((p) => p.id == project));
  return switch (context.crew.signOf(project)) {
    (:final sign, :final hue)? => (
      _newTiles[sign % _newTiles.length],
      _newHues[hue % _newHues.length],
    ),
    null => _projectTiles[at % _projectTiles.length],
  };
}

/// The full colour of a project's hue, for its mark alone.
Color _strong(BuildContext context, Fluent2Hue hue) {
  final s = context.t.sharedColors;
  return switch (hue) {
    Fluent2Hue.teal => s.paletteTealBorderActive,
    Fluent2Hue.forest => s.paletteForestBorderActive,
    Fluent2Hue.pumpkin => s.palettePumpkinBorderActive,
    Fluent2Hue.steel => s.paletteSteelBorderActive,
    Fluent2Hue.plum => s.palettePlumBorderActive,
    Fluent2Hue.lavender => s.paletteLavenderBorderActive,
    Fluent2Hue.magenta => s.paletteMagentaBorderActive,
    Fluent2Hue.marigold => s.paletteMarigoldBorderActive,
    Fluent2Hue.seafoam => s.paletteSeafoamBorderActive,
    Fluent2Hue.navy => s.paletteNavyBorderActive,
    _ => s.paletteCranberryBorderActive,
  };
}

/// The colour a teammate has in a bar and as a dot.
Color _shadeOf(BuildContext context, int i) {
  final s = context.t.sharedColors;
  final all = [
    s.paletteCornflowerBorderActive,
    s.palettePumpkinBorderActive,
    s.paletteTealBorderActive,
    s.paletteGrapeBorderActive,
    s.paletteMarigoldBorderActive,
    s.paletteSteelBorderActive,
    s.paletteMagentaBorderActive,
    s.paletteLightGreenBorderActive,
  ];
  return all[math.max(0, i) % all.length];
}

/// A teammate's picture: a person is round, with initials; an agent is square,
/// as an app is, with a sign, so that nobody takes one for the other.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 32}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 32}) : who = '';

  final String who;
  final int more;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = nameOnFace(context, who, more: more), sign = _agentSigns[who];
    final (ground, ink) = more > 0
        ? (context.colors.neutralBackground4, context.colors.neutralForeground3)
        : sign == null
        ? _hues[math.max(0, everybody.indexOf(who)) % _hues.length].of(
            context.t,
          )
        : (
            context.colors.brandBackground,
            context.colors.neutralForegroundOnBrand,
          );
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: ground,
              shape: sign == null ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: sign == null
                  ? null
                  : BorderRadius.circular(
                      cornerWith(context.corners, size < 28 ? 3 : 6),
                    ),
              // Fluent's stroke that only high contrast shows.
              border: Border.all(color: context.colors.transparentStroke),
            ),
            child: Center(
              child: sign == null
                  ? Text(
                      initialsOf(context.words.avatarName(name)),
                      textScaler: TextScaler.noScaling,
                      style: context.t.body1Strong.copyWith(
                        color: ink,
                        fontSize: size * .38,
                        height: 1,
                      ),
                    )
                  : Icon(sign, size: size * .56, color: ink),
            ),
          ),
        ),
      ),
    );
  }
}

/// A project's sign on its hue, small the hue alone.
class _ProjectMark extends StatelessWidget {
  const _ProjectMark(this.project, {this.small = false, this.size = 32});

  final String project;
  final bool small;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, hue) = _tileOf(context, project);
    return small
        ? Padding(
            // As wide as a small face, so that lists of both share their edges.
            padding: const EdgeInsets.all(7),
            child: SizedBox.square(
              dimension: 10,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _strong(context, hue),
                  borderRadius: BorderRadius.circular(
                    cornerWith(context.corners, 2),
                  ),
                ),
              ),
            ),
          )
        : Fluent2IconTile(Fluent2Icon(icon), hue: hue, size: size);
  }
}

/// A title over a part of a page.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.trailing, this.small = false});

  final String title;
  final Widget? trailing;
  final bool small;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    spacing: 8,
    children: [
      Flexible(
        child: Semantics(
          header: true,
          child: Text(
            title,
            style: small ? context.t.body1Strong : context.t.subtitle2,
          ),
        ),
      ),
      ?trailing,
    ],
  );
}

/// A button in words. In the bar over the pages it is as quiet as the others
/// there.
class _Act extends StatelessWidget {
  const _Act(
    this.label,
    this.onPressed, {
    this.act = StudioAct.plain,
    this.sign,
    this.wide = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final StudioAct act;
  final Widget? sign;
  final bool wide;

  @override
  Widget build(BuildContext context) => Fluent2Button(
    appearance: switch (act) {
      StudioAct.main => Fluent2ButtonAppearance.primary,
      StudioAct.quiet => Fluent2ButtonAppearance.subtle,
      _ => Fluent2ButtonAppearance.secondary,
    },
    danger: act == StudioAct.danger,
    size: _sizeOf(context),
    expand: wide,
    // The words say it.
    icon: sign == null ? null : ExcludeSemantics(child: sign),
    onPressed: onPressed,
    child: Text(label, textAlign: TextAlign.center),
  );
}

/// A key in a line of words: it has their size, and starts where they do.
class _WordKey extends StatelessWidget {
  const _WordKey(this.label, this.onPressed);

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Fluent2Pressable(
    onPressed: onPressed,
    radius: 2,
    builder: (context, states) => Text(
      label,
      style: context.kit
          .text(context)
          .quiet
          .copyWith(
            color: onPressed == null
                ? context.colors.neutralForegroundDisabled
                : context.colors.brandForegroundLink,
            decoration: states.contains(WidgetState.hovered)
                ? TextDecoration.underline
                : null,
          ),
    ),
  );
}

/// A finger has larger buttons than a pointer. In Fluent's design for phones all
/// sizes are a finger's.
Fluent2ButtonSize _sizeOf(BuildContext context) =>
    context.isPhone && !context.onMobile
    ? Fluent2ButtonSize.large
    : Fluent2ButtonSize.medium;

Fluent2InputSize _fieldOf(BuildContext context) =>
    context.isPhone && !context.onMobile
    ? Fluent2InputSize.large
    : Fluent2InputSize.medium;

/// A button with a sign for its words.
class _SignAct extends StatelessWidget {
  const _SignAct(
    this.sign,
    this.label,
    this.onPressed, {
    this.hint,
    this.badge,
  });

  final StudioSign sign;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;
  final (int, String)? badge;

  @override
  Widget build(BuildContext context) {
    final button = Fluent2Tooltip(
      message: hint ?? label,
      excludeFromSemantics: true,
      child: Fluent2IconButton(
        Fluent2Icon(_signs[sign]!),
        semanticLabel: label,
        size: _sizeOf(context),
        onPressed: onPressed,
      ),
    );
    return switch (badge) {
      (final count, final said) when count > 0 => Fluent2Badge(
        count,
        size: Fluent2BadgeSize.small,
        semanticLabel: said,
        child: button,
      ),
      _ => button,
    };
  }
}

/// What belongs together, on a plate with a hair round it.
class _Plate extends StatelessWidget {
  const _Plate({
    this.padding = EdgeInsets.zero,
    this.color,
    this.raised = false,
    required this.child,
  });

  final EdgeInsetsGeometry padding;
  final Color? color;

  /// Whether it is carried over the page.
  final bool raised;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.t.radiusLarge);
    return DecoratedBox(
      decoration: RawBoxDecoration(
        color: color ?? context.colors.neutralBackground1,
        borderRadius: radius,
        boxShadow: raised ? context.t.shadows.shadow16 : null,
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(color: context.colors.neutralStroke2),
          borderRadius: radius,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: StintRoom(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Rows under each other on one plate, a hair between them. What is no row of
/// its own is set [inset].
class _Rows extends StatelessWidget {
  const _Rows(this.rows, {this.inset = false});

  final List<Widget> rows;
  final bool inset;

  @override
  Widget build(BuildContext context) => _Plate(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed)
          _Ruled(
            first: i == 0,
            child: inset && row is! _Row
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 40),
                      child: Center(heightFactor: 1, child: row),
                    ),
                  )
                : row,
          ),
      ],
    ),
  );
}

/// A row with a hair over it, but for the [first].
class _Ruled extends StatelessWidget {
  const _Ruled({super.key, required this.first, required this.child});

  final bool first;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      border: first
          ? null
          : Border(top: BorderSide(color: context.colors.neutralStroke2)),
    ),
    child: child,
  );
}

/// What a press on [child] does. Its [label] is heard in the place of what it
/// shows.
class _Told extends StatelessWidget {
  const _Told({
    this.label,
    this.value,
    this.selected,
    this.checked,
    this.expanded,
    this.radius = 4,
    this.color = const Color(0x00000000),
    required this.onTap,
    required this.child,
  });

  final String? label, value;
  final bool? selected, checked, expanded;
  final double radius;
  final Color color;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => onTap == null
      ? MergeSemantics(
          child: Semantics(
            label: label,
            value: value,
            selected: selected,
            child: label == null ? child : ExcludeSemantics(child: child),
          ),
        )
      : Fluent2Pressable(
          onPressed: onTap,
          semanticLabel: label,
          value: value,
          selected: selected,
          checked: checked,
          expanded: expanded,
          radius: radius,
          padded: false,
          builder: (context, states) => DecoratedBox(
            decoration: BoxDecoration(
              color: states.contains(WidgetState.pressed)
                  ? Color.alphaBlend(
                      context.colors.subtleBackgroundPressed,
                      color,
                    )
                  : states.contains(WidgetState.hovered)
                  ? Color.alphaBlend(
                      context.colors.subtleBackgroundHover,
                      color,
                    )
                  : color,
              borderRadius: BorderRadius.circular(radius),
            ),
            child: child,
          ),
        );
}

/// A row of a list. The chosen one has the brand's mark at its start.
class _Row extends StatelessWidget {
  const _Row({
    super.key,
    this.leading,
    required this.title,
    this.titleLines = 2,
    this.facts,
    this.factLines,
    this.trailing,
    this.act,
    this.selected = false,
    this.lit = false,
    this.done,
    this.label,
    this.onPressed,
    this.onHold,
  });

  final Widget? leading;
  final String title;
  final int titleLines;
  final String? facts;
  final int? factLines;
  final Widget? trailing;

  /// A control at its end, no part of the row.
  final Widget? act;
  final bool selected;

  /// Whether Return takes it: as under the pointer, nothing is chosen yet.
  final bool lit;

  /// Whether a press checked it off; null where a press does something else.
  final bool? done;
  final String? label;
  final VoidCallback? onPressed, onHold;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors, text = context.kit.text(context);
    final act = this.act, gone = done ?? false;
    Widget words = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(16, 8, act == null ? 16 : 0, 8),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: context.isPhone ? 40 : 32),
        child: Row(
          spacing: 12,
          children: [
            if (leading case final leading?)
              onHold == null
                  ? leading
                  : Semantics(onLongPress: onHold, child: leading),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: titleLines,
                    overflow: TextOverflow.ellipsis,
                    style: text.row.copyWith(
                      color: gone ? colors.neutralForeground3 : null,
                      decoration: gone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (facts case final facts?)
                    Text(
                      facts,
                      maxLines: factLines ?? 3,
                      overflow: TextOverflow.ellipsis,
                      style: text.quiet,
                    ),
                ],
              ),
            ),
            ?trailing,
            // The control stands over the row.
            if (act != null) const StintRowSpace(),
          ],
        ),
      ),
    );
    if (selected) {
      words = Stack(
        children: [
          words,
          PositionedDirectional(
            start: 0,
            top: 8,
            bottom: 8,
            child: SizedBox(
              width: 3,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.compoundBrandBackground,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return StintWholeRow(
      child: StintRow(
        control: act == null
            ? null
            : Padding(
                // Dots end where the words would, their button past them; a face
                // is all there is of it, and a button with words keeps to the
                // card.
                padding: EdgeInsetsDirectional.only(
                  end: switch (act) {
                    GiveTo() => 16,
                    _Act() => 8,
                    _ when context.isPhone => 8,
                    _ => 2.5,
                  },
                ),
                child: act,
              ),
        row: onPressed == null
            ? words
            : _Told(
                label: label,
                selected: selected || lit ? true : null,
                checked: done,
                radius: 0,
                color: selected
                    ? colors.subtleBackgroundSelected
                    : lit
                    ? colors.subtleBackgroundHover
                    : const Color(0x00000000),
                onTap: onPressed,
                child: words,
              ),
      ),
    );
  }
}

/// The views of a page as tabs. On a phone they are one control as wide as it;
/// too many for the line, they are pulled along it.
class _Views extends StatelessWidget {
  const _Views(this.views);

  final StudioViews views;

  /// How much room the tabs of [views] need beside each other.
  static double widthOf(
    BuildContext context,
    StudioViews views, {
    required bool counted,
  }) {
    final style = context.t.body1Strong;
    final badge = MediaQuery.textScalerOf(context).scale(16) + 12;
    return [
      for (final i in views.names.indexed)
        widthOfAll(context, [_name(views, i.$1, counted: counted)], style) +
            26 +
            (views.badges.containsKey(i.$1) ? badge : 0),
    ].fold(0, (sum, width) => sum + width);
  }

  static TextSpan _name(StudioViews views, int i, {required bool counted}) =>
      TextSpan(
        text: views.names[i],
        children: [if (counted) TextSpan(text: '\u{a0}${views.counts![i]}')],
      );

  /// [t] without a line under a view at rest: Fluent has none there in high
  /// contrast either, where its other quiet edges are drawn.
  static Fluent2ThemeData _bare(Fluent2ThemeData t) =>
      t.colors.transparentStroke.a == 0
      ? t
      : t.copyWith(
          colors: Fluent2Colors.fromMap({
            ...t.colors.toMap(),
            'transparentStroke': const Color(0x00000000),
          }),
        );

  /// A view as it is heard: its name, and what is new in it.
  String _heard(BuildContext context, int i) =>
      [views.names[i], ?views.badges[i]?.$2].join(context.words.listSeparator);

  Widget _label(BuildContext context, int i, {required bool counted}) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Text.rich(_name(views, i, counted: counted), maxLines: 1),
      if (views.badges[i] case (final count, final said))
        Fluent2Badge(count, size: Fluent2BadgeSize.small, semanticLabel: said),
    ],
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final counted =
          views.counts != null &&
          widthOf(context, views, counted: true) <= box.maxWidth;
      final style = context.t.body1Strong, count = views.names.length;
      final badge = MediaQuery.textScalerOf(context).scale(16) + 8;
      if (context.isPhone &&
          [
            for (var i = 0; i < count; i++)
              widthOfAll(context, [_name(views, i, counted: false)], style) +
                  (views.badges.containsKey(i) ? badge : 0) +
                  20,
          ].every((width) => width <= box.maxWidth / count)) {
        return Fluent2SegmentedButton<int>(
          semanticLabel: views.label,
          size: Fluent2SegmentedButtonSize.large,
          style: const Fluent2Style(
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 6),
            ),
          ),
          expand: true,
          value: views.open,
          onChanged: (i) {
            if (i != views.open) views.onChanged(i);
          },
          segments: [
            for (var i = 0; i < count; i++)
              Fluent2ButtonSegment(
                i,
                _heard(context, i),
                labelWidget: _label(context, i, counted: false),
              ),
          ],
        );
      }
      // It scrolls by itself where it is wider than the page.
      return Fluent2Theme(
        data: _bare(context.t),
        child: Fluent2TabList.items(
          semanticLabel: views.label,
          selectedIndex: views.open,
          onChanged: (i) {
            if (i != views.open) views.onChanged(i);
          },
          items: [
            for (var i = 0; i < count; i++)
              Fluent2Tab(
                _heard(context, i),
                labelWidget: _label(context, i, counted: counted),
              ),
          ],
        ),
      );
    },
  );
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
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    SizedBox(
                      width: box.maxWidth * .4,
                      child: Text(
                        name,
                        style: text.reading.copyWith(color: text.quiet.color),
                      ),
                    ),
                    Expanded(
                      child: onPressed == null
                          ? Text(value, style: text.reading)
                          : Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Fluent2Link(
                                Text(value),
                                onPressed: onPressed,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A text field that starts with [value], or is the page's own [controller]'s.
class _Write extends StatefulWidget {
  const _Write({
    required this.label,
    required this.hint,
    required this.error,
    required this.unit,
    required this.controller,
    required this.value,
    required this.lines,
    required this.autofocus,
    required this.onChanged,
  });

  final String label;
  final String? hint, error, unit, value;
  final TextEditingController? controller;
  final int lines;
  final bool autofocus;
  final ValueChanged<String> onChanged;

  @override
  State<_Write> createState() => _WriteState();
}

class _WriteState extends State<_Write> {
  TextEditingController? own;

  @override
  void dispose() {
    own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller =
        widget.controller ??
        (own ??= TextEditingController(text: widget.value));
    return Fluent2FormField(
      labelText: widget.label,
      validationMessage: widget.error,
      child: widget.lines > 1
          ? Fluent2TextArea(
              controller: controller,
              hintText: widget.hint,
              size: _fieldOf(context),
              autofocus: widget.autofocus,
              onChanged: widget.onChanged,
            )
          : Fluent2TextField(
              controller: controller,
              hintText: widget.hint,
              size: _fieldOf(context),
              trailing: widget.unit == null
                  ? null
                  : Text(widget.unit!, style: context.kit.text(context).quiet),
              keyboardType: widget.unit == null ? null : TextInputType.number,
              autofocus: widget.autofocus,
              onChanged: widget.onChanged,
            ),
    );
  }
}

/// [child] under a label, with what is said beside it and what is wrong with it.
class _Labelled extends StatelessWidget {
  const _Labelled(this.label, this.child, {this.aside, this.error, this.role});

  final String label;
  final Widget child;
  final String? aside, error;
  final SemanticsRole? role;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    role: role,
    label: label,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: label, semanticsLabel: ''),
              if (aside != null)
                TextSpan(
                  text: '\u{2002}$aside',
                  style: TextStyle(color: context.kit.text(context).faint),
                ),
            ],
          ),
          style: context.t.body1,
        ),
        child,
        if (error case final error?)
          Text(
            error,
            style: context.t.caption1.c(context.kit.text(context).bad),
          ),
      ],
    ),
  );
}

/// A text with what went and what came in its place, line by line.
class _Change extends StatelessWidget {
  const _Change(this.lines);

  final List<RawCodeLine> lines;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors, style = context.t.body1;
    return ClipRRect(
      borderRadius: BorderRadius.circular(context.t.radiusMedium),
      child: ColoredBox(
        color: colors.neutralBackground3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final line in lines)
              ColoredBox(
                color: switch (line.change) {
                  RawLineChange.added => colors.statusSuccessBackground1,
                  RawLineChange.removed => colors.statusDangerBackground1,
                  _ => const Color(0x00000000),
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  child: Text(
                    line.text,
                    style: switch (line.change) {
                      RawLineChange.added => style.c(
                        colors.statusSuccessForeground1,
                      ),
                      RawLineChange.removed =>
                        style
                            .c(colors.statusDangerForeground1)
                            .copyWith(decoration: TextDecoration.lineThrough),
                      _ => style.c(colors.neutralForeground1),
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Whose hours went into something, in one bar; with a [legend] each part is
/// named under it.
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
    final colors = context.colors, text = context.kit.text(context);
    final sum = parts.fold(0.0, (sum, part) => sum + part.value);
    return RawPartsMeter(
      parts: parts,
      total: left == null ? null : sum + left!.$1,
      freeLabel: left?.$2,
      formatValue: (minutes) => say(minutes.round()),
      semanticLabel: label,
      builder: (context, details) {
        final all = [...details.parts, ?details.free];
        Color colorOf(int i) =>
            i < parts.length ? parts[i].color! : colors.neutralStroke2;
        final active = details.active;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RawPartsMeterBar(
              child: Padding(
                // More to point at than the bar itself.
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: SizedBox(
                  height: 8,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      cornerWith(context.corners, 4),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 2,
                      children: [
                        for (final (i, part) in all.indexed)
                          if (part.share > 0)
                            Expanded(
                              flex: math.max(1, (part.share * 1000).round()),
                              child: AnimatedOpacity(
                                opacity: active == null || active == i
                                    ? 1
                                    : .35,
                                duration: const Duration(milliseconds: 150),
                                child: ColoredBox(color: colorOf(i)),
                              ),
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
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      spacing: 8,
                      children: [
                        _Dot(colorOf(i)),
                        Expanded(child: Text(part.label, style: text.reading)),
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

class _Dot extends StatelessWidget {
  const _Dot(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 8,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(cornerWith(context.corners, 2)),
      ),
    ),
  );
}

/// The hours of a few days as columns, one of them [lit]. A press on a day lights
/// it, where the page listens.
class _Days extends StatelessWidget {
  const _Days({
    required this.label,
    required this.names,
    required this.minutes,
    required this.lit,
    this.spoken,
    this.onPressed,
  });

  final String label;
  final List<String> names;

  /// The names as a screen reader hears them.
  final List<String>? spoken;
  final List<int> minutes;
  final int lit;
  final ValueChanged<int>? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors, w = context.words;
    final most = math.max(1, minutes.fold(0, math.max));
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Row(
        children: [
          for (final (i, name) in names.indexed)
            Expanded(
              child: _Told(
                label: spoken?[i] ?? name,
                value: w.duration(minutes[i]),
                selected: onPressed == null ? null : i == lit,
                onTap: onPressed == null ? null : () => onPressed!(i),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    SizedBox(
                      height: 128,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: colors.neutralStroke1),
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            widthFactor: .56,
                            heightFactor: minutes[i] / most,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: i == lit
                                    ? colors.brandBackground
                                    : colors.brandStroke2,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(
                                    cornerWith(context.corners, 3),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        name,
                        maxLines: 1,
                        softWrap: false,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.fade,
                        style: i == lit
                            ? context.t.caption1Strong.c(
                                colors.brandForeground1,
                              )
                            : context.t.caption1.c(colors.neutralForeground3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// How much of a budget is gone; what goes over it has a colour of its own.
class _Spent extends StatelessWidget {
  const _Spent(this.spent, {required this.of});

  final int spent, of;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final whole = math.max(1, math.max(spent, of));
    return ExcludeSemantics(
      child: SizedBox(
        height: 4,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 2,
          children: [
            for (final (part, color) in [
              (math.min(spent, of), colors.compoundBrandBackground),
              (math.max(0, spent - of), colors.statusDangerBackground3),
              (math.max(0, of - spent), colors.neutralBackground6),
            ])
              if (part > 0)
                Expanded(
                  flex: math.max(1, part * 1000 ~/ whole),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

/// A slider whose handle rests where it was let go, though the page keeps a
/// rounded value: a key moves it by less than the page's own step.
class _Slides extends StatefulWidget {
  const _Slides({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.say,
    required this.onChanged,
  });

  final String label;
  final double value, min, max;
  final String Function(double value) say;
  final ValueChanged<double> onChanged;

  @override
  State<_Slides> createState() => _SlidesState();
}

class _SlidesState extends State<_Slides> {
  late double at = widget.value;

  @override
  void didUpdateWidget(_Slides old) {
    super.didUpdateWidget(old);
    if ((widget.value - at).abs() > .5) at = widget.value;
  }

  @override
  Widget build(BuildContext context) => Fluent2Slider(
    semanticLabel: widget.label,
    value: at,
    min: widget.min,
    max: widget.max,
    valueLabel: widget.say,
    onChanged: (value) {
      setState(() => at = value);
      widget.onChanged(value);
    },
  );
}
