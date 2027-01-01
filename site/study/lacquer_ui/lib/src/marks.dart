part of '../stint_lacquer.dart';

/// The sizes of the words, from Art Deco's own scale; nothing on a page is
/// outside them.
///
/// The clock 58, 44 on a phone; a figure 30; a page's title 27, 22 on a phone, as a
/// programme's; the name of a thing 18; a row, a field and running words 15.5; the
/// line under a name, a key's capitals and what is small 13.5; the head over a list,
/// in capitals, 11.5; a place under its sign and the count on a letter 12.
///
/// A key that is a sign is as high as the others and the fields.
LacquerThemeData _sized(LacquerThemeData theme) => theme.copyWith(
  textTheme: theme.textTheme.copyWith(
    body: theme.textTheme.body.copyWith(fontSize: 15.5, height: 22 / 15.5),
  ),
  iconButtonStyle: LacquerStyle(
    minimumSize: WidgetStatePropertyAll(
      Size.square(theme.metrics.controlHeight),
    ),
  ).merge(theme.iconButtonStyle),
);

/// How high every key, field and switch is, with the reader's text size.
double _high(BuildContext context) => RawControlBox.grownHeight(
  context,
  context.lacquerTheme.metrics.controlHeight,
  context.lacquerTheme.textTheme.body,
);

/// What a card keeps free at the sides of its words; every card the same.
const _inset = 22.0;

/// What the marks of a list take: the words after them begin on one line.
const _markWidth = 28.0;

/// What is small: a date, a count, the words of a chart.
TextStyle _small(LacquerThemeData t) => t.textTheme.secondary.copyWith(
  height: 18 / 13.5,
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// A line of text that names something: a row's first words.
TextStyle _name(LacquerThemeData t) =>
    t.textTheme.body.copyWith(height: 21 / 15.5, fontWeight: FontWeight.w500);

/// Figures in the running text's own face, all of one width.
TextStyle _figure(LacquerThemeData t, {bool strong = false}) =>
    _name(t).copyWith(
      fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

/// What a row stands on: clear at rest, faint under a pointer, polished while it
/// is pressed, and between two brass lines where it is [chosen].
class _RowFace extends StatelessWidget {
  const _RowFace(this.states, {this.chosen = false, required this.child});

  final Set<WidgetState> states;
  final bool chosen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.lacquerTheme.colors;
    final line = BorderSide(color: c.metal.withValues(alpha: chosen ? 1 : 0));
    final pressed = states.contains(WidgetState.pressed);
    return LacquerFocusLines(
      focused: states.contains(WidgetState.focused),
      // Each colour comes and goes as itself: from the one of a chosen row to
      // that of a pointer is a way through dark grey.
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        decoration: BoxDecoration(
          color: c.chosen.withValues(alpha: chosen && !pressed ? 1 : 0),
        ),
        foregroundDecoration: BoxDecoration(
          border: Border(top: line, bottom: line),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          color: pressed
              ? c.metal.withValues(alpha: .2)
              : c.text.withValues(
                  alpha: states.contains(WidgetState.hovered) && !chosen
                      ? .06
                      : 0,
                ),
          child: child,
        ),
      ),
    );
  }
}

/// The red plaque of the place where one is, a line inlaid along its edge;
/// elsewhere the ground shows through.
class _Plaque extends StatelessWidget {
  const _Plaque(this.states, {required this.on, required this.builder});

  final Set<WidgetState> states;
  final bool on;

  /// Builds what stands on it in `ink`, which changes with the plaque.
  final Widget Function(BuildContext context, Color ink) builder;

  @override
  Widget build(BuildContext context) {
    final c = context.lacquerTheme.colors;
    final under = states.contains(WidgetState.pressed)
        ? c.metal.withValues(alpha: .22)
        : c.text.withValues(
            alpha: states.contains(WidgetState.hovered) && !on ? .07 : 0,
          );
    return LacquerFocusLines(
      focused: states.contains(WidgetState.focused),
      inset: 4,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: on ? 1 : 0),
        duration: const Duration(milliseconds: 140),
        builder: (context, shown, _) => ColoredBox(
          color: c.lacquer.withValues(alpha: shown),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            color: under,
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: c.lineOnLacquer.withValues(alpha: .8 * shown),
                        ),
                      ),
                    ),
                  ),
                ),
                builder(context, Color.lerp(c.text, c.onLacquer, shown)!),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A letter that waits: how many there are, on the paper they are written on.
