part of '../stint_material_expressive.dart';

const _agentSigns = <String, IconData>{
  'quill': ExpressiveSymbols.edit,
  'tally': ExpressiveSymbols.barChart,
  'pin': ExpressiveSymbols.pushPin,
};

/// Every project has a figure of its own, with its sign on it.
const _projectFigures = <(ExpressiveMaterialShape, IconData)>[
  (ExpressiveMaterialShape.arch, ExpressiveSymbols.dashboard),
  (ExpressiveMaterialShape.clover4Leaf, ExpressiveSymbols.book),
  (ExpressiveMaterialShape.gem, ExpressiveSymbols.palette),
  (ExpressiveMaterialShape.pentagon, ExpressiveSymbols.flag),
  (ExpressiveMaterialShape.slanted, ExpressiveSymbols.print),
];

/// The figures a new project can have.
const _newFigures = <(ExpressiveMaterialShape, IconData)>[
  (ExpressiveMaterialShape.clover8Leaf, ExpressiveSymbols.eco),
  (ExpressiveMaterialShape.pill, ExpressiveSymbols.map),
  (ExpressiveMaterialShape.cookie9Sided, ExpressiveSymbols.photoCamera),
  (ExpressiveMaterialShape.puffy, ExpressiveSymbols.palette),
  (ExpressiveMaterialShape.oval, ExpressiveSymbols.pets),
  (ExpressiveMaterialShape.flower, ExpressiveSymbols.spa),
  (ExpressiveMaterialShape.softBurst, ExpressiveSymbols.campaign),
  (ExpressiveMaterialShape.sunny, ExpressiveSymbols.store),
];

/// The [i]th pair of a ground and its ink.
(Color, Color) _toneOf(BuildContext context, int i) {
  final colors = context.colors;
  return switch (i % 5) {
    0 => (colors.primaryContainer, colors.onPrimaryContainer),
    1 => (colors.tertiaryContainer, colors.onTertiaryContainer),
    2 => (colors.secondaryFixedDim, colors.onSecondaryFixed),
    3 => (colors.tertiaryFixedDim, colors.onTertiaryFixed),
    _ => (colors.primaryFixedDim, colors.onPrimaryFixed),
  };
}

/// The [i]th colour of a bar with parts.
Color _shadeOf(BuildContext context, int i) {
  final colors = context.colors;
  // In the dark a fixed colour is the same as the one it is fixed from.
  final dark = context.expressiveTheme.brightness == Brightness.dark;
  final all = [
    colors.primary,
    colors.tertiary,
    colors.secondary,
    dark ? colors.primaryContainer : colors.primaryFixedDim,
    dark ? colors.tertiaryContainer : colors.tertiaryFixedDim,
    colors.outline,
    dark ? colors.secondaryContainer : colors.secondaryFixedDim,
    colors.onSurfaceVariant,
  ];
  return all[math.max(0, i) % all.length];
}

OutlinedBorder _round(double corner) =>
    ExpressiveCornerBorder.all(ExpressiveCornerSize.dp(corner));

/// A teammate's picture: a person is round, with initials; an agent is a flower
/// of the primary colour with a sign, so that nobody takes one for the other.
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
    final (ground, ink) = sign == null
        ? _toneOf(context, everybody.indexOf(who))
        : (context.colors.primary, context.colors.onPrimary);
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: ground,
              shape: ExpressiveMaterialShapeBorder(
                sign == null
                    ? ExpressiveMaterialShape.circle
                    : ExpressiveMaterialShape.cookie7Sided,
              ),
            ),
            child: Center(
              child: sign == null
                  ? Text(
                      initialsOf(context.words.avatarName(name)),
                      textScaler: TextScaler.noScaling,
                      style: context.type.labelLargeEmphasized.copyWith(
                        color: ink,
                        fontSize: size * .36,
                        height: 1,
                      ),
                    )
                  : ExpressiveIcon(
                      sign,
                      selected: true,
                      size: size * .5,
                      color: ink,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A project's figure, small without its sign.
class _ProjectMark extends StatelessWidget {
  const _ProjectMark(this.project, {this.small = false, this.size = 36});

  final String project;
  final bool small;
  final double size;

  @override
  Widget build(BuildContext context) {
    final at = math.max(0, everyProject.indexWhere((p) => p.id == project));
    final (figure, icon) = switch (context.crew.signOf(project)) {
      (:final sign, hue: _)? => _newFigures[sign],
      null => _projectFigures[at],
    };
    final (ground, ink) = _toneOf(context, at);
    final figured = ExpressiveMaterialShapeBorder(figure);
    // As wide as a small face, so that lists of both share their edges.
    if (small) {
      return Padding(
        padding: const EdgeInsets.all(2),
        child: SizedBox.square(
          dimension: 20,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: _shadeOf(context, at),
              shape: figured,
            ),
          ),
        ),
      );
    }
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: ShapeDecoration(color: ground, shape: figured),
        child: Center(
          child: ExpressiveIcon(
            icon,
            selected: true,
            size: size * .5,
            color: ink,
          ),
        ),
      ),
    );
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
            style: small
                ? context.type.labelLargeEmphasized.copyWith(
                    color: context.colors.primary,
                  )
                : context.type.titleLargeEmphasized,
          ),
        ),
      ),
      ?trailing,
    ],
  );
}

