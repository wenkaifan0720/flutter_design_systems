/// Gloss's lists: groups of rows in a well pressed into the porcelain, the
/// rows between engraved lines, and the letterpressed heads above them.
library;

import 'parts/part_style.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'display.dart' show GlossAvatar;
import 'fonts.dart';
import 'parts/glaze_state.dart';
import 'parts/menu_parts.dart'
    show glossKeyedGlow, glossLitFloor, glossRowGlaze;
import 'surface.dart';
import 'parts/content.dart';
import 'theme.dart';
import 'parts/corners.dart';

/// A section's head: its text letterpressed into the page, in sentence
/// case, 8 px above the well it heads, on the rows' keyline.
///
/// ```dart
/// const GlossSectionHeader(child: Text('Notifications'))
/// ```
class GlossSectionHeader extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// Instance style over [GlossThemeData.sectionHeaderStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  /// A head reading [child], [trailing] at its end (a count, a child button).
  const GlossSectionHeader({
    required this.child,
    this.style,
    super.key,
    this.trailing,
  });

  /// The text.
  final Widget child;

  /// Something at the end of the head.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).sectionHeaderStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: GlossSpacing.regular,
        end: GlossSpacing.tight,
        bottom: GlossSpacing.small,
      ),
      child: Semantics(
        header: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: glossContent(
                child,
                style: glossLetterpress(
                  theme.textTheme.caption.copyWith(color: c.textSecondary),
                  c,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Object?>('child', child));
  }
}

/// A group of rows in a well pressed into the porcelain, rounded 16, an
/// engraved line between rows from the text's keyline to the end. [header]
/// is letterpressed above it, [footer] under it.
///
/// ```dart
/// GlossWell(header: 'Account', children: [GlossListTile(title: Text('Name'), value: Text('Ada'), onTap: () {}), GlossListTile(title: Text('Email'), value: Text('ada@example.com'))])
/// ```
class GlossWell extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// Instance style over [GlossThemeData.wellStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  /// A well holding [children], one row each.
  const GlossWell({
    this.style,
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.dividerIndent,
  });

  /// The rows.
  final List<Widget> children;

  /// A head above the well.
  final String? header;

  /// A note under the well.
  final String? footer;

  /// Where the engraved lines start; the rows' words when null (past a
  /// leading glyph when the first row has one).
  final double? dividerIndent;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).wellStyle], const {}),
    _buildPart,
    decorate: false,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final styleOf = RawStyleOf([style, theme.wellStyle], const {});
    final direction = Directionality.of(context);
    final radius = glossCorner(theme, RawCorner.medium);
    final corners = glossCornersOf(theme, styleOf, RawCorner.medium, direction);
    final outer = corners ?? BorderRadius.circular(radius);
    final shape = glossMould(styleOf, theme);
    var face = GlossSurfaceDecoration.well(c, radius: radius).copyWith(
      corners: corners,
      shape: shape,
      side: styleOf.side,
      depth: styleOf.depth,
      shadows: styleOf.shadows,
      edge: styleOf.sideColor,
    );
    if (styleOf.backgroundColor != null) {
      face = face.glazed(styleOf.backgroundColor!);
    }
    final first = children.isEmpty ? null : children.first;
    final indent =
        dividerIndent ??
        (first is GlossListTile && first.leading != null
            ? GlossListTile.leadingExtent - 24 + first.leadingSize
            : GlossSpacing.regular);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) GlossSectionHeader(child: Text(header!)),
        GlossSurface(
          decoration: face,
          child: GlossGroupMould(
            corners: outer,
            shape: shape,
            child: GlossGroundScope(
              ground: GlossGround.well,
              child: ClipPath(
                clipper: shape == null
                    ? ShapeBorderClipper(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadiusDirectional.only(
                            topStart: outer.topLeft,
                            topEnd: outer.topRight,
                            bottomStart: outer.bottomLeft,
                            bottomEnd: outer.bottomRight,
                          ),
                        ),
                        textDirection: direction,
                      )
                    : ShapeBorderClipper(
                        shape: shape,
                        textDirection: direction,
                      ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, row) in children.indexed) ...[
                      // The line stops at the well's wall, not across it.
                      if (i > 0)
                        GlossEngravedLine(indent: indent, endIndent: 2),
                      row,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: GlossSpacing.regular,
              end: GlossSpacing.regular,
              top: GlossSpacing.small,
            ),
            child: Text(footer!, style: theme.textTheme.secondary),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('header', header, defaultValue: null))
      ..add(StringProperty('footer', footer, defaultValue: null))
      ..add(IntProperty('rows', children.length));
  }
}

