/// A row's words beside what the row ends in, or over it where the two have no
/// room side by side.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A row's words, the [child], and what the row ends in, its [end]: a value, a
/// tag, a control.
///
/// The end stands at the row's end at its own width, centred on the child,
/// while that leaves the child room for its longest word; the child takes the
/// rest of the width and wraps in it. With less room the end stands under the
/// child, at its start, and may take the whole width: a long e-mail address on
/// a phone, or a short one at a large text size, wraps there, where it would
/// have run off the row or broken the title's words.
///
/// The words that count are the title's, the first in a [Column]. Those under
/// the title count against an end that takes more than half of the row; they
/// break beside a switch or a glyph rather than send it down. So does a title
/// with a word longer than the whole row, which breaks either way. Text cut to
/// one line counts where it is the title: it is cut beside the end down to its
/// longest word, no further.
///
/// The end is measured as a [Row] measures a child that is not flexible, with
/// no limit to its width, so it can't hold an [Expanded] of its own, unless
/// [endMayFill]. A child that holds a [LayoutBuilder] can't be asked for its
/// words: the end stays beside it, as in a [Row].
///
/// ```dart
/// RawBesideOrUnder(
///   spacing: 12,
///   underSpacing: 2,
///   end: Text('alexandra.montgomery@northwind-traders.com'),
///   child: Text('Email'),
/// )
/// ```
///
/// See also:
///
///  * [OverflowBar], which stacks its children where they don't fit in one line
///    whole, rather than let one of them wrap beside the other.
///
/// {@category Layout}
class RawBesideOrUnder extends StatelessWidget {
  /// [child] with [end] beside it or under it.
  const RawBesideOrUnder({
    super.key,
    this.end,
    this.spacing = 0,
    this.underSpacing = 0,
    this.underPadding = EdgeInsets.zero,
    this.endMayFill = false,
    required this.child,
  });

  /// What the row ends in; with none the child has the whole width.
  final Widget? end;

  /// Whether the end is told the row's width as it is measured. One that fills
  /// the width it is given, such as segments that share it, then takes the whole
  /// row, under the child; one that doesn't stands as it does without.
  final bool endMayFill;

  /// The space between the child and an end beside it.
  final double spacing;

  /// The space between the child and an end under it.
  final double underSpacing;

  /// The space round the two where the end stands under the child: a row of one
  /// line that grows to two may want more above and below them.
  final EdgeInsetsGeometry underPadding;

  /// The row's words.
  final Widget child;

  /// Whether [child], laid out with [end] beside it in [width], [spacing]
  /// between the two, keeps room for its words, by this layout's rule: for a
  /// render object that lays a row out itself.
  static bool hasRoomBeside(
    RenderBox child, {
    required double width,
    required double end,
    double spacing = 0,
  }) {
    if (!width.isFinite || _asksItsRoom(child)) return true;
    final room = width - spacing - end + _slack;
    final small = end * 2 <= width;
    final title = _longestWord(child, title: true, under: false);
    if (title > room) return small && title > width;
    return small || _longestWord(child, title: true, under: true) <= room;
  }

  // What the text's own rounding may take: an end that fits by a hair fits.
  static const double _slack = .01;

  // Whether [box] holds a part built from the room it is given, which has no
  // intrinsic width.
  static bool _asksItsRoom(RenderBox box) {
    if (box is RenderAbstractLayoutBuilderMixin) return true;
    var asks = false;
    box.visitChildren((child) {
      asks = asks || child is RenderBox && _asksItsRoom(child);
    });
    return asks;
  }

