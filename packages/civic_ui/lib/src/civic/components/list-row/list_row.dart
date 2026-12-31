import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/option.dart';
import '../../parts/paint.dart';
import '../../parts/row_hover.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';
import '../avatar/avatar.dart';

/// A row of a list, with a [title] and what belongs to it.
///
/// With [onTap] the whole row is a link; set [opensInPlace] when it opens a
/// dialog or a sheet.
///
/// Put rows into a [CivicListGroup].
///
/// ```dart
/// CivicListGroup(
///   children: [
///     CivicListRow(
///       title: const Text('Resident permit, Zone B'),
///       subtitle: const Text('BRM-4821-K · Sent 3 November'),
///       trailing: const CivicTag(label: Text('In review'), tone: CivicTone.info),
///       onTap: () => openApplication('BRM-4821-K'),
///     ),
///   ],
/// )
/// ```
class CivicListRow extends StatelessWidget {
  /// A row with [title].
  const CivicListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.opensInPlace = false,
    this.showRule = true,
    this.showChevron = true,
    this.endIcon,
    this.selected = false,
    this.semanticLabel,
    this.semanticValue,
    this.style,
    this.focusNode,
  });

  /// The title.
  final Widget title;

  /// A second line under the title.
  final Widget? subtitle;

  /// Something before the title, such as an icon, an avatar or a checkbox.
  ///
  /// A screen reader skips an [Icon], an [Image] and a [CivicAvatar], so say in
  /// [title] what it means. Put another picture into an [ExcludeSemantics].
  /// Without [onTap], a press on the row changes a checkbox.
  final Widget? leading;

  /// Something after the title, such as a [CivicTag]. On a phone it is below
  /// the title.
  final Widget? trailing;

  /// Called when pressed; null makes it no link.
  final VoidCallback? onTap;

  /// Whether [onTap] opens something on this page, such as a dialog. A screen
  /// reader then calls it a button, not a link.
  final bool opensInPlace;

  /// Whether it has a line below it. In a [CivicListGroup] the group draws the
  /// lines.
  final bool showRule;

  /// Whether a row with [onTap] has an arrow or [endIcon] at its end.
  final bool showChevron;

  /// The icon at the end; an arrow when null.
  final Widget? endIcon;

  /// Whether its page is open beside the list. Only for a row with [onTap].
  final bool selected;

  /// The name for a screen reader; all texts of the row when null.
  final String? semanticLabel;

  /// A value that a screen reader says after the name, such as "Current step".
  /// Only for a row with [onTap].
  final String? semanticValue;

  /// Its style, over [CivicThemeData.listRowStyle].
  ///
  /// Doesn't use `fill`, `edge` and `shadows`.
  final CivicStyle? style;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// The least height of a row with [onTap].
  static const double minHeight = 56;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final acts = onTap != null;
    final grouped = _GroupScope.of(context);
    final heard = leading != null && !_onlyRepeats(leading!);
    // A row that names itself keeps its own words out of its node; a leading
    // that is heard stays in the tree beside them.
    Widget named(Widget words) => acts && heard && semanticLabel != null
        ? ExcludeSemantics(child: words)
        : words;
    // The row's style at rest: its rule, its outline and its size.
    final rest = RawStyleOf([style, t.listRowStyle], const {});
    // In a group only the row's own style shapes it: the group's corners clip
    // it, concentric.
    final outline = grouped
        ? civicNestedOutline(t, style, const {})
        : civicGivenOutlineOnly(t, rest);
    // Its words stand at the edge of a row on its own, so what is behind them
    // goes past it, as the focus does.
    final outset = grouped || outline != null ? 0.0 : CivicSpacing.s8;
    Widget body(Set<WidgetState> states, double focus) {
      final so = RawStyleOf([style, t.listRowStyle], states);
      final titleInk = Color.lerp(
        so.foregroundColor ?? t.textPrimary,
        t.onFocus,
        focus,
      )!;
      final subInk = Color.lerp(t.textSecondary, t.onFocus, focus)!;
      final lead = leading;
      final end = trailing;
      final sub = subtitle;
      final least = acts ? minHeight : 0.0;
      return ConstrainedBox(
        constraints: civicAsksSize(so)
            ? civicAskedBox(so, own: Size(0, least))
            : BoxConstraints(minHeight: least),
        child: Padding(
          padding:
              so.padding(Directionality.of(context)) ??
              EdgeInsets.symmetric(
                horizontal: grouped ? CivicSpacing.s16 : 0,
                vertical: CivicSpacing.s16,
              ),
          child: _RowLine(
            gap: CivicSpacing.s12,
            textScale: MediaQuery.textScalerOf(context).scale(16) / 16,
            leading: lead == null
                ? null
                : IconTheme.merge(
                    data: IconThemeData(
                      color: Color.lerp(t.action, t.onFocus, focus),
                      size: so.iconSize ?? 24,
                    ),
                    // Out of the row's name: a glyph or a monogram only
                    // repeats the title; a status goes in [trailing]. A
                    // control is heard.
                    child: heard ? lead : ExcludeSemantics(child: lead),
                  ),
            words: named(
              _Beside(
                gap: CivicSpacing.s12,
                phone:
                    (MediaQuery.maybeSizeOf(context)?.width ??
                        CivicLayout.medium) <
                    CivicLayout.medium,
                title: DefaultTextStyle.merge(
                  style: text.label
                      .merge(so.textStyle)
                      .copyWith(color: titleInk),
                  child: title,
                ),
                subtitle: sub == null
                    ? null
                    : DefaultTextStyle(
                        style: text.bodySmall.copyWith(color: subInk),
                        child: sub,
                      ),
                status: end,
              ),
            ),
            end: !(acts && showChevron)
                ? null
                : CivicGlyphSlot(
                    endIcon ?? const CivicGlyph(RawGlyph.chevronEnd),
                    size: so.iconSize ?? 24,
                    applyTextScaling: true,
                    color: Color.lerp(t.action, t.onFocus, focus),
                  ),
          ),
        ),
      );
    }

    final row = !acts
        ? MergeSemantics(child: body(const {}, 0))
        : RawButton(
            onPressed: onTap,
            focusNode: focusNode,
            semanticLabel: semanticLabel,
            semanticValue: semanticValue,
            excludeSemantics: semanticLabel != null && !heard,
            // A control before the words keeps a node of its own, which a
            // screen reader reaches apart; the words still name the row.
            mergeSemantics: !heard,
            role: opensInPlace ? RawButtonRole.button : RawButtonRole.link,
            semanticSelected: selected ? true : null,
            mouseCursor: SystemMouseCursors.click,
            // A pointer over the row greys it, a press a step deeper, so a
            // finger sees what it took; the keyboard's focus lays it on the
            // yellow plate, past its words when it stands on its own.
            builder: (context, states, _) => CivicSpringValue(
              value: states.contains(WidgetState.pressed)
                  ? 1
                  // In a row of more parts, the row greys under a pointer.
                  : states.contains(WidgetState.hovered) &&
                        !CivicRowHover.inRow(context)
                  ? 0.5
                  : 0,
              role: CivicMotionRole.press,
              effects: true,
              builder: (context, touch, _) => _clipped(
                context,
                outline,
                CustomPaint(
                  foregroundPainter: selected
                      ? _StartMark(
                          color: t.action,
                          direction: Directionality.of(context),
                          outset: outset,
                        )
                      : null,
                  child: CustomPaint(
                    painter: _RowFill(
                      outset: outset,
                      color: selected
                          ? Color.lerp(
                              t.secondaryFill,
                              t.secondaryEdge,
                              0.5 * touch.clamp(0.0, 1.0),
                            )!
                          : Color.lerp(
                              t.surface.withValues(alpha: 0),
                              Color.lerp(t.surface, civicRowWash(t), 0.6)!,
                              touch.clamp(0.0, 1.0),
                            )!,
                    ),
                    child: CivicSpringValue(
                      value: states.contains(WidgetState.focused) ? 1 : 0,
                      role: CivicMotionRole.focus,
                      effects: true,
                      builder: (context, focus, _) => CustomPaint(
                        painter: CivicSurfacePainter(
                          fill: t.focus.withValues(alpha: 0),
                          outset: grouped ? 0 : CivicSpacing.s8,
                          edgeColor: t.onFocus,
                          edgeHeight: 0,
                          press: 0,
                          focus: focus,
                          focusColor: t.focus,
                          barColor: t.focusBar,
                        ),
                        child: body(states, focus),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
    if (!showRule || grouped) return row;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border(bottom: rest.side ?? BorderSide(color: t.rule)),
      ),
      child: row,
    );
  }

  // A row's face in an app's outline (its hover, press and chosen fill);
  // as it is without one.
  static Widget _clipped(
    BuildContext context,
    OutlinedBorder? outline,
    Widget face,
  ) => outline == null ? face : ClipPath.shape(shape: outline, child: face);

  // A glyph, a picture or a monogram: what it means is in the row's words.
  static bool _onlyRepeats(Widget leading) =>
      leading is Icon ||
      leading is Image ||
      leading is CivicAvatar ||
      leading is CivicAvatarGroup;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        FlagProperty(
          'opensInPlace',
          value: opensInPlace,
          ifTrue: 'opens in place',
        ),
      )
      ..add(FlagProperty('showRule', value: showRule, ifFalse: 'no rule'))
      ..add(
        FlagProperty('showChevron', value: showChevron, ifFalse: 'no chevron'),
      )
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null))
      ..add(DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      );
  }
}