/// A row: [title], a [subtitle] under it, a [leading] glyph, and at its end
/// a [value], a [trailing] control or a chevron when it opens
/// something. A press shades the well's base under it; [selected] lights
/// the well's floor under the row, a jade gel inset 4 px with its corners
/// concentric with the well's.
///
/// A screen reader hears the row by its text, a tag at its end among them;
/// a [GlossAvatar] at its start stays out, the title naming what it
/// pictures. A row without [onTap] is one node with its control, the title
/// naming the switch at its end, as Flutter's `SwitchListTile` is; a row
/// that opens something keeps a control at its end (its menu) a node of its
/// own, as a Material `ListTile` does.
///
/// ```dart
/// GlossListTile(leading: const Icon(LucideIcons.bell), title: Text('Reminders'), trailing: GlossSwitch(value: true, onChanged: (value) {}))
/// ```
class GlossListTile extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A row titled [title].
  const GlossListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.value,
    this.onTap,
    this.selected = false,
    this.showChevron,
    this.isDestructiveAction = false,
    this.enabled = true,
    this.semanticLabel,
    this.leadingSize = 24,
    this.style,
  }) : assert(leadingSize > 0, 'A leading slot has a size.');

  /// The row's name.
  final Widget title;

  /// A second line.
  final Widget? subtitle;

  /// A glyph or a [GlossAvatar] at the row's start.
  final Widget? leading;

  /// A control or a tag at the row's end (a switch, a stepper, a status).
  final Widget? trailing;

  /// A value at the row's end.
  final Widget? value;

  /// Called on a press; null for a row that only shows.
  final VoidCallback? onTap;

  /// Whether the row is the one shown beside its list (a list and its
  /// detail): the well's floor lit under it, its glyph jade.
  final bool selected;

  /// Whether a chevron shows; by default when it opens something and has no
  /// [trailing].
  final bool? showChevron;

  /// Whether the row destroys something: ruby words.
  final bool isDestructiveAction;

  /// Whether the row takes presses.
  final bool enabled;

  /// What a screen reader says, when not the row's words.
  final String? semanticLabel;

  /// This row's own style, over [GlossThemeData.listTileStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  /// The square [leading] stands in: a glyph's, 24, by default; larger for
  /// a picture to make out (a file's thumbnail, 40 or more). The title
  /// starts after it, and a [GlossWell] of such rows starts its rules there.
  ///
  /// ```dart
  /// GlossListTile(leadingSize: 48, leading: GlossMedia(image: photo, aspectRatio: 1), title: Text('step-free-route.jpg'))
  /// ```
  final double leadingSize;

  /// Where a row's words start when it has a leading glyph.
  static const double leadingExtent =
      GlossSpacing.regular + 24 + GlossSpacing.medium;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).listTileStyle], const {}),
    _buildPart,
    pad: false,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    Widget body(Set<WidgetState> states) {
      final layered = RawStyleOf(
        [style, theme.listTileStyle],
        {...states, if (selected) WidgetState.selected},
      );
      final group = GlossGroupMould.maybeOf(context);
      final direction = Directionality.of(context);
      final own = RawStyleOf([style], layered.states);
      final outer =
          group?.corners ??
          glossCornersOf(theme, layered, RawCorner.medium, direction) ??
          BorderRadius.circular(glossCorner(theme, RawCorner.medium));
      final plate =
          glossCornersOf(theme, own, RawCorner.medium, direction) ??
          glossCornersInset(outer, 4)!;
      final ownOutline = glossShapeStyle(own);
      final plateShape = ownOutline.layers.isNotEmpty
          ? glossMould(own, theme)
          : glossInsetMould(group?.shape ?? glossMould(layered, theme), 4);
      final disabled = !enabled;
      final pressed = states.contains(WidgetState.pressed);
      final ink =
          layered.foregroundColor ??
          (disabled
              ? c.textDisabled
              : isDestructiveAction
              ? c.danger
              : c.text);
      final muted = disabled
          ? c.textDisabled
          : selected &&
                c.textSecondary == const GlossColors.dark().textSecondary
          ? const Color(0xffdae2ec)
          : c.textSecondary;
      final glyph = disabled
          ? c.textDisabled
          : selected
          ? c.jadeText
          : isDestructiveAction
          ? c.danger
          : c.textSecondary;
      final chevron = showChevron ?? (onTap != null && trailing == null);
      final light = c.brightness == Brightness.light;
      // The floor under the row darkens as a finger presses it by day; by
      // night, where a darker dip hardly shows on the dark glass, it lights
      // instead, as the glaze under a pointer does.
      final floor = pressed
          ? (light ? const Color(0x14183048) : const Color(0x14FFFFFF))
          : const Color(0x00000000);
      final rowHeight = subtitle == null
          ? theme.rowHeight
          : theme.rowHeight + 16;
      final largeText = MediaQuery.textScalerOf(context).scale(10) >= 15;
      return glossAnimatedGlazePaint(
        context,
        glossGlazeOf(c, states),
        (light) => _RowPainter(
          colors: c,
          plateCorners: plate,
          plateShape: plateShape,
          floor: floor,
          pressed: pressed,
          hovered: states.contains(WidgetState.hovered),
          selected: selected && !disabled,
          focus: light,
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: rowHeight),
          child: Padding(
            padding:
                layered.padding(direction) ??
                const EdgeInsets.symmetric(
                  horizontal: GlossSpacing.regular,
                  vertical: GlossSpacing.small + 2,
                ),
            // A value at the end takes its own width (up to under half the
            // row), the title the rest, so the value sits at the row's end.
            child: LayoutBuilder(
              builder: (context, box) {
                final heading = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (leading != null) ...[
                      IconTheme.merge(
                        data: IconThemeData(
                          size: layered.iconSize ?? 22,
                          color: layered.iconColor ?? glyph,
                        ),
                        child: SizedBox.square(
                          dimension: leadingSize,
                          // An avatar at the start pictures what the title
                          // names: it stays out of the row's name, which
                          // would say the name twice.
                          child: Center(
                            child: leading is GlossAvatar
                                ? ExcludeSemantics(child: leading)
                                : leading,
                          ),
                        ),
                      ),
                      const SizedBox(width: GlossSpacing.medium),
                    ],
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RawCapCenter(
                            capHeightFactor: glossCapHeightFactor,
                            child: glossContent(
                              title,
                              style: theme.textTheme.body
                                  .copyWith(
                                    color: ink,
                                    fontWeight: FontWeight.w500,
                                    fontVariations: glossWeightAxis(
                                      FontWeight.w500,
                                    ),
                                  )
                                  .merge(layered.textStyle),
                            ),
                          ),
                          if (subtitle != null)
                            glossContent(
                              subtitle!,
                              style: theme.textTheme.secondary.copyWith(
                                color: muted,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
                final end = [
                  if (value != null) ...[
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: box.maxWidth.isFinite
                            ? box.maxWidth * 0.45
                            : double.infinity,
                      ),
                      // Centred on its capitals as the title is, so the two
                      // stand on one line.
                      child: RawCapCenter(
                        capHeightFactor: glossCapHeightFactor,
                        child: glossContent(
                          value!,
                          textAlign: TextAlign.end,
                          maxLines: largeText ? 2 : 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.body.copyWith(color: muted),
                        ),
                      ),
                    ),
                  ],
                  if (trailing != null) ...[
                    if (value != null)
                      const SizedBox(width: GlossSpacing.medium),
                    // The control at the end takes its own width, up to three
                    // fifths of the row, the title keeping the rest: a
                    // control isn't squeezed (a stepper keeps its well), and
                    // a long one never pushes the title out.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: box.maxWidth.isFinite
                            ? box.maxWidth * 0.6
                            : double.infinity,
                      ),
                      child: trailing,
                    ),
                  ],
                  if (chevron) ...[
                    if (value != null || trailing != null)
                      const SizedBox(width: GlossSpacing.small),
                    Transform.flip(
                      flipX: Directionality.of(context) == TextDirection.rtl,
                      child: SizedBox(
                        width: 8,
                        height: 14,
                        child: CustomPaint(
                          painter: GlossChevronPainter(
                            disabled ? c.textDisabled : c.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ];
                if (largeText && trailing != null) {
                  // Measure the actual words and control before deciding
                  // whether the control needs its own line; the words keep
                  // the row's start either way.
                  return _WordsAndEnd(
                    words: heading,
                    end: Row(mainAxisSize: MainAxisSize.min, children: end),
                  );
                }
                return Row(
                  children: [
                    Expanded(child: heading),
                    if (end.isNotEmpty)
                      SizedBox(
                        width: trailing != null || value != null
                            ? GlossSpacing.medium
                            : GlossSpacing.small,
                      ),
                    ...end,
                  ],
                );
              },
            ),
          ),
        ),
      );
    }

    if (onTap == null) {
      // A row without a press of its own is one node with its control (a
      // switch at its end), the title naming it, as Flutter's
      // SwitchListTile is.
      return MergeSemantics(
        child: Semantics(
          container: true,
          selected: selected ? true : null,
          label: semanticLabel,
          child: body({if (!enabled) WidgetState.disabled}),
        ),
      );
    }
    return RawButton(
      onPressed: enabled ? onTap : null,
      selected: selected,
      semanticSelected: selected ? true : null,
      semanticLabel: semanticLabel,
      // A control at the row's end (its menu, a switch) keeps a node of its
      // own, which a screen reader reaches apart from the row, as in a
      // Material ListTile; the row's words still name the row.
      mergeSemantics: trailing == null,
      builder: (context, states, _) => body(states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Object?>('title', title))
      ..add(
        DiagnosticsProperty<Object?>('subtitle', subtitle, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Object?>('value', value, defaultValue: null))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(DoubleProperty('leadingSize', leadingSize, defaultValue: 24));
  }
}

// A row's words and the part at its end, at a large text size: side by side
// when both fit, the words at the row's start and the end part at its end,
// centred on each other; else the end part takes a line of its own under the
// words, at the row's end. The words keep the row's start edge either way, as
// a Material ListTile's leading and title do (an OverflowBar aligns all its
// children one way once it stacks, which slid the glyph and title to the end).
class _WordsAndEnd extends MultiChildRenderObjectWidget {
  _WordsAndEnd({required Widget words, required Widget end})
    : super(children: [words, end]);

  @override
  _RenderWordsAndEnd createRenderObject(BuildContext context) =>
      _RenderWordsAndEnd(Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderWordsAndEnd renderObject,
  ) {
    renderObject.textDirection = Directionality.of(context);
  }
}

class _WordsAndEndData extends ContainerBoxParentData<RenderBox> {}

class _RenderWordsAndEnd extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _WordsAndEndData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _WordsAndEndData> {
  _RenderWordsAndEnd(this._textDirection);

  // Between the words and the end part side by side, and between the lines
  // when it stands under them.
  static const double _gap = GlossSpacing.medium;
  static const double _lineGap = GlossSpacing.small;

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _words => firstChild!;
  RenderBox get _end => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _WordsAndEndData) {
      child.parentData = _WordsAndEndData();
    }
  }

  bool _sideBySide(double words, double end, double width) =>
      words + _gap + end <= width;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _words.getMinIntrinsicWidth(double.infinity),
    _end.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _words.getMaxIntrinsicWidth(double.infinity) +
      _gap +
      _end.getMaxIntrinsicWidth(double.infinity);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(width, (child, w) => child.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(width, (child, w) => child.getMaxIntrinsicHeight(w));

  double _height(double width, double Function(RenderBox, double) of) {
    if (_sideBySide(
      _words.getMaxIntrinsicWidth(double.infinity),
      _end.getMaxIntrinsicWidth(double.infinity),
      width,
    )) {
      return math.max(of(_words, width), of(_end, width));
    }
    return of(_words, width) + _lineGap + of(_end, width);
  }

  ({Size size, Offset words, Offset end}) _place(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final loose = constraints.loosen();
    final words = layoutChild(_words, loose);
    final end = layoutChild(_end, loose);
    final rtl = textDirection == TextDirection.rtl;
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : words.width + _gap + end.width;
    final together = _sideBySide(words.width, end.width, width);
    final height = together
        ? math.max(words.height, end.height)
        : words.height + _lineGap + end.height;
    final size = constraints.constrain(Size(width, height));
    return (
      size: size,
      words: Offset(
        rtl ? size.width - words.width : 0,
        together ? (height - words.height) / 2 : 0,
      ),
      end: Offset(
        rtl ? 0 : size.width - end.width,
        together ? (height - end.height) / 2 : words.height + _lineGap,
      ),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _place(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final placed = _place(constraints, ChildLayoutHelper.dryLayoutChild);
    final loose = constraints.loosen();
    var highest = BaselineOffset.noBaseline;
    for (final (child, at) in [(_words, placed.words), (_end, placed.end)]) {
      highest = highest.minOf(
        BaselineOffset(child.getDryBaseline(loose, baseline)) + at.dy,
      );
    }
    return highest.offset;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  void performLayout() {
    final placed = _place(constraints, ChildLayoutHelper.layoutChild);
    size = placed.size;
    (_words.parentData! as _WordsAndEndData).offset = placed.words;
    (_end.parentData! as _WordsAndEndData).offset = placed.end;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

class _RowPainter extends CustomPainter {
  _RowPainter({
    required this.colors,
    required this.floor,
    required this.pressed,
    required this.hovered,
    required this.selected,
    required this.focus,
    required this.rtl,
    required this.plateCorners,
    required this.plateShape,
  });

  final GlossColors colors;
  final BorderRadius plateCorners;
  final OutlinedBorder? plateShape;
  final Color floor;
  final bool pressed;
  final bool hovered;
  final bool selected;
  final Color focus;
  final bool rtl;

  // Its plate fits 4 px inside the wall of the well.
  static const double _inset = 4;

  // The glaze's strength under the pointer alone (glossGlazeOf's hover):
  // the plate is whole from there, and the keys' strength above it lights
  // its rim.
  static const double _hover = 0.38;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (floor.a > 0) canvas.drawRect(rect, Paint()..color = floor);
    final plate = rect.deflate(_inset);
    final strength = colors.focus.a > 0 ? focus.a / colors.focus.a : 0.0;
    final lit = hovered ? math.min(1.0, strength / _hover) : 0.0;
    final keyed = (hovered ? (strength - _hover) / (1 - _hover) : strength)
        .clamp(0.0, 1.0);
    if (selected) {
      // The chosen row is the well's own floor lit, a jade gel level with
      // it, not a plate set on it; with the keys on it the gel's light glows
      // up from its foot.
      final glow = glossKeyedGlow(colors);
      _fromStart(
        canvas,
        plate,
        rtl,
        () => paintGlossSurface(
          canvas,
          plate,
          glossLitFloor(colors, corners: plateCorners).copyWith(
            shape: plateShape,
            glow: glow.withValues(alpha: glow.a * keyed),
          ),
          brightness: colors.brightness,
        ),
      );
      return;
    }
    // A press darkens the floor alone. Under the pointer the row's plate
    // glazes evenly across the whole row, inside its inset; the keys' row
    // takes the same glaze, the gel's light glowing up from its foot.
    if (pressed || colors.focus.a <= 0) return;
    if (lit <= 0 && keyed <= 0) return;
    _fromStart(
      canvas,
      plate,
      rtl,
      () => paintGlossSurface(
        canvas,
        plate,
        glossRowGlaze(
          colors,
          highlight: lit,
          keyed: keyed,
          radius: plateCorners.topLeft.x,
          corners: plateCorners,
        ).copyWith(shape: plateShape),
        brightness: colors.brightness,
      ),
    );
  }

  @override
  bool shouldRepaint(_RowPainter old) =>
      old.colors != colors ||
      old.floor != floor ||
      old.pressed != pressed ||
      old.hovered != hovered ||
      old.selected != selected ||
      old.focus != focus ||
      old.rtl != rtl ||
      old.plateShape != plateShape ||
      old.plateCorners != plateCorners;
}

// Gloss is lit once, from above and the reading start: right to left, what
// [paint] draws in [rect] (a face, even about its middle) is turned about
// its middle, so its light runs from the right.
void _fromStart(Canvas canvas, Rect rect, bool rtl, VoidCallback paint) {
  if (!rtl) {
    paint();
    return;
  }
  canvas
    ..save()
    ..translate(rect.center.dx * 2, 0)
    ..scale(-1, 1);
  paint();
  canvas.restore();
}

/// The chevron a row that opens something ends with: a fine stroke pointing
/// to the end side.
class GlossChevronPainter extends CustomPainter {
  /// A chevron in [color].
  GlossChevronPainter(this.color);

  /// Its colour.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(size.width * 0.15, size.height * 0.1)
        ..lineTo(size.width * 0.85, size.height * 0.5)
        ..lineTo(size.width * 0.15, size.height * 0.9),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(GlossChevronPainter old) => old.color != color;
}

/// A Gloss card: an object's tile, level porcelain glazed onto the page,
/// rounded 18, a light along its top and a soft shadow under it. Pressable
/// with [onTap]: a press settles it into the page.
///
/// ```dart
/// GlossCard(onTap: () {}, child: const Text('Miso aubergine'))
/// ```
class GlossCard extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A tile holding [child].
  const GlossCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(GlossSpacing.regular),
    this.semanticLabel,
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// Called on a press; null for a tile that only shows.
  final VoidCallback? onTap;

  /// The space inside its border.
  final EdgeInsetsGeometry padding;

  /// What a screen reader says for a pressable card.
  final String? semanticLabel;

  /// This card's own style, over [GlossThemeData.cardStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).cardStyle], const {}),
    _buildPart,
    pad: false,
    decorate: false,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    Widget tile(Set<WidgetState> states) {
      final layered = RawStyleOf([style, theme.cardStyle], states);
      var face = GlossSurfaceDecoration.porcelain(
        c,
        radius: glossCorner(theme, RawCorner.large),
      );
      if (layered.backgroundColor != null) {
        face = face.glazed(layered.backgroundColor!);
      }
      final pressed = states.contains(WidgetState.pressed);
      final direction = Directionality.of(context);
      // An app's corners for the card, its clip following them.
      final radii = glossCornersOf(theme, layered, RawCorner.large, direction);
      // Under the pointer the tile rises a little from the page, its
      // shadow deepening; the keys' tile also catches the sharp reflection
      // of a focused glaze; a press settles it.
      face = face.copyWith(
        edge: layered.sideColor,
        lift: pressed
            ? 0.1
            : states.contains(WidgetState.hovered)
            ? 0.7
            : 0.35,
        focus: glossFocusOf(
          c,
          focused: !pressed && states.contains(WidgetState.focused),
        ),
        corners: radii,
      );
      return AnimatedGlossSurface(
        decoration: face,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(
            glossCorner(theme, RawCorner.large),
          ),
          clipper: radii == null ? null : GlossCornerClipper(radii, direction),
          child: Padding(
            padding: layered.padding(Directionality.of(context)) ?? padding,
            // What it holds stands on its glaze.
            child: GlossGroundScope(ground: GlossGround.glaze, child: child),
          ),
        ),
      );
    }

    if (onTap == null) return tile(const {});
    return RawButton(
      onPressed: onTap,
      semanticLabel: semanticLabel,
      builder: (context, states, _) => tile(states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty('pressable', value: onTap != null, ifTrue: 'pressable'),
      )
      ..add(DiagnosticsProperty<EdgeInsetsGeometry>('padding', padding));
  }
}
