part of '../stint_cyberdeck.dart';

/// The studio's own projects: a sign and a colour each.
const _projectSigns = [
  LucideIcons.palette,
  LucideIcons.bookOpen,
  LucideIcons.brush,
  LucideIcons.signpost,
  LucideIcons.image,
];

/// The signs a new project can have.
const _newProjectSigns = [
  LucideIcons.star,
  LucideIcons.globe,
  LucideIcons.store,
  LucideIcons.bell,
  LucideIcons.puzzle,
  LucideIcons.calendar,
  LucideIcons.map,
  LucideIcons.layoutGrid,
];

/// The deck's own set of lit colours and, for a pale page, deeper ones. Yellow is
/// left to what one presses and to Maya's own wire.
const _litColors = [
  Color(0xFF2FE3FF),
  Color(0xFFFF5CCB),
  Color(0xFF4DF0A0),
  Color(0xFFFF9A4D),
  Color(0xFFAE97FF),
  Color(0xFFFF6E7F),
  Color(0xFF35DCC0),
  Color(0xFFE3C46A),
];
const _deepColors = [
  Color(0xFF0A6E85),
  Color(0xFFB8127F),
  Color(0xFF16734A),
  Color(0xFFA84A08),
  Color(0xFF5B3FC4),
  Color(0xFFB92A3C),
  Color(0xFF0B7568),
  Color(0xFF7A5C00),
];

Color _inkAt(BuildContext context, int at) =>
    (context.isDark ? _litColors : _deepColors)[at % _litColors.length];

/// Where each teammate's colour stands in the set. Maya's is the deck's own.
const _faceInks = {
  'sam': 3,
  'noor': 4,
  'inez': 2,
  'leo': 6,
  'quill': 0,
  'tally': 7,
  'pin': 1,
};

Color _faceColor(BuildContext context, String who) =>
    who == 'maya' ? context.colors.fill : _inkAt(context, _faceInks[who]!);

/// Each agent's sign for what it does.
const _agentSigns = {
  'quill': LucideIcons.pencil,
  'tally': LucideIcons.hourglass,
  'pin': LucideIcons.signpost,
};

int _indexOf(String project) =>
    math.max(0, everyProject.indexWhere((p) => p.id == project));

Color _projectColor(BuildContext context, String project) =>
    _inkAt(context, context.crew.signOf(project)?.hue ?? _indexOf(project));

/// A sign on a plate cut at its corners, both in one colour: a node of the net.
class _Tile extends StatelessWidget {
  const _Tile(this.icon, {required this.color, this.size = 36, this.label});

  final IconData icon;
  final Color color;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    image: label != null,
    child: SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: Color.alphaBlend(
            color.withValues(alpha: .14),
            context.colors.surface,
          ),
          shape: _cut(
            context,
            size * .22,
          ).copyWith(side: BorderSide(color: color, width: 1.5)),
        ),
        child: Icon(icon, size: size * .52, color: color),
      ),
    ),
  );
}

/// An outline cut at its corners by [legs], as far as the theme cuts any.
OutlinedBorder _cut(BuildContext context, double legs) =>
    cyberdeckCut(context.look, RawCorner.small, cut: legs).border;

/// A project's sign in its colour.
class _ProjectTile extends StatelessWidget {
  const _ProjectTile(this.project, {this.size = 27});

  final String project;
  final double size;

  @override
  Widget build(BuildContext context) => _Tile(
    switch (context.crew.signOf(project)) {
      (:final sign, hue: _)? => _newProjectSigns[sign],
      null => _projectSigns[_indexOf(project)],
    },
    color: _projectColor(context, project),
    size: size,
  );
}

/// The colour of a part of a bar: a teammate's, a project's or the next one.
Color _shadeOf(BuildContext context, StudioShare share, int at) =>
    switch (share) {
      StudioShare(:final who?) => _faceColor(context, who),
      StudioShare(:final project?) => _projectColor(context, project),
      _ => _inkAt(context, at),
    };

