import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPaintsNothing;

/// Keeps the words of [child] whole: where its longest word has no room, all of it gets as much smaller as that takes, down to [least]. What
/// has no room then is cut off on one line with an ellipsis.
class WholeWords extends SingleChildRenderObjectWidget {
  /// Creates it.
  const WholeWords({
    super.key,
    this.group,
    this.least = 0,
    required Widget super.child,
  });

  /// Others that get smaller together with it.
  final WordGroup? group;

  /// How much of its size it keeps at least.
  final double least;

  @override
  RenderWholeWords createRenderObject(BuildContext context) =>
      RenderWholeWords(group, least);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderWholeWords renderObject,
  ) => renderObject
    ..group = group
    ..least = least;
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
    // The longest word of those that are cut off is that of the whole ones.
    invokeLayoutCallback<BoxConstraints>((_) {
      for (final part in _widget.group._parts) {
        part._mend();
      }
    });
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
  RenderWholeWords(this._group, [this._least = 0]);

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

  /// How much of their size the words keep at least.
  set least(double value) {
    if (value == _least) return;
    _least = value;
    markNeedsLayout();
  }

  double _least;

  // The texts that are cut off, as the app gave them: how many lines they may take, and what becomes of the rest.
  final _cut = <RenderParagraph, (int?, TextOverflow)>{};

  void _cutOff() {
    void visit(RenderObject part) {
      if (part is! RenderParagraph) return part.visitChildren(visit);
      _cut[part] = (part.maxLines, part.overflow);
      part
        ..maxLines = 1
        ..overflow = TextOverflow.ellipsis;
    }

    visit(child!);
  }

  void _mend() {
    for (final MapEntry(key: part, value: (lines, overflow)) in _cut.entries) {
      // Built anew since, it is as the app gives it now.
      if (!part.attached ||
          part.maxLines != 1 ||
          part.overflow != TextOverflow.ellipsis) {
        continue;
      }
      part
        ..maxLines = lines
        ..overflow = overflow;
    }
    _cut.clear();
  }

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

  // How much of their size they have in [room], the room that is for them at their own size, and whether they are cut off.
  (double, BoxConstraints, bool) _fit(BoxConstraints room) {
    final child = this.child;
    if (child == null || !room.hasBoundedWidth) return (1, room, false);
    final word =
        _group?._word ??
        child.getMinIntrinsicWidth(double.infinity).ceilToDouble();
    if (room.maxWidth >= word) return (1, room, false);
    final scale = math.max(room.maxWidth / word, math.min(_least, 1.0));
    return (
      scale,
      // Without any room at all they are as if they had it.
      scale == 0
          ? BoxConstraints(maxWidth: word)
          : BoxConstraints(
              maxWidth: room.maxWidth / scale,
              maxHeight: room.maxHeight / scale,
            ),
      scale * word > room.maxWidth + .01,
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final (scale, room, cut) = _fit(constraints);
    return constraints.constrain(
      (child?.getDryLayout(cut ? const BoxConstraints() : room) ?? Size.zero) *
          scale,
    );
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final (scale, room, cut) = _fit(constraints);
    final line = child?.getDryBaseline(
      cut ? const BoxConstraints() : room,
      baseline,
    );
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
    if (_cut.isNotEmpty) invokeLayoutCallback<BoxConstraints>((_) => _mend());
    final (scale, room, cut) = _fit(constraints);
    if (cut) invokeLayoutCallback<BoxConstraints>((_) => _cutOff());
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
