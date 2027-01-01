part of '../stint_cupertino.dart';

const _agentSigns = <String, (IconData, CupertinoDynamicColor)>{
  'quill': (CupertinoIcons.pencil_outline, CupertinoColors.systemIndigo),
  'tally': (CupertinoIcons.chart_bar_alt_fill, CupertinoColors.systemGreen),
  'pin': (CupertinoIcons.pin_fill, CupertinoColors.systemRed),
};

const _projectLooks = <(IconData, CupertinoDynamicColor)>[
  (CupertinoIcons.square_split_2x2_fill, CupertinoColors.systemBlue),
  (CupertinoIcons.book_fill, CupertinoColors.systemGreen),
  (CupertinoIcons.scissors, CupertinoColors.systemOrange),
  (CupertinoIcons.arrow_branch, CupertinoColors.systemTeal),
  (CupertinoIcons.printer_fill, CupertinoColors.systemPink),
];

/// The signs a new project can have.
const _projectSigns = [
  CupertinoIcons.leaf_arrow_circlepath,
  CupertinoIcons.map_fill,
  CupertinoIcons.camera_fill,
  CupertinoIcons.paintbrush_fill,
  CupertinoIcons.paw,
  CupertinoIcons.tree,
  CupertinoIcons.speaker_2_fill,
  CupertinoIcons.bag_fill,
];

const _projectHues = [
  CupertinoColors.systemGreen,
  CupertinoColors.systemOrange,
  CupertinoColors.systemPink,
  CupertinoColors.systemBlue,
  CupertinoColors.systemPurple,
  CupertinoColors.systemTeal,
];

/// The colours of a bar with parts and of the dots beside its names.
const _partHues = [
  CupertinoColors.systemBlue,
  CupertinoColors.systemOrange,
  CupertinoColors.systemPurple,
  CupertinoColors.systemTeal,
  CupertinoColors.systemPink,
  CupertinoColors.systemIndigo,
  CupertinoColors.systemGreen,
  CupertinoColors.systemRed,
];

Color _shadeOf(BuildContext context, int i) =>
    context.ios(_partHues[math.max(0, i) % _partHues.length]);

/// What a press on anything of Stint's own feels like: it answers at once, and a
/// keyboard's focus stands round it.
class _Press extends StatelessWidget {
  const _Press({
    required this.onPressed,
    required this.builder,
    this.label,
    this.value,
    this.hint,
    this.selected,
    this.checked,
    this.radius = 12,
    this.focusNode,
  });

  final VoidCallback? onPressed;
  final Widget Function(BuildContext context, bool pressed) builder;
  final String? label, value, hint;
  final bool? selected, checked;
  final double radius;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    focusNode: focusNode,
    semanticLabel: label,
    semanticValue: value,
    semanticHint: hint,
    excludeSemantics: label != null,
    semanticSelected: selected ?? false ? true : null,
    checked: checked,
    mouseCursor: SystemMouseCursors.click,
    builder: (context, states, _) => DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: states.contains(WidgetState.focused)
            ? Border.all(color: context.accent, width: 2.5)
            : null,
      ),
      child: builder(context, states.contains(WidgetState.pressed)),
    ),
  );
}

/// The clear button of a search field, on a semantics node of its own.
/// Flutter's has none: as it comes, the field becomes another node, and a
/// browser with a screen reader on takes that one for empty.
class _Clearable extends StatelessWidget {
  const _Clearable(this.text, this.onChanged, this.field);

  final TextEditingController text;
  final ValueChanged<String> onChanged;
  final Widget Function(EdgeInsetsGeometry padding) field;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: text,
    builder: (context, _) {
      final size = MediaQuery.textScalerOf(context).scale(20);
      final empty = text.text.isEmpty;
      final end = empty ? 5.5 : 10.5 + size;
      return Stack(
        alignment: AlignmentDirectional.centerEnd,
        children: [
          field(EdgeInsetsDirectional.fromSTEB(5.5, 8, end, 8)),
          if (!empty)
            Semantics(
              container: true,
              label: context.words.clear,
              child: CupertinoButton(
                padding: const EdgeInsetsDirectional.only(end: 5),
                minimumSize: Size.zero,
                onPressed: () {
                  text.clear();
                  onChanged('');
                },
                child: Icon(
                  CupertinoIcons.xmark_circle_fill,
                  size: size,
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// iOS's plain button. It tells a screen reader its name, what a press does and
/// whether it is off as one thing.
class _Plain extends StatelessWidget {
  const _Plain({
    super.key,
    required this.onPressed,
    this.least = const Size.square(44),
    this.padding = EdgeInsets.zero,
    this.autofocus = false,
    required this.child,
  });

  final VoidCallback? onPressed;
  final Size least;
  final EdgeInsets padding;
  final bool autofocus;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      enabled: onPressed != null,
      child: CupertinoButton(
        padding: padding,
        minimumSize: least,
        autofocus: autofocus,
        onPressed: onPressed,
        child: child,
      ),
    ),
  );
}

/// How many wait: a red number, as on an app's icon.
class _Count extends StatelessWidget {
  const _Count(this.count, {this.waits = false, this.size = 20});

  final int count;
  final double size;

  /// Whether they wait for the reader; else it is only a number.
  final bool waits;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      shape: const StadiumBorder(),
      color: waits
          ? CupertinoColors.systemRed.highContrastColor
          : context.ios(CupertinoColors.systemFill),
    ),
    child: ConstrainedBox(
      constraints: BoxConstraints(minWidth: size, minHeight: size),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: size * .3),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            context.words.number(count),
            style: context
                .type(13, FontWeight.w600)
                .copyWith(color: waits ? CupertinoColors.white : null),
          ),
        ),
      ),
    ),
  );
}