/// A teammate's picture: a person's initials on a block of their colour, an
/// agent's sign on a plate that is only outlined in its own.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36});

  final String who;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = context.crew.c.personName(who), sign = _agentSigns[who];
    final color = _faceColor(context, who), c = context.colors;
    return sign == null
        ? CyberdeckAvatar(
            size: size,
            semanticLabel: name,
            initials: initialsOf(context.words.avatarName(name)),
            style: CyberdeckStyle(
              backgroundColor: WidgetStatePropertyAll(color),
              foregroundColor: WidgetStatePropertyAll(
                who == 'maya'
                    ? c.onFill
                    : context.isDark
                    ? c.background
                    : c.raised,
              ),
              sideColor: WidgetStatePropertyAll(
                who == 'maya' ? c.fillEdge : color,
              ),
            ),
          )
        // Square, however little room it has.
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: _Tile(
              sign,
              size: _grown(context, size),
              label: name,
              color: color,
            ),
          );
  }
}

/// A node of a wire.
class _Diamond extends StatelessWidget {
  const _Diamond(this.size, {required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: color,
        shape: BeveledRectangleBorder(
          borderRadius: BorderRadius.circular(size / 2),
        ),
      ),
    ),
  );
}

/// A plate cut at its corners.
class _Plate extends StatelessWidget {
  const _Plate({this.color, this.edge, this.weight, required this.child});

  final Color? color, edge;
  final double? weight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = context.look, c = context.colors;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: color ?? c.surface,
        shape: cyberdeckBorder(look, RawCorner.medium).copyWith(
          side: BorderSide(
            color: edge ?? c.edge.withValues(alpha: .7),
            width: weight ?? look.stroke,
          ),
        ),
      ),
      child: child,
    );
  }
}

/// The keyboard's focus on a part of Stint's own: the corners the look marks its
/// own parts with, over what is in it, so that a face or a chosen row's plate
/// doesn't hide them.
class _Pips extends StatelessWidget {
  const _Pips(
    this.states, {
    this.legs = 6,
    this.inside = false,
    this.on,
    required this.child,
  });

  final Set<WidgetState> states;

  /// How far its corners are cut.
  final double legs;

  /// Within it, for rows that touch.
  final bool inside;

  /// The colour it lies on, where that is not the page's.
  final Color? on;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CyberdeckPips(
      shown: states.contains(WidgetState.focused),
      color: c.focus,
      onSurfaceColor: switch (on) {
        final on? => cyberdeckFocusColorOn(c, on),
        null => null,
      },
      border: _cut(context, legs),
      spec: inside ? CyberdeckPipSpec.row : CyberdeckPipSpec.cut(legs),
      child: child,
    );
  }
}

/// What is pressed without being a button of the look: lit under a pointer and
/// a finger, its corners marked for the keyboard.
class _Lit extends StatelessWidget {
  const _Lit(this.states, {this.row = false, this.on, required this.child});

  final Set<WidgetState> states;

  /// One of several that touch.
  final bool row;

  /// See [_Pips.on].
  final Color? on;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.text.withValues(
          alpha: states.contains(WidgetState.pressed)
              ? .12
              : states.contains(WidgetState.hovered)
              ? .06
              : 0,
        ),
        shape: _cut(context, 6),
      ),
      child: _Pips(states, inside: row, on: on, child: child),
    );
  }
}

