import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPaintsNothing;

/// Keeps the words of [child] whole: where its longest word has no room, all of it gets as much smaller as that takes.
class WholeWords extends SingleChildRenderObjectWidget {
  /// Creates it.
  const WholeWords({super.key, this.group, required Widget super.child});

  /// Others that get smaller together with it.
  final WordGroup? group;

  @override
  RenderWholeWords createRenderObject(BuildContext context) =>
      RenderWholeWords(group);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderWholeWords renderObject,
  ) => renderObject.group = group;
}

/// Parts with words that stay of one size: where the longest word of all has no room, all of them get smaller. Needs a [WordRoom] around them.
class WordGroup {
  double _word = 0; // how wide the longest one is
  final _parts = <RenderWholeWords>{};
}

/// [count] places side by side, all of one width, for the words of a [group]. As wide and as high as the words need.
class WordRoom extends SingleChildRenderObjectWidget {
  /// Creates it.
  const WordRoom({
    super.key,
    required this.group,
    required this.count,
    required this.beside,
    required this.height,
    required Widget super.child,
  });

  /// Whose words they are.
  final WordGroup group;

  /// How many places there are.
  final int count;

  /// What each place keeps free beside its words.
  final double beside;

  /// How high it is at least.
  final double height;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWordRoom(this);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderWordRoom)
        .._widget = this
        ..markNeedsLayout();
}

class _RenderWordRoom extends RenderProxyBox {
  _RenderWordRoom(this._widget);
  WordRoom _widget;

  // Finds the longest word. The places share the width evenly, so that the widest one tells it.
  bool _read() {
    final group = _widget.group,
        word = math
            .max(
              child!.getMinIntrinsicWidth(double.infinity) / _widget.count -
                  _widget.beside,
              0.0,
            )
            .ceilToDouble();
    if (word == group._word) return false;
    group._word = word;
    return true;
  }

  // Every place as wide as the widest one's words want, in whole points as the longest word is.
  @override
  double computeMaxIntrinsicWidth(double height) =>
      (child!.getMaxIntrinsicWidth(height) / _widget.count).ceilToDouble() *
      _widget.count;

  Size _size(BoxConstraints room) {
    final width = room.hasTightWidth
        ? room.maxWidth
        : room.constrainWidth(getMaxIntrinsicWidth(double.infinity));
    return Size(
      width,
      room.constrainHeight(
        math.max(_widget.height, child!.getMaxIntrinsicHeight(width)),
      ),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    _read();
    return _size(constraints);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) {
    _read();
    return math.max(_widget.height, child!.getMaxIntrinsicHeight(width));
  }

  @override
  void performLayout() {
    if (_read()) {
      invokeLayoutCallback<BoxConstraints>((_) {
        for (final part in _widget.group._parts) {
          part.markNeedsLayout();
        }
      });
    }
    size = _size(constraints);
    child!.layout(BoxConstraints.tight(size));
  }
}

/// Lays out a [WholeWords].
class RenderWholeWords extends RenderProxyBox implements RawPaintsNothing {
  /// Creates it.
  RenderWholeWords(this._group);

  /// Others that get smaller together with it.
  set group(WordGroup? value) {
    if (value == _group) return;
    _group?._parts.remove(this);
    _group = value;
    if (attached) _group?._parts.add(this);
    markNeedsLayout();
  }

  WordGroup? _group;
  double _scale = 1;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _group?._parts.add(this);
  }

  @override
  void detach() {
    _group?._parts.remove(this);
    super.detach();
  }

  (double, BoxConstraints) _fit(BoxConstraints room) {
    final child = this.child;
    if (child == null || !room.hasBoundedWidth) return (1, room);
    final word =
        _group?._word ??
        child.getMinIntrinsicWidth(double.infinity).ceilToDouble();
    return room.maxWidth >= word
        ? (1, room)
        : (
            room.maxWidth / word,
            BoxConstraints(
              maxWidth: word,
              maxHeight: room.maxHeight / room.maxWidth * word,
            ),
          );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final (scale, room) = _fit(constraints);
    return constraints.constrain(
      (child?.getDryLayout(room) ?? Size.zero) * scale,
    );
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final (scale, room) = _fit(constraints);
    final line = child?.getDryBaseline(room, baseline);
    return line == null ? null : line * scale;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final line = child?.getDistanceToActualBaseline(baseline);
    return line == null ? null : line * _scale;
  }

  @override
  void performLayout() {
    final (scale, room) = _fit(constraints);
    _scale = scale;
    size = constraints.constrain(
      ((child?..layout(room, parentUsesSize: true))?.size ?? Size.zero) * scale,
    );
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) =>
      transform.scaleByDouble(_scale, _scale, 1, 1);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: Matrix4.diagonal3Values(_scale, _scale, 1),
        position: position,
        hitTest: (result, at) => super.hitTestChildren(result, position: at),
      );

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_scale == 1) {
      layer = null;
      super.paint(context, offset);
    } else {
      layer = context.pushTransform(
        needsCompositing,
        offset,
        Matrix4.diagonal3Values(_scale, _scale, 1),
        super.paint,
        oldLayer: layer as TransformLayer?,
      );
    }
  }
}