/// A button with a sign for its words.
class _SignAct extends StatelessWidget {
  const _SignAct(
    this.sign,
    this.label,
    this.onPressed, {
    this.small = false,
    this.badge,
  });

  final StudioSign sign;
  final String label;
  final VoidCallback? onPressed;
  final bool small;
  final (int, String)? badge;

  @override
  Widget build(BuildContext context) {
    // The dots at the end of a row are quiet; what stands in a bar is not.
    final quiet = small && sign == StudioSign.more;
    final icon = Icon(
      _signs[sign],
      size: small ? 20 : 24,
      color: quiet ? context.quiet : null,
      semanticLabel: label,
    );
    return _Plain(
      least: Size.square(small ? 40 : 44),
      onPressed: onPressed,
      child: switch (badge) {
        (final count, final said) when count > 0 => Stack(
          clipBehavior: Clip.none,
          children: [
            icon,
            PositionedDirectional(
              top: -8,
              start: 14,
              child: Semantics(
                label: said,
                excludeSemantics: true,
                child: _Count(count, waits: true),
              ),
            ),
          ],
        ),
        _ => icon,
      },
    );
  }
}

/// What looks like a field to search in and opens the search.
class _SearchKey extends StatelessWidget {
  const _SearchKey(this.label, {super.key, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => _Press(
    label: label,
    radius: 10,
    onPressed: onPressed,
    builder: (context, pressed) => DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: context.ios(
          pressed
              ? CupertinoColors.secondarySystemFill
              : CupertinoColors.tertiarySystemFill,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        child: Row(
          spacing: 6,
          children: [
            Icon(CupertinoIcons.search, size: 20, color: context.quiet),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type(17).copyWith(color: context.quiet),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// An icon in white on a colour: round for a list, a rounded square for an app.
class _Tinted extends StatelessWidget {
  const _Tinted(this.icon, this.hue, {this.size = 32, this.round = true});

  final IconData icon;
  final CupertinoDynamicColor hue;
  final double size;
  final bool round;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(round ? size / 2 : size * .24),
        color: context.ios(hue),
      ),
      child: Icon(icon, size: size * .54, color: CupertinoColors.white),
    ),
  );
}

/// A teammate's picture: a person is a contact, round and grey with initials; an
/// agent is an app, a rounded square in its colour.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '';

  final String who;
  final int more;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = nameOnFace(context, who, more: more);
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: switch (_agentSigns[who]) {
          (final icon, final hue) => _Tinted(
            icon,
            hue,
            size: size,
            round: false,
          ),
          null => SizedBox.square(
            dimension: size,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xff9a9fab), Color(0xff757a86)],
                ),
              ),
              child: Center(
                child: Text(
                  initialsOf(context.words.avatarName(name)),
                  textScaler: TextScaler.noScaling,
                  style: context
                      .type(size * .4, FontWeight.w600)
                      .copyWith(height: 1, color: CupertinoColors.white),
                ),
              ),
            ),
          ),
        },
      ),
    );
  }
}

/// A project's sign on its colour.
class _ProjectMark extends StatelessWidget {
  const _ProjectMark(this.project, {this.size = 30});

  final String project;
  final double size;

  static (IconData, CupertinoDynamicColor) of(
    BuildContext context,
    String project,
  ) {
    final at = math.max(0, everyProject.indexWhere((p) => p.id == project));
    return switch (context.crew.signOf(project)) {
      (:final sign, :final hue)? => (
        _projectSigns[sign],
        _projectHues[hue % _projectHues.length],
      ),
      null => _projectLooks[at],
    };
  }

  @override
  Widget build(BuildContext context) {
    final (icon, hue) = of(context, project);
    return _Tinted(icon, hue, size: size);
  }
}

/// What goes on: at work, a question, done.
class _State extends StatelessWidget {
  const _State(this.state, {required this.size, this.label});

  final RawWorkState state;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    Widget icon(IconData icon, CupertinoDynamicColor hue) =>
        Icon(icon, size: size, color: context.inkOf(hue));
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: switch (state) {
          RawWorkState.working => SizedBox.square(
            dimension: size,
            child: CupertinoActivityIndicator(
              radius: size * .4,
              animating: !context.still,
            ),
          ),
          RawWorkState.needsYou => icon(
            CupertinoIcons.question_circle_fill,
            CupertinoColors.systemRed,
          ),
          RawWorkState.done => icon(
            CupertinoIcons.check_mark_circled_solid,
            CupertinoColors.systemGreen,
          ),
          RawWorkState.paused => Icon(
            CupertinoIcons.pause_circle,
            size: size,
            color: context.quiet,
          ),
          RawWorkState.failed => icon(
            CupertinoIcons.exclamationmark_circle_fill,
            CupertinoColors.systemRed,
          ),
          _ => Icon(CupertinoIcons.circle, size: size, color: context.quiet),
        },
      ),
    );
  }
}