class _Letter extends StatelessWidget {
  const _Letter(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme, c = t.colors;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: CustomPaint(
        painter: _LetterPainter(
          paper: c.brightness == Brightness.dark
              ? c.eggshell
              : const Color(0xFFFFFDF6),
          line: c.ebony,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 25, minHeight: 18),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 1, 6, 0),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                context.words.number(count),
                style: _figure(t, strong: true).copyWith(
                  fontSize: 12,
                  height: 17 / 12,
                  color: const Color(0xFF1C1510),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LetterPainter extends CustomPainter {
  const _LetterPainter({required this.paper, required this.line});

  final Color paper, line;

  @override
  void paint(Canvas canvas, Size size) {
    final sheet = Offset.zero & size;
    canvas
      ..drawRect(sheet, Paint()..color = paper)
      ..drawRect(
        sheet.deflate(.5),
        Paint()
          ..color = line.withValues(alpha: .55)
          ..style = PaintingStyle.stroke,
      );
    // The folds of an envelope, from its corners towards the middle.
    final fold = Paint()
      ..color = line.withValues(alpha: .4)
      ..strokeWidth = .8;
    for (final (from, to) in [
      (sheet.topLeft, const Offset(5, 5)),
      (sheet.topRight, const Offset(-5, 5)),
      (sheet.bottomLeft, const Offset(5, -5)),
      (sheet.bottomRight, const Offset(-5, -5)),
    ]) {
      canvas.drawLine(from, from + to, fold);
    }
  }

  @override
  bool shouldRepaint(_LetterPainter old) =>
      old.paper != paper || old.line != line;
}

const _agentSigns = {
  'quill': LucideIcons.feather,
  'tally': LucideIcons.tally5,
  'pin': LucideIcons.pin,
};

/// A teammate's picture: a person's initials in a brass ring, an agent's sign in
/// the wax its letters are sealed with.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '';

  final String who;
  final int more;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = nameOnFace(context, who, more: more), sign = _agentSigns[who];
    // It keeps its size beside words that grow.
    return sign == null
        ? MediaQuery.withNoTextScaling(
            child: LacquerAvatar(name: name, size: size),
          )
        : Semantics(
            image: true,
            label: name,
            child: ExcludeSemantics(child: _Seal(sign, size: size)),
          );
  }
}

/// A seal of red wax with a [sign] pressed into it.
class _Seal extends StatelessWidget {
  const _Seal(this.sign, {required this.size});

  final IconData sign;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.lacquerTheme.colors;
    // The wax is dark in every theme; the words on a pale lacquer are too.
    final light = c.onLacquer.computeLuminance() > .4
        ? c.onLacquer
        : c.onDanger;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _WaxPainter(c.seal, light),
        child: Icon(sign, size: size * .46, color: light),
      ),
    );
  }
}

class _WaxPainter extends CustomPainter {
  const _WaxPainter(this.wax, this.line);

  final Color wax, line;

  @override
  void paint(Canvas canvas, Size size) {
    const lobes = 12;
    final middle = size.center(Offset.zero), r = size.shortestSide / 2;
    final edge = Path();
    for (var i = 0; i <= 96; i++) {
      final a = i / 96 * 2 * math.pi;
      final at =
          middle +
          Offset.fromDirection(a, r * (.955 + .045 * math.cos(lobes * a)));
      i == 0 ? edge.moveTo(at.dx, at.dy) : edge.lineTo(at.dx, at.dy);
    }
    canvas
      ..drawPath(edge, Paint()..color = wax)
      ..drawCircle(
        middle,
        r * .78,
        Paint()
          ..color = line.withValues(alpha: .5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(.8, r / 24),
      );
  }

  @override
  bool shouldRepaint(_WaxPainter old) => old.wax != wax || old.line != line;
}

// The colours a bar's parts have: brass and what stands well beside it.
Color _ink(LacquerColors c, int i) {
  final inks = [
    c.accent,
    c.info,
    c.success,
    c.danger,
    c.textMuted,
    c.text,
    c.metalDark,
    Color.lerp(c.info, c.danger, .5)!,
  ];
  return inks[i % inks.length];
}

Color _inkOf(BuildContext context, String who) => _ink(
  context.lacquerTheme.colors,
  [
    for (final person in team) person.id,
    for (final agent in agents) agent.id,
  ].indexOf(who),
);

Color _projectInk(BuildContext context, String? project) => _ink(
  context.lacquerTheme.colors,
  math.max(0, context.crew.c.projects.indexWhere((p) => p.id == project)),
);

const _projectSigns = {
  'studio': LucideIcons.panelsTopLeft,
  'guide': LucideIcons.bookOpen,
  'workshops': LucideIcons.shapes,
  'signs': LucideIcons.signpost,
  'fair': LucideIcons.printer,
};

/// A project's sign.
class _ProjectMark extends StatelessWidget {
  const _ProjectMark(this.project, {this.small = false});