  // The least width [box] takes with no word of it broken: of its title, and
  // of the text under it with [under]. That is its minimum intrinsic width but
  // for text cut to one line, whose minimum is the whole line: a title's is its
  // longest word here, and any other's nothing.
  static double _longestWord(
    RenderBox box, {
    required bool title,
    required bool under,
  }) {
    if (box is RenderParagraph) {
      if (!title && !under) return 0;
      final oneLine = switch (box.maxLines) {
        null => box.overflow == TextOverflow.ellipsis,
        final lines => lines == 1,
      };
      if (!oneLine) return box.getMinIntrinsicWidth(double.infinity);
      if (!title) return 0;
      final painter = TextPainter(
        text: box.text,
        textDirection: box.textDirection,
        textScaler: box.textScaler,
        locale: box.locale,
        strutStyle: box.strutStyle,
      );
      painter
        ..setPlaceholderDimensions(
          List.filled(_placeholders(box.text), PlaceholderDimensions.empty),
        )
        ..layout();
      final word = painter.minIntrinsicWidth;
      painter.dispose();
      return word;
    }
    final column = box is RenderFlex && box.direction == Axis.vertical;
    var widest = 0.0;
    var spared = 0.0;
    var first = true;
    box.visitChildren((child) {
      if (child is! RenderBox) return;
      final word = _longestWord(
        child,
        title: title && (first || !column),
        under: under,
      );
      widest = math.max(widest, word);
      spared += child.getMinIntrinsicWidth(double.infinity) - word;
      first = false;
    });
    if (column) return widest;
    return math.max(widest, box.getMinIntrinsicWidth(double.infinity) - spared);
  }

  static int _placeholders(InlineSpan text) {
    var count = 0;
    text.visitChildren((span) {
      if (span is PlaceholderSpan) count += 1;
      return true;
    });
    return count;
  }

  @override
  Widget build(BuildContext context) => _Parts(
    end: end,
    spacing: spacing,
    underSpacing: underSpacing,
    underPadding: underPadding,
    endMayFill: endMayFill,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('spacing', spacing, defaultValue: 0.0))
      ..add(DoubleProperty('underSpacing', underSpacing, defaultValue: 0.0))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'underPadding',
          underPadding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(
        FlagProperty('endMayFill', value: endMayFill, ifTrue: 'endMayFill'),
      );
  }
}

enum _Part { child, end }

class _Parts extends SlottedMultiChildRenderObjectWidget<_Part, RenderBox> {
  const _Parts({
    required this.end,
    required this.spacing,
    required this.underSpacing,
    required this.underPadding,
    required this.endMayFill,
    required this.child,
  });

  final Widget? end;
  final double spacing;
  final double underSpacing;
  final EdgeInsetsGeometry underPadding;
  final bool endMayFill;
  final Widget child;

  @override
  Iterable<_Part> get slots => _Part.values;

  @override
  Widget? childForSlot(_Part slot) => switch (slot) {
    _Part.child => child,
    _Part.end => end,
  };

  @override
  _RenderBesideOrUnder createRenderObject(BuildContext context) =>
      _RenderBesideOrUnder(
        spacing,
        underSpacing,
        underPadding.resolve(Directionality.of(context)),
        endMayFill,
        Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderBesideOrUnder renderObject,
  ) => renderObject
    ..spacing = spacing
    ..underSpacing = underSpacing
    ..underPadding = underPadding.resolve(Directionality.of(context))
    ..endMayFill = endMayFill
    ..textDirection = Directionality.of(context);
}

typedef _Arranged = ({Size size, Offset child, Offset end});