/// A button with a sign for its words.
class _SignAct extends StatelessWidget {
  const _SignAct(
    this.sign,
    this.label,
    this.onPressed, {
    this.hint,
    this.small = false,
    this.badge,
  });

  final StudioSign sign;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;
  final bool small;
  final (int, String)? badge;

  /// Whether it begins something: on a phone that floats over the page.
  bool get begins => sign == StudioSign.add || sign == StudioSign.write;

  @override
  Widget build(BuildContext context) {
    final button = ExpressiveIconButton(
      ExpressiveIcon(_signs[sign]!),
      tooltip: hint ?? label,
      semanticLabel: label,
      size: small
          ? ExpressiveIconButtonSize.extraSmall
          : ExpressiveIconButtonSize.small,
      onPressed: onPressed,
    );
    return switch (badge) {
      (final count, final said) when count > 0 => ExpressiveBadge.count(
        count,
        semanticLabel: said,
        child: button,
      ),
      _ => button,
    };
  }
}

/// A window's field to search in, as high as the buttons beside it.
class _SearchPill extends StatefulWidget {
  const _SearchPill({
    required this.hint,
    required this.clear,
    required this.controller,
    required this.onChanged,
  });

  final String hint, clear;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  State<_SearchPill> createState() => _SearchPillState();
}