  final String project;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme;
    final sign = Icon(
      _projectSigns[project] ?? LucideIcons.folder,
      size: small ? 18 : 20,
      color: small ? t.colors.textMuted : t.colors.text,
    );
    return ExcludeSemantics(
      child: small
          ? SizedBox(
              width: _markWidth,
              child: Center(child: sign),
            )
          : SizedBox.square(
              dimension: 40,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.colors.surface,
                  border: Border.all(color: t.colors.metal),
                ),
                child: sign,
              ),
            ),
    );
  }
}

/// What stands at the end of a list's head: words in the size of what is small.
Widget? _aside(LacquerThemeData t, Widget? trailing) =>
    trailing is Text && trailing.data != null
    ? Text(
        trailing.data!,
        semanticsLabel: trailing.semanticsLabel,
        style: _small(t),
      )
    : trailing;

/// A sign to press without a cap of its own, at the end of a line: its slot
/// comes under the pointer.
class _SignAct extends StatelessWidget {
  const _SignAct({required this.icon, required this.label, required this.act});

  final IconData icon;
  final String label;
  final VoidCallback? act;

  /// How far its slot runs past the sign. A sign that ends a line ends on the
  /// edge, its slot over it.
  static const over = 9.0;

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme;
    return LacquerTooltip(
      message: label,
      child: RawButton(
        onPressed: act,
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states, _) => _RowFace(
          states,
          child: SizedBox.square(
            dimension: 34,
            child: Icon(icon, size: 18, color: t.colors.text),
          ),
        ),
      ),
    );
  }
}

/// A row on a plate: words between what leads them and what stands at the end.
class _Line extends StatelessWidget {
  const _Line({
    super.key,
    this.leading,
    required this.words,
    this.trailing,
    this.act,
    this.selected = false,
    this.opensHere = false,
    this.onPressed,
  });

  final Widget? leading;
  final Widget words;
  final Widget? trailing;

  /// A control at its end, with a press of its own.
  final Widget? act;
  final bool selected, opensHere;
  final VoidCallback? onPressed;

  static const reach = 12.0;

  /// How far the slot of [act] runs past what is drawn in it: a face, or the dots
  /// of a menu. They end on the edge.
  static double _past(Widget? act) => switch (act) {
    GiveTo() => 4,
    StintRowMenu() || Row(children: [..., StintRowMenu()]) => _SignAct.over + 2,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme;
    final line = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: reach,
        vertical: math.max(4, 10 + t.density.height(44) / 2 - 22),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32),
        child: Row(
          spacing: LacquerSpacing.medium,
          children: [
            ?leading,
            Expanded(child: words),
            ?trailing,
            if (act != null) const StintRowSpace(),
          ],
        ),
      ),
    );
    return StintRow(
      reach: const EdgeInsets.symmetric(horizontal: reach),
      control: act,
      past: _past(act),
      row: onPressed == null
          ? MergeSemantics(
              child: _RowFace(const {}, chosen: selected, child: line),
            )
          : MergeSemantics(
              child: RawButton(
                role: opensHere ? RawButtonRole.button : RawButtonRole.link,
                onPressed: onPressed,
                selected: selected,
                builder: (context, states, _) =>
                    _RowFace(states, chosen: selected, child: line),
              ),
            ),
    );
  }
}

/// [rows] under each other on the page itself, a line after each.
class _Rows extends StatelessWidget {
  const _Rows(this.rows);

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final row in rows) ...[row, const _Seam()],
    ],
  );
}

/// The line between two rows; [strong] over what is added up.
class _Seam extends StatelessWidget {
  const _Seam({this.strong = false});

  final bool strong;

  @override
  Widget build(BuildContext context) {
    final c = context.lacquerTheme.colors;
    return SizedBox(
      height: 1,
      width: double.infinity,
      child: ColoredBox(color: strong ? c.metal : c.line),
    );
  }
}