/// A title over a group.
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
            style: small
                ? context
                      .type(15, FontWeight.w600)
                      .copyWith(color: context.quiet)
                : context.type(22, FontWeight.w700),
          ),
        ),
      ),
      ?trailing,
    ],
  );
}

/// A white group on the grey page.
class _Group extends StatelessWidget {
  const _Group({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.color,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      color:
          color ??
          context.ios(CupertinoColors.secondarySystemGroupedBackground),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: StintRoom(padding: padding, child: child),
    ),
  );
}

/// The rows of a group. A hairline stands between two of them, from where a
/// row's words begin. What is no row of its own is set [inset].
class _Rows extends StatelessWidget {
  const _Rows(this.rows, {this.inset = false});

  final List<Widget> rows;
  final bool inset;

  @override
  Widget build(BuildContext context) => _Group(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed)
          _InRows(
            first: i == 0,
            child: inset && row is! _Row && row is! _Opens
                ? _Inset(child: row)
                : row,
          ),
      ],
    ),
  );
}

/// A form's fields. Those that are rows stand in one group; what has its name
/// over it stands between the groups.
class _Form extends StatelessWidget {
  const _Form(this.fields);

  final List<Widget> fields;

  @override
  Widget build(BuildContext context) {
    final parts = <Widget>[], rows = <Widget>[];
    void close() {
      if (rows.isEmpty) return;
      parts.add(_Rows([...rows]));
      rows.clear();
    }

    for (final field in fields) {
      if (field is _Labelled || field is _Rows) {
        close();
        parts.add(field);
      } else {
        rows.add(field);
      }
    }
    close();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: parts,
    );
  }
}

/// The ground of a field: a row of its group, or a group of its own.
class _FieldGround extends StatelessWidget {
  const _FieldGround({this.lit, required this.child});

  /// The colour over it while it is pressed.
  final Color? lit;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ruled = _InRows.ruled(context), lit = this.lit;
    if (ruled == null) {
      return _Group(
        color: lit == null
            ? null
            : Color.alphaBlend(
                lit,
                context.ios(CupertinoColors.secondarySystemGroupedBackground),
              ),
        child: child,
      );
    }
    final row = ColoredBox(color: lit ?? const Color(0x00000000), child: child);
    return ruled ? _Ruled(start: 16, child: row) : row;
  }
}

/// Whether a hairline stands over the row there: over every one but a group's
/// first. A row in no group is a group of its own.
class _InRows extends InheritedWidget {
  const _InRows({required this.first, required super.child});

  final bool first;

  static bool? ruled(BuildContext context) =>
      switch (context.dependOnInheritedWidgetOfExactType<_InRows>()) {
        final rows? => !rows.first,
        null => null,
      };

  @override
  bool updateShouldNotify(_InRows old) => first != old.first;
}

/// [child] with the hairline over it, from [start] on.
class _Ruled extends StatelessWidget {
  const _Ruled({required this.start, required this.child});

  final double start;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      child,
      PositionedDirectional(
        start: start,
        end: 0,
        top: 0,
        child: SizedBox(
          height: 1 / MediaQuery.devicePixelRatioOf(context),
          child: ColoredBox(color: context.ios(CupertinoColors.separator)),
        ),
      ),
    ],
  );
}

/// A line of a form in a group.
class _Inset extends StatelessWidget {
  const _Inset({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final line = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Center(heightFactor: 1, child: child),
      ),
    );
    return _InRows.ruled(context) ?? false
        ? _Ruled(start: 16, child: line)
        : line;
  }
}