class _SearchPillState extends State<_SearchPill> {
  final focus = FocusNode();

  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors, style = context.type.bodyMedium;
    return ListenableBuilder(
      listenable: Listenable.merge([widget.controller, focus]),
      builder: (context, _) => GestureDetector(
        excludeFromSemantics: true,
        behavior: HitTestBehavior.opaque,
        onTap: focus.requestFocus,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: colors.surfaceContainerHigh,
            shape: StadiumBorder(
              side: focus.hasFocus
                  ? BorderSide(color: colors.primary, width: 2)
                  : BorderSide.none,
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 14, end: 4),
              child: Row(
                spacing: 10,
                children: [
                  ExpressiveIcon(
                    ExpressiveSymbols.search,
                    size: 20,
                    color: colors.onSurfaceVariant,
                  ),
                  Expanded(
                    child: RawTextField(
                      controller: widget.controller,
                      focusNode: focus,
                      hintText: widget.hint,
                      textInputAction: TextInputAction.search,
                      onChanged: widget.onChanged,
                      style: style.copyWith(color: colors.onSurface),
                      cursorColor: colors.primary,
                      selectionColor: colors.primary.withValues(alpha: .3),
                      builder: (context, field) => RawTextFieldHint(
                        field: field,
                        hint: Text(
                          widget.hint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ),
                    ),
                  ),
                  if (widget.controller.text.isNotEmpty)
                    SizedBox.square(
                      dimension: 32,
                      child: ExpressiveIconButton(
                        const ExpressiveIcon(ExpressiveSymbols.close),
                        size: ExpressiveIconButtonSize.extraSmall,
                        semanticLabel: widget.clear,
                        tooltip: widget.clear,
                        onPressed: () {
                          widget.controller.clear();
                          widget.onChanged('');
                        },
                      ),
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

/// What belongs together, on a round ground of its own.
class _Group extends StatelessWidget {
  const _Group({
    this.padding = EdgeInsets.zero,
    this.color,
    required this.child,
  });

  final EdgeInsets padding;
  final Color? color;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: color ?? context.colors.surfaceContainer,
      shape: _round(24),
    ),
    child: StintRoom(padding: padding, child: child),
  );
}

/// What is carried, over the page.
class _Lifted extends StatelessWidget {
  const _Lifted({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: RawShapeDecoration(
      color: context.colors.surfaceContainerHigh,
      shape: _round(20),
      shadows: [
        BoxShadow(
          color: context.colors.shadow.withValues(alpha: .24),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: child,
  );
}

/// Rows that belong together: each on a ground of its own, a hair apart, the
/// whole of them round at its corners. What is no row of its own is set
/// [inset].
class _Rows extends StatelessWidget {
  const _Rows(this.rows, {this.inset = false});

  final List<Widget> rows;
  final bool inset;

  static const gap = 2.0;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: gap,
    children: [
      for (final (i, row) in rows.indexed)
        _InRows(
          first: i == 0,
          last: i == rows.length - 1,
          child: inset && row is! _Row ? _Inset(child: row) : row,
        ),
    ],
  );
}

/// Where a row stands among its neighbours: its outer corners are round. A row
/// among none is round at all of them.
class _InRows extends InheritedWidget {
  const _InRows({
    required this.first,
    required this.last,
    required super.child,
  });

  final bool first, last;

  static const _outer = ExpressiveCornerSize.dp(20),
      _inner = ExpressiveCornerSize.dp(4);

  static ExpressiveCornerBorder shapeOf(BuildContext context) {
    final rows = context.dependOnInheritedWidgetOfExactType<_InRows>();
    final top = rows?.first ?? true ? _outer : _inner;
    final bottom = rows?.last ?? true ? _outer : _inner;
    return ExpressiveCornerBorder(
      topStart: top,
      topEnd: top,
      bottomStart: bottom,
      bottomEnd: bottom,
    );
  }

  @override
  bool updateShouldNotify(_InRows old) =>
      first != old.first || last != old.last;
}

/// A line of a form or of Settings among the rows.
class _Inset extends StatelessWidget {
  const _Inset({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: context.colors.surfaceContainer,
      shape: _InRows.shapeOf(context),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Center(heightFactor: 1, child: child),
      ),
    ),
  );
}

/// What a press on [child] does. Its [label] is heard in the place of what it
/// shows, and its corners give way under the press.
class _Told extends StatelessWidget {
  const _Told({
    this.label,
    this.value,
    this.selected,
    this.checked,
    this.shape,
    this.pressed,
    this.color = const Color(0x00000000),
    this.ink,
    required this.onTap,
    required this.child,
  });

  final String? label, value;
  final bool? selected, checked;
  final OutlinedBorder? shape, pressed;
  final Color color;
  final Color? ink;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      label: label,
      value: value,
      selected: selected,
      checked: checked,
      child: ExpressivePressable(
        shapes: ExpressivePressShapes(
          shape: shape ?? _round(12),
          pressed: pressed,
        ),
        motion: ExpressiveMotionKey.fastSpatial,
        color: color,
        contentColor: ink ?? context.colors.onSurface,
        role: checked == null && onTap != null
            ? ExpressivePressRole.button
            : ExpressivePressRole.none,
        minimumInteractiveSize: false,
        focusInward: true,
        onPressed: onTap,
        child: label == null ? child : ExcludeSemantics(child: child),
      ),
    ),
  );
}

/// A row of a list.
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

  /// Whether a press checked it off; null where a press does something else.
  final bool? done;
  final String? label;
  final VoidCallback? onPressed, onHold;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors, type = context.type, act = this.act;
    final shape = _InRows.shapeOf(context);
    final ground = selected
        ? colors.secondaryContainer
        : colors.surfaceContainer;
    final ink = selected ? colors.onSecondaryContainer : colors.onSurface;
    final words = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(16, 10, act == null ? 16 : 0, 10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
          spacing: 14,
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
                    style: type.bodyLarge.copyWith(
                      color: done ?? false ? colors.onSurfaceVariant : ink,
                      decoration: done ?? false
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  if (facts case final facts?)
                    Text(
                      facts,
                      maxLines: factLines ?? 3,
                      overflow: TextOverflow.ellipsis,
                      style: type.bodyMedium.copyWith(
                        color: selected ? ink : colors.onSurfaceVariant,
                      ),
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
    return StintWholeRow(
      child: StintRow(
        // In a window its dots end where the words of the row would, their button
        // past them; a face and a button with words are all there is of them.
        past: context.isPhone || act is GiveTo || act is ExpressiveFilledButton
            ? 0
            : 7,
        control: act == null
            ? null
            : Padding(
                padding: EdgeInsetsDirectional.only(
                  end: act is GiveTo
                      ? 16
                      : act is ExpressiveFilledButton
                      ? 12
                      : context.isPhone
                      ? 8
                      : 0,
                ),
                child: act,
              ),
        row: onPressed == null
            ? DecoratedBox(
                decoration: ShapeDecoration(color: ground, shape: shape),
                child: words,
              )
            : _Told(
                label: label,
                selected: selected ? true : null,
                checked: done,
                shape: selected ? _round(20) : shape,
                pressed: _round(20),
                color: ground,
                ink: ink,
                onTap: onPressed,
                child: words,
              ),
      ),
    );
  }
}

/// The views of a page as a connected group of buttons; the open one is round.
/// Too many for the line, they are pulled along it.
class _Views extends StatelessWidget {
  const _Views(this.views, {required this.wide});

  final StudioViews views;
  final bool wide;

  static const _side = 8.0;

  @override
  Widget build(BuildContext context) {
    final style = context.type.labelLarge, count = views.names.length;
    final badge = MediaQuery.textScalerOf(context).scale(16) + 10;
    TextSpan name(int i, {required bool counted}) => TextSpan(
      text: views.names[i],
      children: [if (counted) TextSpan(text: '\u{a0}${views.counts![i]}')],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: views.label,
      child: LayoutBuilder(
        builder: (context, box) {
          double widthOf(int i, {required bool counted}) =>
              widthOfAll(context, [name(i, counted: counted)], style) +
              (views.badges.containsKey(i) ? badge : 0) +
              2 * _side +
              4;
          bool fits({required bool counted}) =>
              [for (var i = 0; i < count; i++) widthOf(i, counted: counted)]
                  .every((width) => width <= box.maxWidth / count);
          final fills = wide && fits(counted: false);
          // Where one doesn't fit in an equal part, each takes what its words
          // need and a share of the rest.
          final rest =
              box.maxWidth -
              [for (var i = 0; i < count; i++) widthOf(i, counted: false) - 2]
                  .reduce((a, b) => a + b);
          final shares = wide && !fills && rest >= 0;
          final side = fills
              ? _side
              : shares
              ? _side + rest / count / 2
              : 20.0;
          final counted =
              views.counts != null &&
              !shares &&
              (!fills || fits(counted: true));
          final group = ExpressiveSegmentedButton<int>(
            value: views.open,
            onChanged: (i) {
              if (i != views.open) views.onChanged(i);
            },
            kind: ExpressiveToggleButtonKind.tonal,
            expand: fills,
            style: ExpressiveComponentThemeData(
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: side),
              ),
            ),
            segments: [
              for (var i = 0; i < count; i++)
                ExpressiveButtonSegment(
                  i,
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      Text.rich(
                        name(i, counted: counted),
                        maxLines: 1,
                        softWrap: false,
                      ),
                      if (views.badges[i] case (final count, final said))
                        ExpressiveBadge(
                          semanticLabel: said,
                          label: Text(context.words.number(count)),
                        ),
                    ],
                  ),
                ),
            ],
          );
          return fills || shares
              ? group
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: group,
                );
        },
      ),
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
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    SizedBox(
                      width: box.maxWidth * .4,
                      child: Text(name, style: text.quiet),
                    ),
                    Expanded(
                      child: onPressed == null
                          ? Text(value, style: text.reading)
                          : Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: ExpressiveLink(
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
    final controller =
        widget.controller ??
        (own ??= TextEditingController(text: widget.value));
    return widget.wraps || widget.lines > 1
        ? ExpressiveTextArea(
            controller: controller,
            rounded: true,
            tonal: true,
            labelText: widget.label,
            hintText: widget.hint,
            errorText: widget.error,
            minLines: widget.wraps ? 1 : widget.lines,
            maxLines: widget.wraps ? 3 : widget.most ?? widget.lines,
            autofocus: widget.autofocus,
            textInputAction: widget.wraps ? TextInputAction.done : null,
            inputFormatters: widget.wraps
                ? [FilteringTextInputFormatter.singleLineFormatter]
                : null,
            onChanged: widget.onChanged,
          )
        : ExpressiveTextField(
            controller: controller,
            rounded: true,
            tonal: true,
            labelText: widget.label,
            hintText: widget.hint,
            errorText: widget.error,
            suffix: widget.unit == null ? null : Text(widget.unit!),
            keyboardType: widget.unit == null ? null : TextInputType.number,
            autofocus: widget.autofocus,
            onChanged: widget.onChanged,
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
      spacing: 8,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: label, semanticsLabel: ''),
              if (aside != null)
                TextSpan(
                  text: '\u{2002}$aside',
                  style: context.kit.text(context).quiet,
                ),
            ],
          ),
          style: context.type.labelLarge.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        child,
        if (error case final error?)
          ExpressiveFieldError(Text(error), inset: false),
      ],
    ),
  );
}