/// Names and what they are, one to a line.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme, text = context.kit.text(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (name, value, onPressed) in terms)
          () {
            final line = Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: LacquerSpacing.regular,
                children: [
                  Text(name, style: text.quiet),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: text.quiet.copyWith(
                        color: onPressed == null
                            ? t.colors.text
                            : t.colors.accent,
                      ),
                    ),
                  ),
                ],
              ),
            );
            return onPressed == null
                ? MergeSemantics(child: line)
                : RawButton(
                    onPressed: onPressed,
                    semanticLabel: '$name, $value',
                    excludeSemantics: true,
                    builder: (context, states, _) =>
                        _RowFace(states, child: line),
                  );
          }(),
      ],
    );
  }
}

/// The people and what they worked on, in columns that add up both ways.
class _HoursTable extends StatelessWidget {
  const _HoursTable({
    required this.label,
    required this.projects,
    required this.rows,
  });

  final String label;
  final List<String> projects;
  final List<(String, List<int>)> rows;

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme, c = context.crew.c, w = c.words;
    int sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);
    final figures = _name(t).copyWith(
      color: t.colors.text,
      fontWeight: FontWeight.w400,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget cell(Widget child, {bool end = true}) => Padding(
      padding: EdgeInsetsDirectional.only(
        start: end ? 12 : 0,
        top: 9,
        bottom: 9,
      ),
      child: Align(
        alignment: end
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: child,
      ),
    );
    Widget figure(int minutes, {bool all = false}) => cell(
      minutes == 0
          ? const SizedBox.shrink()
          : Text(
              w.duration(minutes),
              style: all
                  ? figures.copyWith(fontWeight: FontWeight.w600)
                  : figures,
            ),
    );
    Widget head(String text, {bool end = true}) => cell(
      Text(
        text,
        textAlign: end ? TextAlign.end : TextAlign.start,
        style: _small(t),
      ),
      end: end,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        columnWidths: const {0: FlexColumnWidth(2)},
        border: TableBorder(horizontalInside: BorderSide(color: t.colors.line)),
        children: [
          TableRow(
            children: [
              head(w.name, end: false),
              for (final project in projects) head(c.projectName(project)),
              head(w.total),
            ],
          ),
          for (final (who, minutes) in rows)
            TableRow(
              children: [
                cell(
                  end: false,
                  Row(
                    spacing: 10,
                    children: [
                      ExcludeSemantics(child: _Face(who, size: 28)),
                      Flexible(
                        child: Text(
                          c.personName(who),
                          style: _name(t).copyWith(color: t.colors.text),
                        ),
                      ),
                    ],
                  ),
                ),
                for (final minutes in minutes) figure(minutes),
                figure(sum(minutes), all: true),
              ],
            ),
          TableRow(
            children: [
              cell(
                Text(
                  w.everybody,
                  style: _name(
                    t,
                  ).copyWith(color: t.colors.text, fontWeight: FontWeight.w600),
                ),
                end: false,
              ),
              for (final (i, _) in projects.indexed)
                figure(
                  sum([for (final (_, minutes) in rows) minutes[i]]),
                  all: true,
                ),
              figure(
                sum([for (final (_, minutes) in rows) sum(minutes)]),
                all: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A value that opens a small menu: the word, and an arrow after it.
class _Pick<T> extends StatelessWidget {
  const _Pick({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme;
    final name = options.firstWhere((o) => o.$1 == value).$2;
    return LacquerMenu(
      semanticLabel: label,
      alignEnd: true,
      items: [
        for (final (option, name) in options)
          LacquerMenuItem(
            label: Text(name),
            checked: option == value,
            onPressed: () => onChanged(option),
          ),
      ],
      // Its slot reaches past the line's end, where its arrow stands.
      builder: (context, toggle, open) => Transform.translate(
        offset: Offset(
          Directionality.of(context) == TextDirection.rtl ? -10 : 10,
          0,
        ),
        child: RawButton(
          onPressed: toggle,
          semanticLabel: '$label: $name',
          excludeSemantics: true,
          expanded: open,
          builder: (context, states, _) => _RowFace(
            states,
            chosen: open,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Flexible(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _name(t),
                    ),
                  ),
                  Icon(
                    LucideIcons.chevronDown,
                    size: 16,
                    color: t.colors.textMuted,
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