/// A row of a group.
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
    this.checked,
    this.label,
    this.done = false,
    this.onPressed,
    this.onHold,
  });

  final Widget? leading, trailing, act;
  final String title;
  final String? facts, label;
  final int titleLines;
  final int? factLines;
  final bool selected, done;
  final bool? checked;
  final VoidCallback? onPressed, onHold;

  /// The room of what leads a row, so that all their words begin on one line.
  static const lead = 34.0;

  @override
  Widget build(BuildContext context) {
    final ruled = _InRows.ruled(context), act = this.act;
    final under = _Side.crowds(context);
    final start = leading == null ? 16.0 : 16 + lead + 12;
    final words = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(16, 10, act == null ? 16 : 0, 10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32),
        child: Row(
          spacing: 12,
          children: [
            if (leading != null)
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: lead),
                child: Center(
                  widthFactor: 1,
                  child: onHold == null
                      ? leading
                      : Semantics(onLongPress: onHold, child: leading),
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 1,
                children: [
                  Text(
                    title,
                    maxLines: titleLines,
                    overflow: TextOverflow.ellipsis,
                    style: context
                        .type(17)
                        .copyWith(
                          color: done ? context.quiet : null,
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                  ),
                  if (facts case final facts?)
                    Text(
                      facts,
                      maxLines: factLines ?? 3,
                      overflow: TextOverflow.ellipsis,
                      style: context.type(15).copyWith(color: context.quiet),
                    ),
                  if (under) ?trailing,
                ],
              ),
            ),
            if (!under) ?trailing,
            // The control at its end is no part of the row: it stands over it.
            if (act != null)
              const StintRowSpace()
            else if (onPressed != null && checked == null && trailing == null)
              const CupertinoListTileChevron(),
          ],
        ),
      ),
    );
    final row = StintRow(
      control: act == null
          ? null
          : Padding(
              // Dots end where the words would, their button past them; a face
              // is all there is of it, and a button with words keeps to the
              // card.
              padding: EdgeInsetsDirectional.only(
                end: switch (act) {
                  GiveTo() => 16,
                  _ when context.isPhone => 10,
                  MergeSemantics() => 8,
                  _ => .5,
                },
              ),
              child: act,
            ),
      row: onPressed == null
          ? words
          : _Press(
              label: label,
              selected: selected,
              checked: checked,
              onPressed: onPressed,
              builder: (context, pressed) => ColoredBox(
                color: selected
                    ? context.accent.withValues(
                        alpha: context.isDark ? .28 : .14,
                      )
                    : pressed
                    ? context.ios(CupertinoColors.systemFill)
                    : const Color(0x00000000),
                child: words,
              ),
            ),
    );
    if (ruled == null) return _Group(child: row);
    return ruled ? _Ruled(start: start, child: row) : row;
  }
}

/// Something done, with what it was under it once it is unfolded.
class _Fold extends StatefulWidget {
  const _Fold({required this.title, required this.facts, required this.child});

  final String title, facts;
  final Widget child;

  @override
  State<_Fold> createState() => _FoldState();
}

class _FoldState extends State<_Fold> {
  bool open = false;

  @override
  Widget build(BuildContext context) {
    final duration = context.still
        ? Duration.zero
        : const Duration(milliseconds: 200);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Semantics(
            expanded: open,
            child: _Press(
              radius: 6,
              onPressed: () => setState(() => open = !open),
              builder: (context, pressed) => Opacity(
                opacity: pressed ? .4 : 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    spacing: 12,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 1,
                          children: [
                            Text(widget.title, style: context.type(17)),
                            Text(
                              widget.facts,
                              style: context.kit.text(context).quiet,
                            ),
                          ],
                        ),
                      ),
                      AnimatedRotation(
                        turns: open ? context.down : 0,
                        duration: duration,
                        child: Icon(
                          CupertinoIcons.forward,
                          size: 16,
                          color: context.quiet,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: duration,
          curve: Curves.easeOut,
          alignment: AlignmentDirectional.topStart,
          child: open
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: widget.child,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Names and what they are, in two columns.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (name, value, onPressed) in terms)
        MergeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: _NamedLine(
              name: Text(
                name,
                style: context.type(15).copyWith(color: context.quiet),
              ),
              value: GestureDetector(
                onTap: onPressed,
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: context
                      .type(15)
                      .copyWith(
                        color: onPressed == null ? null : context.accentInk,
                      ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

/// A name at the start of a line, at most a half of it, and what it holds up to
/// its end; under the name where the side list leaves little room.
class _NamedLine extends StatelessWidget {
  const _NamedLine({required this.name, required this.value, this.after});

  final Widget name, value;
  final Widget? after;

  @override
  Widget build(BuildContext context) => _Side.crowds(context)
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            name,
            Row(
              spacing: 8,
              children: [
                Expanded(child: value),
                ?after,
              ],
            ),
          ],
        )
      : LayoutBuilder(
          builder: (context, box) => Row(
            spacing: 8,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: box.maxWidth * .5),
                child: name,
              ),
              Expanded(child: value),
              ?after,
            ],
          ),
        );
}

/// A cell of a form: its name at the start, and what it holds.
class _Cell extends StatelessWidget {
  const _Cell({
    required this.label,
    required this.child,
    this.error,
    this.over = false,
  });

  final String label;
  final Widget child;
  final String? error;

  /// Whether the name stands over what it holds.
  final bool over;

  @override
  Widget build(BuildContext context) {
    final name = ExcludeSemantics(
      child: Text(
        label,
        style: over
            ? context.type(13).copyWith(color: context.quiet)
            : context.type(17),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldGround(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 12, 8),
              child: over
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 4,
                      children: [name, child],
                    )
                  : _NamedLine(name: name, value: child),
            ),
          ),
        ),
        if (error case final error?) _Wrong(error),
      ],
    );
  }
}

/// What is wrong with a field, under it.
class _Wrong extends StatelessWidget {
  const _Wrong(this.error);