/// A field that opens one of the look's own pickers.
class _Opens extends StatefulWidget {
  const _Opens({
    required this.label,
    required this.value,
    required this.icon,
    required this.onPressed,
  });

  final String label, value;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  State<_Opens> createState() => _OpensState();
}

class _OpensState extends State<_Opens> {
  late final shown = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(_Opens old) {
    super.didUpdateWidget(old);
    shown.text = widget.value;
  }

  @override
  void dispose() {
    shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Told(
    label: widget.label,
    value: widget.value,
    shape: _round(16),
    onTap: widget.onPressed,
    child: IgnorePointer(
      child: ExcludeFocus(
        child: SizedBox(
          width: double.infinity,
          child: ExpressiveTextField(
            controller: shown,
            readOnly: true,
            rounded: true,
            tonal: true,
            labelText: widget.label,
            trailing: ExpressiveIcon(widget.icon),
          ),
        ),
      ),
    ),
  );
}

/// A text with what went and what came in its place, line by line.
class _Change extends StatelessWidget {
  const _Change(this.lines);

  final List<RawCodeLine> lines;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors, style = context.type.bodyMedium;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ColoredBox(
        color: colors.surfaceContainerHighest,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final line in lines)
              ColoredBox(
                color: switch (line.change) {
                  RawLineChange.added => colors.primaryContainer,
                  RawLineChange.removed => colors.errorContainer,
                  _ => const Color(0x00000000),
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  child: Text(
                    line.text,
                    style: switch (line.change) {
                      RawLineChange.added => style.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                      RawLineChange.removed => style.copyWith(
                        color: colors.onErrorContainer,
                        decoration: TextDecoration.lineThrough,
                      ),
                      _ => style.copyWith(color: colors.onSurface),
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
            i < parts.length ? parts[i].color! : colors.surfaceContainerHighest;
        final active = details.active;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RawPartsMeterBar(
              child: Padding(
                // More to point at than the bar itself.
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: SizedBox(
                  height: 16,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 3,
                    children: [
                      for (final (i, part) in all.indexed)
                        if (part.share > 0)
                          Expanded(
                            flex: math.max(1, (part.share * 1000).round()),
                            child: AnimatedOpacity(
                              opacity: active == null || active == i ? 1 : .3,
                              duration: const Duration(milliseconds: 150),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: colorOf(i),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                            ),
                          ),
                    ],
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
    dimension: 10,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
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
        spacing: 6,
        children: [
          for (final (i, name) in names.indexed)
            Expanded(
              child: _Told(
                label: spoken?[i] ?? name,
                value: w.duration(minutes[i]),
                selected: onPressed == null ? null : i == lit,
                shape: _round(16),
                onTap: onPressed == null ? null : () => onPressed!(i),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    SizedBox(
                      height: 128,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: colors.surfaceContainerHighest,
                          shape: const StadiumBorder(),
                        ),
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: ExpressiveSpringValue(
                            value: minutes[i] == 0
                                ? 0
                                : .3 + .7 * minutes[i] / most,
                            motion: ExpressiveMotionKey.defaultSpatial,
                            builder: (context, share, child) =>
                                FractionallySizedBox(
                                  widthFactor: 1,
                                  heightFactor: share.clamp(0, 1),
                                  child: child,
                                ),
                            child: ExpressiveSpringColor(
                              value: i == lit
                                  ? colors.primary
                                  : colors.primaryContainer,
                              motion: ExpressiveMotionKey.fastEffects,
                              builder: (context, color, _) => DecoratedBox(
                                decoration: ShapeDecoration(
                                  color: color,
                                  shape: const StadiumBorder(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      name,
                      maxLines: 1,
                      softWrap: false,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.fade,
                      style:
                          (i == lit
                                  ? context.type.labelMediumEmphasized
                                  : context.type.labelMedium)
                              .copyWith(
                                color: i == lit
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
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
        height: 10,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 3,
          children: [
            for (final (part, color) in [
              (math.min(spent, of), colors.primary),
              (math.max(0, spent - of), colors.error),
              (math.max(0, of - spent), colors.surfaceContainerHighest),
            ])
              if (part > 0)
                Expanded(
                  flex: math.max(1, part * 1000 ~/ whole),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: color,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

/// How far a project is: a figure for each step, the ones behind it in bloom.
class _Steps extends StatelessWidget {
  const _Steps(this.names, {required this.now});

  final List<String> names;
  final int now;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors, text = context.kit.text(context);
    final at = math.min(now, names.length - 1);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(child: Text(names[at], style: text.name)),
              Text(
                RawWidgetsLocalizations.of(context)
                    .tourStepLabel(at + 1, names.length),
                style: text.small,
              ),
            ],
          ),
          Row(
            spacing: 6,
            children: [
              for (final i in names.indexed)
                _Figure(
                  i.$1 < now
                      ? ExpressiveMaterialShape.flower
                      : i.$1 == now
                      ? ExpressiveMaterialShape.cookie7Sided
                      : ExpressiveMaterialShape.circle,
                  size: 20,
                  color: i.$1 <= now
                      ? colors.primary
                      : colors.surfaceContainerHighest,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A field one types a name in, or picks it from the list that opens. Left with
/// anything else, it goes back to what was chosen.
class _Seeks<T extends Object> extends StatefulWidget {
  const _Seeks({
    required this.label,
    required this.hint,
    required this.error,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String? hint, error;
  final T? value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  State<_Seeks<T>> createState() => _SeeksState<T>();
}

class _SeeksState<T extends Object> extends State<_Seeks<T>> {
  late final typed = TextEditingController(text: chosen);
  late final focus = FocusNode()..addListener(_left);

  String get chosen =>
      widget.options.where((o) => o.$1 == widget.value).firstOrNull?.$2 ?? '';

  void _left() {
    if (!focus.hasFocus && typed.text != chosen) typed.text = chosen;
  }

  @override
  void didUpdateWidget(_Seeks<T> old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value || !focus.hasFocus) typed.text = chosen;
  }

  @override
  void dispose() {
    focus.dispose();
    typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExpressiveCombobox<T>(
    controller: typed,
    focusNode: focus,
    rounded: true,
    tonal: true,
    labelText: widget.label,
    semanticLabel: widget.label,
    hintText: widget.hint,
    errorText: widget.error,
    options: [
      for (final (value, name) in widget.options)
        ExpressiveSelectOption(value, name),
    ],
    emptyBuilder: (context) => Padding(
      padding: const EdgeInsets.all(16),
      child: Text(context.words.noMatches),
    ),
    onSelected: (option) => widget.onChanged(option.value),
  );
}

/// Who worked on what: a row for each teammate, the sum of all under them.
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
    final colors = context.colors, type = context.type;
    final strong = type.labelLargeEmphasized;
    Widget line(Widget name, List<Widget> figures) => Row(
      spacing: 12,
      children: [
        Expanded(flex: 2, child: name),
        for (final figure in figures)
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: figure,
            ),
          ),
      ],
    );
    Widget figure(int minutes, {bool total = false}) => Text(
      minutes == 0 ? '–' : w.duration(minutes),
      maxLines: 1,
      softWrap: false,
      style: total ? strong : type.bodyMedium,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: DefaultTextStyle.merge(
              style: type.labelMedium.copyWith(color: colors.onSurfaceVariant),
              child: line(Text(w.name), [
                for (final project in projects)
                  Text(c.projectName(project), textAlign: TextAlign.end),
                Text(w.total),
              ]),
            ),
          ),
          _Rows(inset: true, [
            for (final (who, minutes) in rows)
              line(
                Row(
                  spacing: 12,
                  children: [
                    ExcludeSemantics(child: _Face(who, size: 28)),
                    Flexible(
                      child: Text(c.personName(who), style: type.bodyLarge),
                    ),
                  ],
                ),
                [
                  for (final minutes in minutes) figure(minutes),
                  figure(_sum(minutes), total: true),
                ],
              ),
            line(Text(w.everybody, style: strong), [
              for (final i in projects.indexed)
                figure(
                  _sum([for (final (_, minutes) in rows) minutes[i.$1]]),
                  total: true,
                ),
              figure(
                _sum([for (final (_, minutes) in rows) _sum(minutes)]),
                total: true,
              ),
            ]),
          ]),
        ],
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
  Widget build(BuildContext context) => ExpressiveSlider(
    semanticLabel: widget.label,
    value: at,
    min: widget.min,
    max: widget.max,
    size: ExpressiveSliderSize.medium,
    valueLabel: widget.say,
    onChanged: (value) {
      setState(() => at = value);
      widget.onChanged(value);
    },
  );
}
