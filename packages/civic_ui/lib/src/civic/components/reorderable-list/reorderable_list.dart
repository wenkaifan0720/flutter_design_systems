import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        RenderBoxContainerDefaultsMixin;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../localizations.dart';
import '../../parts/corners.dart';
import '../../parts/key_focus.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../parts/words.dart';
import '../../theme.dart';
import '../link/link.dart';

/// A list a reader puts in order (the order to visit offices, the
/// documents to send first): [items] on a card, rules between them, each
/// with a grip at its start and "Move up" and "Move down" at its end.
///
/// Three ways to move one, and none is hidden: drag its grip; focus the
/// grip and press Alt with Up or Down; or press its worded "Move up" or
/// "Move down" (under its text on a phone, and wherever they would
/// not fit beside it). A pointer over the grip
/// darkens it, a keyboard focus lays it on the yellow plate over the text colour
/// bar, and the row being dragged stands on a text-coloured edge. A screen reader
/// hears where it landed ("Proof of address, 2 of 4"). ui_core's
/// [RawReorderableList], Civic's painting.
///
/// Reads [CivicStyle]'s fill (the card), foreground (the grip, by state)
/// and corners (or shape, the card's): its `style:`, then [CivicThemeData.reorderableListStyle].
///
/// ```dart
/// CivicReorderableList<String>(
///   items: documents,
///   labelOf: (d) => d,
///   onReorder: (from, to) => setState(() {
///     documents.insert(to, documents.removeAt(from));
///   }),
/// )
/// ```
class CivicReorderableList<T extends Object> extends StatelessWidget {
  /// [items] in the reader's order.
  const CivicReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    this.itemBuilder,
    this.keyOf,
    this.moveUpLabel,
    this.moveDownLabel,
    this.style,
  });

  /// The items, in order.
  final List<T> items;

  /// Called with an item's place `from` and its new place `to` (counted
  /// after it left).
  final void Function(int from, int to) onReorder;

  /// An item's words, for its row and for a screen reader.
  final String Function(T item) labelOf;

  /// An item's row content; null: its text.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// An item's identity; null: the item.
  final Object Function(T item)? keyOf;

  /// The text that move an item up one.
  ///
  /// Null says "Move up" in English, Flutter's `reorderItemUp` in another language.
  final String? moveUpLabel;

  /// The text that move an item down one.
  ///
  /// Null says "Move down" in English, Flutter's `reorderItemDown` in another language.
  final String? moveDownLabel;

  /// Overrides for this list's look.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.reorderableListStyle], const {});
    return civicSized(
      so,
      ClipPath.shape(
        shape: civicShape(t, so, RawCorner.medium),
        child: ColoredBox(
          color: so.backgroundColor ?? t.background,
          child: RawReorderableList<T>(
            items: items,
            onReorder: onReorder,
            labelOf: labelOf,
            keyOf: keyOf,
            shrinkWrap: true,
            proxyDecorator: (child, index, animation) => DecoratedBox(
              // The row in the reader's hand stands on an ink edge.
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border.fromBorderSide(
                  so.side ??
                      BorderSide(
                        color: t.textPrimary,
                        width: CivicMetrics.edge,
                      ),
                ),
              ),
              child: ColoredBox(
                color: so.backgroundColor ?? t.background,
                child: child,
              ),
            ),
            itemBuilder: (context, item, reorder) {
              final label = labelOf(item);
              final up =
                  moveUpLabel ??
                  civicLocalizedText(
                    context,
                    'Move up',
                    WidgetsLocalizations.of(context).reorderItemUp,
                  );
              final down =
                  moveDownLabel ??
                  civicLocalizedText(
                    context,
                    'Move down',
                    WidgetsLocalizations.of(context).reorderItemDown,
                  );
              final words =
                  itemBuilder?.call(context, item) ??
                  Text(
                    label,
                    style: text.body
                        .merge(so.textStyle)
                        .copyWith(color: t.textPrimary),
                  );
              final moves = Wrap(
                spacing: CivicSpacing.s16,
                children: [
                  CivicLink(
                    onPressed: reorder.moveUp,
                    semanticLabel: '$up: $label',
                    child: Text(up),
                  ),
                  CivicLink(
                    onPressed: reorder.moveDown,
                    semanticLabel: '$down: $label',
                    child: Text(down),
                  ),
                ],
              );
              return DecoratedBox(
                decoration: BoxDecoration(
                  border: reorder.index == 0
                      ? null
                      : Border(top: BorderSide(color: t.hairline)),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: CivicSpacing.s16,
                  ),
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final narrow = box.maxWidth < 480;
                      final room =
                          so.padding(Directionality.of(context)) ??
                          const EdgeInsets.symmetric(
                            vertical: CivicSpacing.s12,
                          );
                      return Row(
                        crossAxisAlignment: narrow
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.center,
                        children: [
                          reorder.handle(_Grip(label: label, style: style)),
                          Expanded(
                            child: Padding(
                              padding: room,
                              child: narrow
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      spacing: CivicSpacing.s4,
                                      children: [words, moves],
                                    )
                                  : _WordsAndMoves(
                                      words: words,
                                      moves: moves,
                                      gap: CivicSpacing.s16,
                                      drop: CivicSpacing.s4,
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
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// An item's [words] with its [moves] ("Move up", "Move down") at the end of
/// the row, centred on the words, while the words keep room there for their
/// longest word; when they don't (long words, a language whose moves are long,
/// large text), the moves on a line of their own under the words, at their
/// start, as on a phone.
class _WordsAndMoves extends MultiChildRenderObjectWidget {
  _WordsAndMoves({
    required Widget words,
    required Widget moves,
    required this.gap,
    required this.drop,
  }) : super(children: [words, moves]);

  /// The room between the two beside each other.
  final double gap;

  /// The room between the two, one under the other.
  final double drop;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWordsAndMoves(gap, drop, Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderWordsAndMoves renderObject,
  ) {
    renderObject
      ..gap = gap
      ..drop = drop
      ..direction = Directionality.of(context);
  }
}

class _WordsAndMovesSlot extends ContainerBoxParentData<RenderBox> {}

class _RenderWordsAndMoves extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _WordsAndMovesSlot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _WordsAndMovesSlot> {
  _RenderWordsAndMoves(this._gap, this._drop, this._direction);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _drop;
  set drop(double value) {
    if (value == _drop) return;
    _drop = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _WordsAndMovesSlot) {
      child.parentData = _WordsAndMovesSlot();
    }
  }

  RenderBox get _first => firstChild!;
  RenderBox get _second => lastChild!;

  // Whether the second stands beside the first at [width]: while the first
  // keeps room there for its longest word.
  bool _beside(double width) =>
      _first.getMinIntrinsicWidth(double.infinity) +
          _gap +
          _second.getMaxIntrinsicWidth(double.infinity) <=
      width;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _first.getMinIntrinsicWidth(double.infinity),
    _second.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _first.getMaxIntrinsicWidth(double.infinity) +
      _gap +
      _second.getMaxIntrinsicWidth(double.infinity);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _arrange(BoxConstraints(maxWidth: width), dry: true).size.height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints, dry: true).size;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _arrange(constraints, dry: true, baselineOf: baseline).baseline;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void performLayout() {
    size = _arrange(constraints, dry: false).size;
  }

  // The two at [constraints], laid out and placed, or, [dry], measured: beside,
  // the second at its own width and the first in the rest; else a line each,
  // at the start; with [baselineOf], the first's baseline from the top, dry.
  ({Size size, double? baseline}) _arrange(
    BoxConstraints constraints, {
    required bool dry,
    TextBaseline? baselineOf,
  }) {
    final baseline = baselineOf ?? TextBaseline.alphabetic;
    Size lay(RenderBox child, BoxConstraints at) => dry
        ? child.getDryLayout(at)
        : (child..layout(at, parentUsesSize: true)).size;
    double? line(RenderBox child, BoxConstraints at) => dry
        ? child.getDryBaseline(at, baseline)
        : child.getDistanceToBaseline(baseline, onlyReal: true);
    final width = constraints.maxWidth;
    final bounded = width.isFinite;
    final ltr = _direction == TextDirection.ltr;
    final BoxConstraints firstAt;
    final Offset firstTo, secondTo;
    final Size box;
    if (!bounded || _beside(width)) {
      final secondAt = BoxConstraints(maxWidth: width);
      final second = lay(_second, secondAt);
      firstAt = bounded
          ? BoxConstraints.tightFor(
              width: math.max(0, width - _gap - second.width),
            )
          : const BoxConstraints();
      final first = lay(_first, firstAt);
      final double firstY, secondY;
      final tall = math.max(first.height, second.height);
      firstY = (tall - first.height) / 2;
      secondY = (tall - second.height) / 2;
      box = Size(
        bounded ? width : first.width + _gap + second.width,
        math.max(firstY + first.height, secondY + second.height),
      );
      firstTo = Offset(ltr ? 0 : box.width - first.width, firstY);
      secondTo = Offset(ltr ? box.width - second.width : 0, secondY);
    } else {
      firstAt = BoxConstraints(maxWidth: width);
      final first = lay(_first, firstAt);
      final second = lay(_second, BoxConstraints(maxWidth: width));
      box = Size(width, first.height + _drop + second.height);
      firstTo = Offset(ltr ? 0 : width - first.width, 0);
      secondTo = Offset(ltr ? 0 : width - second.width, first.height + _drop);
    }
    if (!dry) {
      (_first.parentData! as _WordsAndMovesSlot).offset = firstTo;
      (_second.parentData! as _WordsAndMovesSlot).offset = secondTo;
    }
    final firstLine = dry && baselineOf != null ? line(_first, firstAt) : null;
    return (
      size: constraints.constrain(box),
      baseline: firstLine == null ? null : firstLine + firstTo.dy,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// The drag grip: six squares on a 48 by 48 target, darkening under a
/// pointer, on the yellow plate while the keyboard is on it.
class _Grip extends StatefulWidget {
  const _Grip({required this.label, required this.style});

  final String label;
  final CivicStyle? style;

  @override
  State<_Grip> createState() => _GripState();
}

class _GripState extends State<_Grip> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    // The plate shows while the keyboard is in use: the grip a reader
    // tabbed to unlights when they take up the pointer.
    return CivicKeyFocus(
      node: Focus.of(context),
      builder: (context, focused) {
        final states = {
          if (_over) WidgetState.hovered,
          if (focused) WidgetState.focused,
        };
        final so = RawStyleOf([widget.style, t.reorderableListStyle], states);
        return Semantics(
          label: widget.label,
          hint: CivicLocalizations.of(context).reorderGripHint,
          child: MouseRegion(
            cursor: SystemMouseCursors.grab,
            onEnter: (_) => setState(() => _over = true),
            onExit: (_) => setState(() => _over = false),
            child: CivicSpringValue(
              value: _over ? 1 : 0,
              role: CivicMotionRole.press,
              builder: (context, over, _) => CivicSpringValue(
                value: focused ? 1 : 0,
                role: CivicMotionRole.focus,
                effects: true,
                builder: (context, focus, _) => SizedBox.square(
                  dimension: t.controlHeight,
                  child: Center(
                    child: CustomPaint(
                      painter: CivicSurfacePainter(
                        fill: t.focus.withValues(alpha: 0),
                        edgeColor: t.onFocus,
                        edgeHeight: 0,
                        press: 0,
                        focus: focus,
                        focusColor: t.focus,
                        barColor: t.focusBar,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          CivicSpacing.s8,
                          CivicSpacing.s8,
                          CivicSpacing.s8,
                          CivicSpacing.s12,
                        ),
                        child: CustomPaint(
                          size: const Size(12, 16),
                          painter: _Dots(
                            Color.lerp(
                              Color.lerp(
                                so.foregroundColor ?? t.textSecondary,
                                t.textPrimary,
                                over,
                              ),
                              t.onFocus,
                              focus,
                            )!,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Dots extends CustomPainter {
  const _Dots(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    for (final x in const [0.0, 8.0]) {
      for (final y in const [0.0, 6.0, 12.0]) {
        canvas.drawRect(Rect.fromLTWH(x, y, 4, 4), p);
      }
    }
  }

  @override
  bool shouldRepaint(_Dots old) => old.color != color;
}