/// A button with a sign for its words, which stand beside it under a pointer.
class _Tool extends StatelessWidget {
  const _Tool(
    this.icon, {
    required this.label,
    required this.onPressed,
    this.hint,
    this.outlined = false,
    this.narrow = false,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;
  final bool outlined;

  /// Whether its slot is as narrow as its face, beside something else.
  final bool narrow;

  @override
  Widget build(BuildContext context) => CyberdeckTooltip(
    message: hint ?? label,
    child: CyberdeckIconButton(
      icon: Icon(icon),
      semanticLabel: label,
      outlined: outlined,
      style: narrow
          ? const CyberdeckStyle(
              minimumSize: WidgetStatePropertyAll(Size.square(34)),
              tapTargetSize: Size(34, 44),
            )
          : null,
      onPressed: onPressed,
    ),
  );
}

/// How many wait behind a sign, at its corner. Its words say it.
class _Counted extends StatelessWidget {
  const _Counted(this.count, {required this.child, this.out = 2});

  final String count;
  final double out;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        PositionedDirectional(
          top: -out,
          end: -out,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: MediaQuery.withNoTextScaling(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: c.danger,
                    shape: _cut(context, 4),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        count,
                        textAlign: TextAlign.center,
                        style: context.look.textTheme.tag.copyWith(
                          color: c.onDanger,
                          fontSize: 11,
                          height: 16 / 11,
                          letterSpacing: 0,
                        ),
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

/// A choice of a few: as wide as its page, or as its names need.
class _Segments<T> extends StatelessWidget {
  const _Segments({
    super.key,
    required this.label,
    required this.whole,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool whole;

  /// The values, their names and what is heard for one that says more.
  final List<(T, String, String?)> options;
  final T value;
  final ValueChanged<T> onChanged;

  /// How wide each part is, so that all of [names] have room.
  static double widthOf(BuildContext context, Iterable<String> names) {
    final style = cyberdeckLabelStyle(
      context,
      context.look.textTheme.labelSmall,
    );
    return [
          for (final name in names)
            textWidth(context, context.capitals(name), style),
        ].reduce(math.max).ceilToDouble() +
        24;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final n = options.length, whole = this.whole && box.maxWidth < 640;
      final names = widthOf(context, [
        for (final (_, name, _) in options) name,
      ]);
      final wanted = names * n + 10;
      final room = whole ? box.maxWidth : math.min(box.maxWidth, wanted);
      final segments = SizedBox(
        width: room,
        child: CyberdeckSegmentedButton<T>(
          semanticLabel: label,
          value: value,
          onChanged: onChanged,
          segments: [
            for (final (value, name, said) in options)
              CyberdeckSegment(
                value: value,
                semanticLabel: said,
                label: Text(name),
              ),
          ],
        ),
      );
      final line = Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: segments,
      );
      if (wanted <= room) return line;
      // Its names grow with the text as far as its line lets them.
      final scale = MediaQuery.textScalerOf(context).scale(1);
      return MediaQuery.withClampedTextScaling(
        maxScaleFactor: math.max(
          .7,
          scale * ((room - 10) / n - 24) / (names - 24),
        ),
        child: line,
      );
    },
  );
}

/// A value at a row's end that opens the others.
class _Pick extends StatelessWidget {
  const _Pick({
    required this.label,
    required this.value,
    required this.names,
    required this.onChanged,
  });

  final String label;
  final int value;
  final List<String> names;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => CyberdeckMenu(
    semanticLabel: label,
    items: [
      for (final (i, name) in names.indexed)
        CyberdeckMenuItem(
          label: Text(name),
          checked: i == value,
          onPressed: () => onChanged(i),
        ),
    ],
    anchorBuilder: (context, anchor) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      semanticLabel: label,
      semanticValue: names[value],
      excludeSemantics: true,
      builder: (context, states, _) => RawTapTargetPadding(
        child: _Lit(
          states,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(10, 7, 0, 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Flexible(
                  child: Text(
                    names[value],
                    textAlign: TextAlign.end,
                    // As large as the name before it.
                    style: context.look.textTheme.body.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                ),
                Icon(
                  LucideIcons.chevronsUpDown,
                  size: 16,
                  color: context.colors.lineText,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Names and what they are.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) => CyberdeckDescriptionList(
    entries: [
      for (final (name, value, onPressed) in terms)
        CyberdeckDescriptionEntry(
          term: Text(name),
          value: onPressed == null
              ? Text(value)
              : CyberdeckLink(onPressed: onPressed, label: Text(value)),
        ),
    ],
  );
}

/// A field that starts with [value].
class _StartsWith extends StatefulWidget {
  const _StartsWith(this.value, {required this.builder});

  final String value;
  final Widget Function(BuildContext context, TextEditingController controller)
  builder;

  @override
  State<_StartsWith> createState() => _StartsWithState();
}

class _StartsWithState extends State<_StartsWith> {
  late final controller = TextEditingController(text: widget.value);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, controller);
}

enum _Ground { card, group }

/// What a part of a page stands on already: a card, or a place in a group of
/// rows, which is a card too. One is framed twice.
class _On extends InheritedWidget {
  const _On(this.ground, {required super.child});

  final _Ground ground;

  static _Ground? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_On>()?.ground;

  @override
  bool updateShouldNotify(_On oldWidget) => ground != oldWidget.ground;
}

/// A card that says so to what stands on it.
class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      // Its room hears a press beside a sign that ends on the edge.
      CyberdeckCard(
        style: const CyberdeckStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.zero),
        ),
        child: StintRoom(
          padding: const EdgeInsets.all(CyberdeckSpacing.regular),
          child: _On(_Ground.card, child: child),
        ),
      );
}

/// What a line of words offers: a word of it, as Undo after what was done.
class _Word extends StatelessWidget {
  const _Word(this.label, {required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: label,
    excludeSemantics: true,
    builder: (context, states, _) => _Lit(
      states,
      child: Text(
        label,
        style: context.look.textTheme.secondary.copyWith(
          color: context.colors.lineText,
          fontWeight: FontWeight.w700,
          fontVariations: const [FontVariation('wght', 700)],
        ),
      ),
    ),
  );
}

/// Rows in one frame, with a rule between them.
class _Group extends StatelessWidget {
  const _Group(this.rows);

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => _On(
    _Ground.group,
    child: CyberdeckDataFrame(
      children: [
        for (final (i, row) in rows.indexed)
          _Ruled(i + 1 < rows.length, key: row.key, child: row),
      ],
    ),
  );
}

/// Says to a row of a frame whether a rule stands under it.
class _Ruled extends InheritedWidget {
  const _Ruled(this.ruled, {super.key, required super.child});

  final bool ruled;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Ruled>()?.ruled ?? false;

  @override
  bool updateShouldNotify(_Ruled old) => ruled != old.ruled;
}

/// A setting and its control, which says the name.
class _SettingRow extends StatelessWidget {
  const _SettingRow(this.line);

  final Widget line;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: _Ruled.of(context)
          ? Border(bottom: BorderSide(color: context.colors.rule))
          : null,
    ),
    child: line,
  );
}

/// A line of a group that is no row of Cyberpunk's own.
class _Line extends StatelessWidget {
  const _Line({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: child,
  );
}

/// What is open, for a list that doesn't know it itself.
class _OpenRow extends InheritedWidget {
  const _OpenRow(this.id, {required super.child});

  final String? id;

  static String? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OpenRow>()?.id;

  @override
  bool updateShouldNotify(_OpenRow old) => id != old.id;
}

/// Says to the row in it that it is the open one.
class _IsOpen extends InheritedWidget {
  const _IsOpen({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_IsOpen>() != null;

  @override
  bool updateShouldNotify(_IsOpen old) => false;
}

/// A quiet line that unfolds what is under it.
class _Fold extends StatelessWidget {
  const _Fold(this.label, {required this.open, required this.onPressed});

  final String label;
  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      expanded: open,
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states, _) {
          final c = context.colors, quiet = context.kit.text(context).quiet;
          final active =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed);
          final ink = active ? c.text : c.textMuted;
          return _Lit(
            {if (states.contains(WidgetState.focused)) WidgetState.focused},
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 28),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Flexible(
                    child: Text(label, style: quiet.copyWith(color: ink)),
                  ),
                  Icon(
                    open
                        ? LucideIcons.chevronDown
                        : LucideIcons.chevronRightDir,
                    size: 16,
                    color: ink,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}

/// As wide as a picture of [size] gets beside the reader's text.
double _grown(BuildContext context, double size) =>
    size * (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1, 1.4);

/// A few days as columns, today's lit.
class _Days extends StatelessWidget {
  const _Days({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;

  static const double _height = 88;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, type = context.look.textTheme, w = context.words;
    final most = minutes.fold(60, math.max);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Row(
        children: [
          for (final (i, minutes) in minutes.indexed)
            Expanded(
              child: Semantics(
                container: true,
                label: names[i],
                value: w.duration(minutes),
                excludeSemantics: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    SizedBox(
                      height: _height,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: SizedBox(
                          width: 22,
                          height: math.max(3, _height * minutes / most),
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              color: minutes == 0
                                  ? c.rule
                                  : i == today
                                  ? context.lit
                                  : c.line,
                              shape: BeveledRectangleBorder(
                                borderRadius: BorderRadiusDirectional.only(
                                  topEnd: Radius.circular(
                                    minutes == 0
                                        ? 0
                                        : cornerWith(
                                            context.look.shapeScheme.corners,
                                            6,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      context.capitals(names[i]),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      style: type.caption.copyWith(
                        color: i == today ? c.text : c.textMuted,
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