/// The background of a row, [outset] past it at both sides.
class _RowFill extends CustomPainter {
  _RowFill({required this.color, required this.outset});

  final Color color;
  final double outset;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) return;
    canvas.drawRect(
      Rect.fromLTRB(-outset, 0, size.width + outset, size.height),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_RowFill old) =>
      old.color != color || old.outset != outset;
}

/// The line beside the selected row, [outset] before it.
class _StartMark extends CustomPainter {
  _StartMark({
    required this.color,
    required this.direction,
    required this.outset,
  });

  final Color color;
  final TextDirection direction;
  final double outset;

  @override
  void paint(Canvas canvas, Size size) {
    const w = CivicMetrics.insetRule;
    final x = direction == TextDirection.rtl
        ? size.width + outset - w
        : -outset;
    canvas.drawRect(
      Rect.fromLTWH(x, 0, w, size.height),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_StartMark old) =>
      old.color != color || old.direction != direction || old.outset != outset;
}

/// A card with rows and lines between them.
///
/// ```dart
/// CivicListGroup(
///   title: Text('Your applications'),
///   children: [
///     CivicListRow(
///       title: const Text('Visitor permits, 10 days'),
///       onTap: () => openApplication('BRM-3307-A'),
///     ),
///   ],
/// )
/// ```
class CivicListGroup extends StatelessWidget {
  /// A card with [children].
  const CivicListGroup({
    super.key,
    required this.children,
    this.title,
    this.style,
  });