class _RenderBesideOrUnder extends RenderBox
    with SlottedContainerRenderObjectMixin<_Part, RenderBox> {
  _RenderBesideOrUnder(
    this._spacing,
    this._underSpacing,
    this._underPadding,
    this._endMayFill,
    this._textDirection,
  );

  double _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  double _underSpacing;
  set underSpacing(double value) {
    if (value == _underSpacing) return;
    _underSpacing = value;
    markNeedsLayout();
  }

  EdgeInsets _underPadding;
  set underPadding(EdgeInsets value) {
    if (value == _underPadding) return;
    _underPadding = value;
    markNeedsLayout();
  }

  bool _endMayFill;
  set endMayFill(bool value) {
    if (value == _endMayFill) return;
    _endMayFill = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _child => childForSlot(_Part.child)!;
  RenderBox? get _end => childForSlot(_Part.end);

  // In the order they are painted and read.
  @override
  Iterable<RenderBox> get children => [
    for (final part in _Part.values) ?childForSlot(part),
  ];

  static Offset _offsetOf(RenderBox child) =>
      (child.parentData! as BoxParentData).offset;

  bool _fitsBeside(double width, double end) => RawBesideOrUnder.hasRoomBeside(
    _child,
    width: width,
    end: end,
    spacing: _spacing,
  );

  _Arranged _arrange(BoxConstraints constraints, ChildLayouter layout) {
    final width = constraints.maxWidth;
    // As wide as [room], or as itself where there is no limit.
    BoxConstraints filling(double room) => BoxConstraints(
      minWidth: room.isFinite ? room : 0,
      maxWidth: room,
      maxHeight: constraints.maxHeight,
    );
    final end = _end;
    if (end == null) {
      final child = layout(_child, filling(width));
      return (
        size: constraints.constrain(child),
        child: Offset.zero,
        end: Offset.zero,
      );
    }
    final rtl = _textDirection == TextDirection.rtl;
    final own = layout(
      end,
      BoxConstraints(
        maxWidth: _endMayFill ? width : double.infinity,
        maxHeight: constraints.maxHeight,
      ),
    );
    if (_fitsBeside(width, own.width)) {
      final child = layout(
        _child,
        filling(math.max(0, width - _spacing - own.width)),
      );
      final size = constraints.constrain(
        Size(
          child.width + _spacing + own.width,
          math.max(child.height, own.height),
        ),
      );
      return (
        size: size,
        child: Offset(
          rtl ? size.width - child.width : 0,
          (size.height - child.height) / 2,
        ),
        end: Offset(
          rtl ? 0 : size.width - own.width,
          (size.height - own.height) / 2,
        ),
      );
    }
    final round = _underPadding;
    final room = math.max(0.0, width - round.horizontal);
    final child = layout(_child, filling(room));
    final under = layout(
      end,
      BoxConstraints(maxWidth: room, maxHeight: constraints.maxHeight),
    );
    final top = round.top + child.height + _underSpacing;
    final size = constraints.constrain(
      Size(width, top + under.height + round.bottom),
    );
    return (
      size: size,
      child: Offset(round.left, round.top),
      end: Offset(
        rtl ? size.width - round.right - under.width : round.left,
        top,
      ),
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _arrange(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  void performLayout() {
    final arranged = _arrange(constraints, ChildLayoutHelper.layoutChild);
    size = arranged.size;
    (_child.parentData! as BoxParentData).offset = arranged.child;
    if (_end?.parentData case final BoxParentData end) {
      end.offset = arranged.end;
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) => switch (_end) {
    null => _child.getMinIntrinsicWidth(double.infinity),
    final end =>
      _underPadding.horizontal +
          math.max(
            _child.getMinIntrinsicWidth(double.infinity),
            end.getMinIntrinsicWidth(double.infinity),
          ),
  };

  @override
  double computeMaxIntrinsicWidth(double height) => switch (_end) {
    null => _child.getMaxIntrinsicWidth(double.infinity),
    final end =>
      _child.getMaxIntrinsicWidth(double.infinity) +
          _spacing +
          end.getMaxIntrinsicWidth(double.infinity),
  };

  double _height(
    double width,
    double Function(RenderBox box, double width) of,
  ) {
    final end = _end;
    if (end == null) return of(_child, width);
    final own = end.getMaxIntrinsicWidth(double.infinity);
    if (!_fitsBeside(width, own)) {
      final room = math.max(0.0, width - _underPadding.horizontal);
      return _underPadding.vertical +
          of(_child, room) +
          _underSpacing +
          of(end, room);
    }
    return math.max(
      of(_child, math.max(0, width - _spacing - own)),
      of(end, own),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(width, (box, width) => box.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(width, (box, width) => box.getMaxIntrinsicHeight(width));

  // The child's, whichever stands higher: a row's words are what its
  // neighbours line up with.
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = _child.getDistanceToActualBaseline(baseline);
    return distance == null ? null : distance + _offsetOf(_child).dy;
  }

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    BoxConstraints? given;
    final arranged = _arrange(constraints, (box, constraints) {
      if (box == _child) given = constraints;
      return ChildLayoutHelper.dryLayoutChild(box, constraints);
    });
    final distance = _child.getDryBaseline(given!, baseline);
    return distance == null ? null : distance + arranged.child.dy;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(child, offset + _offsetOf(child));
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in [?_end, _child]) {
      if (result.addWithPaintOffset(
        offset: _offsetOf(child),
        position: position,
        hitTest: (result, position) =>
            child.hitTest(result, position: position),
      )) {
        return true;
      }
    }
    return false;
  }
}