  final String error;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
    child: Semantics(
      liveRegion: true,
      child: Text(
        error,
        style: context
            .type(13)
            .copyWith(color: context.inkOf(CupertinoColors.systemRed)),
      ),
    ),
  );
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
    required this.most,
    required this.wraps,
    required this.autofocus,
    required this.onChanged,
  });

  final String label;
  final String? hint, error, unit, value;
  final TextEditingController? controller;
  final int lines;
  final int? most;
  final bool wraps, autofocus;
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
    final figure = widget.unit != null;
    return _Cell(
      label: widget.label,
      error: widget.error,
      over: !figure,
      child: Row(
        spacing: 6,
        children: [
          Expanded(
            // One node: the name with the field's own value and actions.
            child: MergeSemantics(
              child: Semantics(
                label: widget.label,
                child: CupertinoTextField.borderless(
                  controller:
                      widget.controller ??
                      (own ??= TextEditingController(text: widget.value)),
                  padding: EdgeInsets.zero,
                  autofocus: widget.autofocus,
                  placeholder: widget.hint,
                  style: context.type(17),
                  textAlign: figure ? TextAlign.end : TextAlign.start,
                  minLines: widget.wraps ? 1 : widget.lines,
                  maxLines: widget.wraps ? 3 : widget.most ?? widget.lines,
                  textInputAction: widget.wraps ? TextInputAction.done : null,
                  keyboardType: figure ? TextInputType.number : null,
                  inputFormatters: widget.wraps
                      ? [FilteringTextInputFormatter.singleLineFormatter]
                      : null,
                  onChanged: widget.onChanged,
                ),
              ),
            ),
          ),
          if (widget.unit case final unit?)
            Text(unit, style: context.type(17).copyWith(color: context.quiet)),
        ],
      ),
    );
  }
}

/// A cell that opens something to choose its value from.
class _Opens extends StatelessWidget {
  const _Opens({
    required this.label,
    required this.value,
    this.hint,
    this.error,
    this.icon = CupertinoIcons.chevron_up_chevron_down,
    required this.onPressed,
  });

  final String label;
  final String? value, hint, error;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Press(
        label: label,
        value: value ?? hint,
        hint: error,
        onPressed: onPressed,
        builder: (context, pressed) => _FieldGround(
          lit: pressed ? context.ios(CupertinoColors.systemFill) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 12, 8),
              child: _NamedLine(
                name: Text(label, style: context.type(17)),
                value: Text(
                  value ?? hint ?? '',
                  textAlign: TextAlign.end,
                  style: context.type(17).copyWith(color: context.quiet),
                ),
                after: Icon(icon, size: 16, color: context.quiet),
              ),
            ),
          ),
        ),
      ),
      if (error case final error?) ExcludeSemantics(child: _Wrong(error)),
    ],
  );
}

/// [child] under a label.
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
              if (aside != null) TextSpan(text: '\u{2002}$aside'),
            ],
          ),
          style: context.type(15).copyWith(color: context.quiet),
        ),
        child,
        if (error case final error?) _Wrong(error),
      ],
    ),
  );
}

/// A word that is on or off.
class _Capsule extends StatelessWidget {
  const _Capsule(
    this.label, {
    required this.on,
    required this.onPressed,
    this.remove,
    this.focusNode,
  });

  final String label;
  final bool on;
  final VoidCallback? onPressed;
  final (String, VoidCallback)? remove;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final ink = on ? context.onAccent : null;
    final face = Text(label, style: context.type(15).copyWith(color: ink));
    Widget ground(Widget child, {bool pressed = false}) => DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: on
            ? context.accent.withValues(alpha: pressed ? .8 : 1)
            : context.ios(
                pressed
                    ? CupertinoColors.systemFill
                    : CupertinoColors.tertiarySystemFill,
              ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        child: child,
      ),
    );
    if (remove case (final said, final act)) {
      return ground(
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Flexible(child: face),
            _Press(
              label: said,
              onPressed: act,
              builder: (context, pressed) => Icon(
                CupertinoIcons.xmark_circle_fill,
                size: 18,
                color: context.quiet,
              ),
            ),
          ],
        ),
      );
    }
    return _Press(
      radius: 20,
      checked: on,
      focusNode: focusNode,
      onPressed: onPressed,
      builder: (context, pressed) => ground(face, pressed: pressed),
    );
  }
}

/// A page's views, or one of a few choices, as iOS's segments. They have one
/// width and one line: larger text is set as large as fits.
class _Segments<T extends Object> extends StatelessWidget {
  const _Segments({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.badges = const {},
    this.wide = false,
  });

  final String label;
  final T? value;
  final List<(T, String)> options;
  final Map<int, (int, String)> badges;
  final bool wide;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final segments = CupertinoSlidingSegmentedControl<T>(
      groupValue: value,
      proportionalWidth: !wide,
      onValueChanged: onChanged,
      children: {
        for (final (i, (option, name)) in options.indexed)
          option: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    softWrap: false,
                    style: context.type(
                      13,
                      option == value ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  if (badges[i] case (final count, final said))
                    Semantics(
                      label: said,
                      excludeSemantics: true,
                      child: _Count(count, waits: true),
                    ),
                ],
              ),
            ),
          ),
      },
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: wide
          ? SizedBox(width: double.infinity, child: segments)
          : segments,
    );
  }
}

/// How much of an estimate or a budget is gone; what goes over it is red.
class _Spent extends StatelessWidget {
  const _Spent(this.spent, {required this.of, this.hue});

  final int spent, of;
  final Color? hue;