  /// The rows, usually [CivicListRow]s.
  final List<Widget> children;

  /// The title above the card.
  final Widget? title;

  /// Its style, over [CivicThemeData.listGroupStyle] and then
  /// [CivicThemeData.cardStyle].
  ///
  /// Doesn't use `foreground`, `edge`, `padding`, `textStyle`, `iconSize` and
  /// `shadows`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final head = title;
    // A group is a card: its own style's fill, side and corners, then the
    // group's theme style, then the card's.
    final so = RawStyleOf([style, t.listGroupStyle, t.cardStyle], const {});
    final shape = civicShape(t, so, RawCorner.medium);
    final side = so.side;
    final card = civicSized(
      so,
      DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(
          shape: shape.copyWith(side: side ?? BorderSide.none),
        ),
        child: ClipPath.shape(
          shape: shape,
          child: ColoredBox(
            color: so.backgroundColor ?? t.background,
            child: _GroupScope(
              child: CivicCardScope(
                child: _Ruled(color: t.hairline, children: children),
              ),
            ),
          ),
        ),
      ),
    );
    if (head == null) return card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(header: true, child: civicText(head, text.headingS)),
        const SizedBox(height: CivicSpacing.s12),
        card,
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(IntProperty('children', children.length))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// The rows of a group with lines between them.
class _Ruled extends MultiChildRenderObjectWidget {
  const _Ruled({required this.color, required super.children});

  final Color color;

  @override
  _RenderRuled createRenderObject(BuildContext context) =>
      _RenderRuled(color, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderRuled renderObject) =>
      renderObject
        ..color = color
        ..textDirection = Directionality.of(context);
}

class _RuledParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderRuled extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _RuledParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _RuledParentData> {
  _RenderRuled(this._color, this._textDirection);

  static const double _hairline = 1;

  Color _color;
  set color(Color value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsPaint();
  }

  // Where each hairline is drawn, from the top.
  final List<double> _lines = [];

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _RuledParentData) {
      child.parentData = _RuledParentData();
    }
  }

  Iterable<RenderBox> get _rows sync* {
    var child = firstChild;
    while (child != null) {
      yield child;
      child = childAfter(child);
    }
  }

  // The heights stacked, a hairline between the ones that draw something.
  double _stack(Iterable<double> heights) {
    var total = 0.0;
    var any = false;
    for (final height in heights) {
      if (height <= 0) continue;
      if (any) total += _hairline;
      total += height;
      any = true;
    }
    return total;
  }

  @override
  double computeMinIntrinsicWidth(double height) => _rows.fold(
    0,
    (widest, row) => math.max(widest, row.getMinIntrinsicWidth(height)),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => _rows.fold(
    0,
    (widest, row) => math.max(widest, row.getMaxIntrinsicWidth(height)),
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      _stack(_rows.map((row) => row.getMinIntrinsicHeight(width)));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _stack(_rows.map((row) => row.getMaxIntrinsicHeight(width)));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final each = BoxConstraints.tightFor(width: constraints.maxWidth);
    return constraints.constrain(
      Size(
        constraints.maxWidth,
        _stack(_rows.map((row) => row.getDryLayout(each).height)),
      ),
    );
  }

  @override
  void performLayout() {
    final each = BoxConstraints.tightFor(width: constraints.maxWidth);
    _lines.clear();
    var y = 0.0;
    var any = false;
    for (final row in _rows) {
      row.layout(each, parentUsesSize: true);
      if (row.size.height > 0) {
        if (any) {
          _lines.add(y);
          y += _hairline;
        }
        any = true;
      }
      (row.parentData! as _RuledParentData).offset = Offset(0, y);
      y += row.size.height;
    }
    size = constraints.constrain(Size(constraints.maxWidth, y));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final paint = Paint()..color = _color;
    final ltr = _textDirection == TextDirection.ltr;
    final width = size.width - CivicSpacing.s16;
    for (final line in _lines) {
      context.canvas.drawRect(
        Rect.fromLTWH(
          offset.dx + (ltr ? CivicSpacing.s16 : 0),
          offset.dy + line,
          width,
          _hairline,
        ),
        paint,
      );
    }
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// Tells the rows below it that they are in a [CivicListGroup].
class _GroupScope extends InheritedWidget {
  const _GroupScope({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GroupScope>() != null;

  @override
  bool updateShouldNotify(_GroupScope oldWidget) => false;
}

/// Places the icons of a row beside its text, or above it when the row is
/// narrow.
class _RowLine extends MultiChildRenderObjectWidget {
  _RowLine({
    required this.gap,
    required this.textScale,
    required Widget words,
    Widget? leading,
    Widget? end,
  }) : hasLeading = leading != null,
       hasEnd = end != null,
       super(children: [?leading, words, ?end]);

  final double gap;
  final double textScale;
  final bool hasLeading;
  final bool hasEnd;

  @override
  _RenderRowLine createRenderObject(BuildContext context) => _RenderRowLine(
    gap,
    textScale,
    Directionality.of(context),
    hasLeading,
    hasEnd,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderRowLine renderObject) {
    renderObject
      ..gap = gap
      ..textScale = textScale
      ..textDirection = Directionality.of(context)
      ..hasLeading = hasLeading
      ..hasEnd = hasEnd;
  }
}

class _RowLineData extends ContainerBoxParentData<RenderBox> {}

class _RenderRowLine extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _RowLineData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _RowLineData> {
  _RenderRowLine(
    this._gap,
    this._textScale,
    this._textDirection,
    this._hasLeading,
    this._hasEnd,
  );

  /// The least width of a row, at the normal text size, with its icons beside
  /// the text.
  static const double _glyphsBeside = 200;

  /// The space between the icons and the text below them.
  static const double _lines = CivicSpacing.s8;

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _textScale;
  set textScale(double value) {
    if (value == _textScale) return;
    _textScale = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  bool _hasLeading;
  set hasLeading(bool value) {
    if (value == _hasLeading) return;
    _hasLeading = value;
    markNeedsLayout();
  }

  bool _hasEnd;
  set hasEnd(bool value) {
    if (value == _hasEnd) return;
    _hasEnd = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _RowLineData) child.parentData = _RowLineData();
  }

  RenderBox? get _leading => _hasLeading ? firstChild : null;
  RenderBox get _words => _hasLeading ? childAfter(firstChild!)! : firstChild!;
  RenderBox? get _end => _hasEnd ? lastChild : null;

  /// Whether the icons are above the text in a row of [width].
  bool _over(double width) =>
      (_hasLeading || _hasEnd) &&
      width.isFinite &&
      width / _textScale < _glyphsBeside;

  double _beside(double Function(RenderBox) of) {
    final lead = _leading, end = _end;
    return (lead == null ? 0 : of(lead) + _gap) +
        (end == null ? 0 : of(end) + _gap);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _beside((c) => c.getMaxIntrinsicWidth(height)) +
      _words.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _beside((c) => c.getMaxIntrinsicWidth(height)) +
      _words.getMaxIntrinsicWidth(height);

  double _height(double width, double Function(RenderBox, double) of) {
    final lead = _leading, end = _end;
    final glyphs = math.max(
      lead == null ? 0.0 : of(lead, double.infinity),
      end == null ? 0.0 : of(end, double.infinity),
    );
    if (_over(width)) return glyphs + _lines + of(_words, width);
    final room = math.max(
      0.0,
      width - _beside((c) => c.getMaxIntrinsicWidth(double.infinity)),
    );
    return math.max(glyphs, of(_words, room));
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(width, (c, w) => c.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(width, (c, w) => c.getMaxIntrinsicHeight(w));

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, dry: true);

  @override
  void performLayout() => size = _layout(constraints, dry: false);

  Size _layout(BoxConstraints constraints, {required bool dry}) {
    Size lay(RenderBox child, BoxConstraints c) {
      if (dry) return child.getDryLayout(c);
      child.layout(c, parentUsesSize: true);
      return child.size;
    }

    final rtl = _textDirection == TextDirection.rtl;
    final lead = _leading, end = _end, words = _words;
    final loose = BoxConstraints(maxHeight: constraints.maxHeight);
    final leadSize = lead == null ? Size.zero : lay(lead, loose);
    final endSize = end == null ? Size.zero : lay(end, loose);
    final besides =
        (lead == null ? 0.0 : leadSize.width + _gap) +
        (end == null ? 0.0 : endSize.width + _gap);
    final width = constraints.maxWidth.isFinite
        ? constraints.maxWidth
        : besides + words.getMaxIntrinsicWidth(double.infinity);
    // Places [child], [w] wide, [x] from the row's start and [y] down.
    void place(RenderBox? child, double x, double y, double w) {
      if (dry || child == null) return;
      (child.parentData! as _RowLineData).offset = Offset(
        rtl ? width - x - w : x,
        y,
      );
    }

    if (_over(width)) {
      final line = math.max(leadSize.height, endSize.height);
      final wordsSize = lay(words, BoxConstraints.tightFor(width: width));
      final size = constraints.constrain(
        Size(width, line + _lines + wordsSize.height),
      );
      place(lead, 0, (line - leadSize.height) / 2, leadSize.width);
      place(
        end,
        width - endSize.width,
        (line - endSize.height) / 2,
        endSize.width,
      );
      place(words, 0, line + _lines, wordsSize.width);
      return size;
    }
    final room = math.max(0.0, width - besides);
    final wordsSize = lay(words, BoxConstraints.tightFor(width: room));
    final size = constraints.constrain(
      Size(
        width,
        math.max(wordsSize.height, math.max(leadSize.height, endSize.height)),
      ),
    );
    // Each stands on the line's middle, as a row's children do.
    double middle(Size s) => (size.height - s.height) / 2;
    place(lead, 0, middle(leadSize), leadSize.width);
    place(
      words,
      lead == null ? 0 : leadSize.width + _gap,
      middle(wordsSize),
      room,
    );
    place(end, width - endSize.width, middle(endSize), endSize.width);
    return size;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final words = _words;
    final b = words.getDistanceToActualBaseline(baseline);
    return b == null ? null : b + (words.parentData! as _RowLineData).offset.dy;
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// Places the title, the second line and the widget at the end of a row. On a
/// phone, or when they don't fit, the widget is below the title.
class _Beside extends MultiChildRenderObjectWidget {
  _Beside({
    required this.gap,
    required this.phone,
    required Widget title,
    Widget? subtitle,
    Widget? status,
  }) : hasSubtitle = subtitle != null,
       hasStatus = status != null,
       super(children: [title, ?subtitle, ?status]);

  final double gap;

  /// Whether the window is as narrow as a phone.
  final bool phone;
  final bool hasSubtitle;
  final bool hasStatus;

  @override
  _RenderBeside createRenderObject(BuildContext context) => _RenderBeside(
    gap,
    phone,
    Directionality.of(context),
    hasSubtitle,
    hasStatus,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderBeside renderObject) {
    renderObject
      ..gap = gap
      ..phone = phone
      ..textDirection = Directionality.of(context)
      ..hasSubtitle = hasSubtitle
      ..hasStatus = hasStatus;
  }
}

class _BesideData extends ContainerBoxParentData<RenderBox> {}

class _RenderBeside extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BesideData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BesideData> {
  _RenderBeside(
    this._gap,
    this._phone,
    this._textDirection,
    this._hasSubtitle,
    this._hasStatus,
  );

  /// The greatest part of the row's width for the widget at the end.
  static const double _share = 0.4;

  /// The space between the title and the second line.
  static const double _lines = CivicSpacing.s4;

  /// The space around the widget below the title.
  static const double _round = CivicSpacing.s8;

  bool _phone;
  set phone(bool value) {
    if (value == _phone) return;
    _phone = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  bool _hasSubtitle;
  set hasSubtitle(bool value) {
    if (value == _hasSubtitle) return;
    _hasSubtitle = value;
    markNeedsLayout();
  }

  bool _hasStatus;
  set hasStatus(bool value) {
    if (value == _hasStatus) return;
    _hasStatus = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BesideData) child.parentData = _BesideData();
  }

  RenderBox get _title => firstChild!;
  RenderBox? get _sub => _hasSubtitle ? childAfter(firstChild!) : null;
  RenderBox? get _status => _hasStatus ? lastChild : null;

  double get _statusWidth =>
      _status?.getMaxIntrinsicWidth(double.infinity) ?? 0;

  /// Whether the widget is below the title in a row of [width].
  bool _stacks(double width) {
    if (_status == null || !width.isFinite) return false;
    if (_phone) return true;
    final status = _statusWidth;
    if (status > width * _share) return true;
    final room = width - status - _gap;
    final sub = _sub;
    return _title.getMinIntrinsicWidth(double.infinity) > room ||
        (sub != null && sub.getMinIntrinsicWidth(double.infinity) > room);
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    math.max(
      _title.getMinIntrinsicWidth(height),
      _sub?.getMinIntrinsicWidth(height) ?? 0,
    ),
    _status?.getMinIntrinsicWidth(height) ?? 0,
  );

  @override
  double computeMaxIntrinsicWidth(double height) {
    final words = math.max(
      _title.getMaxIntrinsicWidth(height),
      _sub?.getMaxIntrinsicWidth(height) ?? 0,
    );
    final status = _status;
    return words +
        (status == null ? 0 : _gap + status.getMaxIntrinsicWidth(height));
  }

  double _height(double width, double Function(RenderBox, double) of) {
    final sub = _sub;
    final status = _status;
    double words(double w) =>
        of(_title, w) + (sub == null ? 0 : _lines + of(sub, w));
    if (status == null) return words(width);
    if (!width.isFinite) return math.max(words(width), of(status, width));
    if (_stacks(width)) {
      return of(_title, width) +
          _round +
          of(status, width) +
          (sub == null ? 0 : _round + of(sub, width));
    }
    final beside = _statusWidth;
    return math.max(
      words(math.max(0, width - beside - _gap)),
      of(status, beside),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(width, (child, w) => child.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(width, (child, w) => child.getMaxIntrinsicHeight(w));

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, dry: true);

  @override
  void performLayout() => size = _layout(constraints, dry: false);

  Size _layout(BoxConstraints constraints, {required bool dry}) {
    Size lay(RenderBox child, BoxConstraints c) {
      if (dry) return child.getDryLayout(c);
      child.layout(c, parentUsesSize: true);
      return child.size;
    }

    final rtl = _textDirection == TextDirection.rtl;
    // Places a child at [x] from the words' start, [y] down, in a box
    // [extent] wide.
    void place(RenderBox child, double x, double y, double w, double extent) {
      if (!dry) {
        (child.parentData! as _BesideData).offset = Offset(
          rtl ? extent - x - w : x,
          y,
        );
      }
    }

    final sub = _sub;
    final status = _status;
    final width = constraints.maxWidth;

    // The words (the title over the meta line), [room] wide, from [x];
    // returns their height.
    double words(double room, double x, double extent) {
      final title = lay(_title, BoxConstraints.tightFor(width: room));
      place(_title, x, 0, room, extent);
      if (sub == null) return title.height;
      final line = lay(sub, BoxConstraints.tightFor(width: room));
      place(sub, x, title.height + _lines, room, extent);
      return title.height + _lines + line.height;
    }

    if (status == null) {
      final room = width.isFinite
          ? width
          : math.max(
              _title.getMaxIntrinsicWidth(double.infinity),
              sub?.getMaxIntrinsicWidth(double.infinity) ?? 0,
            );
      return constraints.constrain(Size(room, words(room, 0, room)));
    }
    if (_stacks(width)) {
      final title = lay(_title, BoxConstraints.tightFor(width: width));
      place(_title, 0, 0, width, width);
      var y = title.height + _round;
      final end = lay(status, BoxConstraints(maxWidth: width));
      place(status, 0, y, end.width, width);
      y += end.height;
      if (sub != null) {
        y += _round;
        final line = lay(sub, BoxConstraints.tightFor(width: width));
        place(sub, 0, y, width, width);
        y += line.height;
      }
      return constraints.constrain(Size(width, y));
    }
    final end = lay(
      status,
      BoxConstraints(maxWidth: width.isFinite ? width * _share : _statusWidth),
    );
    final room = width.isFinite
        ? math.max(0.0, width - end.width - _gap)
        : math.max(
            _title.getMaxIntrinsicWidth(double.infinity),
            sub?.getMaxIntrinsicWidth(double.infinity) ?? 0,
          );
    final total = room + _gap + end.width;
    final high = words(room, 0, total);
    place(status, total - end.width, 0, end.width, total);
    return constraints.constrain(Size(total, math.max(high, end.height)));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