  @override
  Widget build(BuildContext context) {
    final whole = math.max(1, math.max(spent, of));
    return ExcludeSemantics(
      child: SizedBox(
        height: 6,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (part, color) in [
                (math.min(spent, of), hue ?? context.accent),
                (
                  math.max(0, spent - of),
                  context.ios(CupertinoColors.systemRed),
                ),
                (
                  math.max(0, of - spent),
                  context.ios(CupertinoColors.systemFill),
                ),
              ])
                if (part > 0)
                  Expanded(
                    flex: math.max(1, part * 1000 ~/ whole),
                    child: ColoredBox(color: color),
                  ),
            ],
          ),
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
    final sum = parts.fold(0.0, (sum, part) => sum + part.value);
    return RawPartsMeter(
      parts: parts,
      total: left == null ? null : sum + left!.$1,
      freeLabel: left?.$2,
      formatValue: (minutes) => say(minutes.round()),
      semanticLabel: label,
      builder: (context, details) {
        final all = [...details.parts, ?details.free];
        Color colorOf(int i) => i < parts.length
            ? parts[i].color!
            : context.ios(CupertinoColors.systemFill);
        final active = details.active;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RawPartsMeterBar(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: SizedBox(
                    height: 18,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 1,
                      children: [
                        for (final (i, part) in all.indexed)
                          if (part.share > 0)
                            Expanded(
                              flex: math.max(1, (part.share * 1000).round()),
                              child: ColoredBox(
                                color: colorOf(i).withValues(
                                  alpha: active == null || active == i
                                      ? colorOf(i).a
                                      : colorOf(i).a * .3,
                                ),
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
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      spacing: 8,
                      children: [
                        Icon(
                          CupertinoIcons.circle_fill,
                          size: 10,
                          color: colorOf(i),
                        ),
                        Expanded(
                          child: Text(part.label, style: context.type(15)),
                        ),
                        Text(
                          part.valueText,
                          style: context
                              .type(15)
                              .copyWith(color: context.quiet),
                        ),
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

/// Who worked on what.
class _HoursTable extends StatelessWidget {
  const _HoursTable({
    required this.label,
    required this.projects,
    required this.rows,
  });

  final String label;
  final List<String> projects;
  final List<(String, List<int>)> rows;

  static int _sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    final strong = context.type(15, FontWeight.w600);
    final quiet = context.type(13).copyWith(color: context.quiet);
    Widget cell(String words, TextStyle style) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(words, textAlign: TextAlign.end, style: style),
    );
    Widget figure(int minutes, {bool total = false}) => cell(
      minutes == 0 ? '–' : w.duration(minutes),
      total ? strong : context.type(15),
    );
    final line = BorderSide(
      width: 0,
      color: context.ios(CupertinoColors.separator),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: _Group(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Table(
          columnWidths: {
            0: const FlexColumnWidth(2),
            for (var i = 1; i < projects.length + 2; i++)
              i: const FlexColumnWidth(),
          },
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          border: TableBorder(horizontalInside: line),
          children: [
            TableRow(
              children: [
                Text(w.name, style: quiet),
                for (final project in projects)
                  cell(c.projectName(project), quiet),
                cell(w.total, quiet),
              ],
            ),
            for (final (who, minutes) in rows)
              TableRow(
                children: [
                  Row(
                    spacing: 10,
                    children: [
                      ExcludeSemantics(child: _Face(who, size: 28)),
                      Flexible(
                        child: Text(c.personName(who), style: context.type(15)),
                      ),
                    ],
                  ),
                  for (final minutes in minutes) figure(minutes),
                  figure(_sum(minutes), total: true),
                ],
              ),
            TableRow(
              children: [
                Text(w.everybody, style: strong),
                for (final i in projects.indexed)
                  figure(
                    _sum([for (final (_, minutes) in rows) minutes[i.$1]]),
                    total: true,
                  ),
                figure(
                  _sum([for (final (_, minutes) in rows) _sum(minutes)]),
                  total: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The hours of a few days as Screen Time draws them, one of them [lit]. A press
/// on a day lights it, where the page listens.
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

  static const _height = 128.0;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    final hours = math.max(1, (minutes.fold(0, math.max) / 60).ceil());
    final line = BorderSide(
      width: 0,
      color: context.ios(CupertinoColors.separator),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          SizedBox(
            height: _height,
            child: Stack(
              children: [
                // The most and the half, with their hours at the end.
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: Column(
                      children: [
                        for (final share in [hours, hours / 2])
                          Expanded(
                            child: Container(
                              alignment: AlignmentDirectional.topEnd,
                              decoration: BoxDecoration(
                                border: Border(top: line),
                              ),
                              child: Text(
                                w.duration((share * 60).round()),
                                style: context
                                    .type(11)
                                    .copyWith(color: context.quiet),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 0,
                  end: 44,
                  top: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(border: Border(bottom: line)),
                    child: Row(
                      children: [
                        for (final (i, _) in names.indexed)
                          Expanded(child: _bar(context, i, hours * 60)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 44),
            child: Row(
              children: [
                for (final (i, name) in names.indexed)
                  Expanded(
                    child: ExcludeSemantics(
                      child: StintTitle(
                        name,
                        among: names,
                        alignment: Alignment.center,
                        style: context
                            .type(
                              13,
                              i == lit ? FontWeight.w600 : FontWeight.w400,
                            )
                            .copyWith(
                              color: i == lit
                                  ? context.accentInk
                                  : context.quiet,
                            ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(BuildContext context, int i, int most) {
    final press = onPressed;
    return Semantics(
      label: spoken?[i] ?? names[i],
      value: context.words.duration(minutes[i]),
      selected: press == null ? null : i == lit,
      button: press != null,
      excludeSemantics: true,
      onTap: press == null ? null : () => press(i),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: press == null ? null : () => press(i),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: AnimatedFractionallySizedBox(
            duration: context.still
                ? Duration.zero
                : const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            widthFactor: .62,
            heightFactor: minutes[i] / most,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(5),
                ),
                color: i == lit
                    ? context.accent
                    : context.accent.withValues(alpha: .35),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

/// How far a project is.
class _Steps extends StatelessWidget {
  const _Steps(this.names, {required this.now});

  final List<String> names;
  final int now;

  @override
  Widget build(BuildContext context) {
    final at = math.min(now, names.length - 1);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Text(
                  names[at],
                  style: context.type(15, FontWeight.w600),
                ),
              ),
              Text(
                RawWidgetsLocalizations.of(context)
                    .tourStepLabel(at + 1, names.length),
                style: context.type(13).copyWith(color: context.quiet),
              ),
            ],
          ),
          Row(
            spacing: 4,
            children: [
              for (final i in names.indexed)
                Expanded(
                  child: SizedBox(
                    height: 5,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: const StadiumBorder(),
                        color: i.$1 <= now
                            ? context.accent
                            : context.ios(CupertinoColors.systemFill),
                      ),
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

/// A text with what went and what came in its place, line by line.
class _Change extends StatelessWidget {
  const _Change(this.lines);

  final List<RawCodeLine> lines;

  @override
  Widget build(BuildContext context) {
    final style = context.type(15);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final line in lines)
            ColoredBox(
              color: switch (line.change) {
                RawLineChange.added =>
                  context
                      .ios(CupertinoColors.systemGreen)
                      .withValues(alpha: .16),
                RawLineChange.removed =>
                  context.ios(CupertinoColors.systemRed).withValues(alpha: .1),
                _ => context.ios(CupertinoColors.quaternarySystemFill),
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Text(
                  line.text,
                  style: line.change == RawLineChange.removed
                      ? style.copyWith(
                          color: context.quiet,
                          decoration: TextDecoration.lineThrough,
                        )
                      : style,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A step that can't be taken back, slid to the end of its track, as one once
/// slid to answer the phone.
class _Slide extends StatelessWidget {
  const _Slide({
    required this.label,
    required this.working,
    required this.done,
    required this.icon,
    required this.onConfirm,
  });

  final String label, working, done;
  final IconData icon;
  final Future<void> Function() onConfirm;

  static const _height = 56.0, _inset = 4.0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: RawSlideToConfirm(
      label: label,
      workingLabel: working,
      doneLabel: done,
      onConfirm: onConfirm,
      thumbExtent: _height,
      builder: (context, details) {
        final busy =
            details.state == RawWorkState.working ||
            details.state == RawWorkState.done;
        final accent = context.accent;
        return DecoratedBox(
          decoration: ShapeDecoration(
            shape: StadiumBorder(
              side: details.states.contains(WidgetState.focused)
                  ? BorderSide(color: accent, width: 2.5)
                  : BorderSide.none,
            ),
            color: context.ios(CupertinoColors.tertiarySystemFill),
          ),
          child: SizedBox(
            height: _height,
            child: LayoutBuilder(
              builder: (context, box) {
                final at = (box.maxWidth - _height) * details.progress;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // What has been slid over is filled.
                    PositionedDirectional(
                      start: 0,
                      top: 0,
                      bottom: 0,
                      width: at + _height,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          shape: const StadiumBorder(),
                          color: accent.withValues(
                            alpha: details.progress == 0 ? 0 : .3,
                          ),
                        ),
                      ),
                    ),
                    ExcludeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: _height + 4,
                        ),
                        child: Opacity(
                          opacity: busy ? 1 : (1 - details.progress),
                          child: Text(
                            details.label,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            style: context
                                .type(17)
                                .copyWith(color: busy ? null : context.quiet),
                          ),
                        ),
                      ),
                    ),
                    if (details.isArmed)
                      PositionedDirectional(
                        end: _inset,
                        width: _height - 2 * _inset,
                        height: _height - 2 * _inset,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: accent, width: 2),
                          ),
                        ),
                      ),
                    PositionedDirectional(
                      start: _inset + at,
                      width: _height - 2 * _inset,
                      height: _height - 2 * _inset,
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: CupertinoColors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x26000000),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: details.state == RawWorkState.working
                              ? const CupertinoActivityIndicator(
                                  color: Color(0xff3c3c43),
                                )
                              : Icon(
                                  details.state == RawWorkState.done
                                      ? CupertinoIcons.check_mark
                                      : icon,
                                  size: 24,
                                  color: CupertinoColors
                                      .systemBlue
                                      .highContrastColor,
                                ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    ),
  );
}

/// The tasks by their stage: a list for each, its cards white on the page's grey.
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

  static final _round = BorderRadius.circular(12);

  /// The colour of each stage, on the line under its name.
  static const _stages = [
    CupertinoColors.systemGrey,
    CupertinoColors.systemBlue,
    CupertinoColors.systemRed,
    CupertinoColors.systemGreen,
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gaps = 48.0;
      final least = leastStage(context);
      // Where the stages don't all fit, they go on to the window's edges.
      final over = box.maxWidth >= 4 * least + gaps
          ? 0.0
          : _Page.marginOf(context);
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -over,
            right: -over,
            top: 0,
            bottom: 0,
            child: RawBoard<Task>(
              padding: EdgeInsets.symmetric(horizontal: over),
              semanticLabel: label,
              columns: columns,
              columnWidth: math.max(
                least,
                ((box.maxWidth - gaps) / 4).floorToDouble(),
              ),
              columnSpacing: 16,
              itemSpacing: 10,
              itemsPadding: const EdgeInsets.only(top: 2, bottom: 24),
              keyOf: (task) => task.id,
              labelOf: (task) => context.words.text(task.title),
              canMove: canMove,
              onMove: onMove,
              onActivate: onOpen,
              slotBuilder: (context) => DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: _round,
                  color: context.ios(CupertinoColors.tertiarySystemFill),
                ),
              ),
              columnBuilder: (context, column, cards) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                    child: Row(
                      spacing: 8,
                      children: [
                        Icon(
                          CupertinoIcons.circle_fill,
                          size: 9,
                          color: context.ios(_stages[column.index]),
                        ),
                        Flexible(
                          child: Semantics(
                            header: true,
                            child: Text(
                              column.column.label,
                              style: context.type(17, FontWeight.w600),
                            ),
                          ),
                        ),
                        Text(
                          context.words.number(column.count),
                          style: context
                              .type(17)
                              .copyWith(color: context.quiet),
                        ),
                      ],
                    ),
                  ),
                  // The column a card would go to answers.
                  AnimatedContainer(
                    duration: context.still
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    height: 3,
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: ShapeDecoration(
                      shape: const StadiumBorder(),
                      color: column.isTarget
                          ? context.accent
                          : context.ios(CupertinoColors.tertiarySystemFill),
                    ),
                  ),
                  Expanded(child: cards),
                ],
              ),
              itemBuilder: (context, task, details) => AnimatedBuilder(
                animation: details.lift,
                builder: (context, child) {
                  final states = details.states;
                  final up = context.still
                      ? (details.isDragged ? 1.0 : 0.0)
                      : details.lift.value.clamp(0.0, 1.0);
                  return Transform.scale(
                    scale: 1 + .03 * up,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: _round,
                        color: Color.alphaBlend(
                          states.contains(WidgetState.pressed) &&
                                  !details.isDragged
                              ? context.ios(
                                  CupertinoColors.quaternarySystemFill,
                                )
                              : const Color(0x00000000),
                          context.ios(
                            CupertinoColors.secondarySystemGroupedBackground,
                          ),
                        ),
                        border: states.contains(WidgetState.focused)
                            ? Border.all(color: context.accent, width: 2.5)
                            : null,
                        boxShadow: [
                          if (up > 0)
                            BoxShadow(
                              color: Color.fromRGBO(0, 0, 0, .2 * up),
                              blurRadius: 24 * up,
                              offset: Offset(0, 10 * up),
                            ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: SizedBox(width: double.infinity, child: child),
                      ),
                    ),
                  );
                },
                child: card(task),
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// A card of the tour, beside what it speaks of.
class _TourCard extends StatelessWidget {
  const _TourCard(this.tour, this.step);

  final RawTourDetails tour;
  final (String, String) step;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    Widget key(
      String name,
      String label,
      VoidCallback onPressed, {
      bool main = false,
    }) => _Plain(
      key: ValueKey(name),
      autofocus: main,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      onPressed: onPressed,
      child: Text(
        label,
        style: context
            .type(15, main ? FontWeight.w600 : FontWeight.w400)
            .copyWith(color: context.accentInk),
      ),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: _Raised(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  key: ValueKey(tour.step),
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        tour.stepLabel,
                        style: context.type(13).copyWith(color: context.quiet),
                      ),
                      Text(step.$1, style: context.type(17, FontWeight.w600)),
                      Text(step.$2, style: context.type(15)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OverflowBar(
                alignment: MainAxisAlignment.end,
                overflowAlignment: OverflowBarAlignment.end,
                children: [
                  if (!tour.isLast)
                    key('skip', words.tourSkipButtonLabel, tour.skip),
                  if (tour.back case final back?)
                    key('back', words.backButtonTooltip, back),
                  // Keyed, so it keeps the focus as Next turns to Done.
                  key(
                    'next',
                    tour.isLast
                        ? words.doneButtonLabel
                        : words.tourNextButtonLabel,
                    tour.next,
                    main: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A surface that floats over the page.
class _Raised extends StatelessWidget {
  const _Raised({required this.child, this.radius = 14});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      color: context.ios(CupertinoColors.tertiarySystemBackground),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 32,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: ClipRRect(borderRadius: BorderRadius.circular(radius), child: child),
  );
}
