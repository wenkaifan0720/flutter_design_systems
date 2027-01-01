import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart' show HardwareKeyboard;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawScrollPadding;

import 'bar.dart' show UnderBar;
import 'page.dart';
import 'scroll_edge.dart' show GlassScrollEdge;
import 'sizes.dart' show macSizesAt;
import 'slab.dart' show wayUp;

// Measured on an iPhone (iOS 27.2) in a slow drag, with heads of one and of two lines, under a bar alone and with a search under it, and at the
// largest text: the edge keeps the height of the head that stands while the next one comes in over it and pushes that out, which fades by as
// much of its height as it has gone; as the next one stands the edge takes that one's height, at once where that is higher, else with the
// page.
/// The heads of plain lists under a bar at the top, where the one of the section that shows there stands still. The lists on the page tell
/// where theirs are, the bar's edge reaches round the one that stands, and what lies on the edge is drawn over it. All of that is asked for
/// as the frame is put together, after everything is painted, so that the edge and the heads are never a frame apart.
class BarHeads {
  final _heads = <HeadLayer>{};
  _OverLayer? _over;

  // A list that is gone, or a section that is not on the screen, leaves its layer behind: one that isn't painted any more is not attached.
  Iterable<HeadLayer> get _now {
    _heads.removeWhere((head) => !head.attached);
    return _heads;
  }

  static ContainerLayer _root(Layer layer) {
    var top = layer.parent!;
    for (var up = top.parent; up != null; up = up.parent) {
      top = up;
    }
    return top;
  }

  // From where [head] is drawn to where [to] is.
  static Matrix4? _way(HeadLayer head, Layer to) {
    final root = _root(to);
    if (!identical(root, _root(head))) return null;
    return Matrix4.tryInvert(wayUp(to, root))?..multiply(wayUp(head, root));
  }

  /// Whether the page has any.
  bool get any => _now.isNotEmpty;

  // Measured on Apple's (iOS 27.2): once a bar that hides on scroll has gone, the edge is still there round the head that stands under the status bar.
  /// How far down they need the bar's edge, in the points that [edge] is drawn in, and how far it has come in by what has gone under them;
  /// null where none stands.
  (double foot, double shown)? footIn(Layer edge) {
    if (edge.parent == null) return null;
    double? foot;
    var shown = 0.0;
    for (final head in _now) {
      final needs = head._foot;
      if (needs == null) continue;
      final way = _way(head, edge);
      if (way == null) continue;
      final to = MatrixUtils.transformPoint(way, Offset(0, needs)).dy;
      foot = foot == null ? to : math.max(foot, to);
      shown = math.max(shown, head._edge);
    }
    return foot == null ? null : (foot, shown);
  }

  // Those that lie on the edge, and the way from each to the layer over it.
  List<(HeadLayer, Matrix4)> _on(Layer over) {
    final edge = footIn(over);
    return [
      if (edge case (final foot, _))
        for (final head in _now)
          if (_way(head, over) case final way?)
            if (MatrixUtils.transformRect(way, head.rect).top < foot)
              (head, way),
    ];
  }
}

/// Gives the edge of the bar in [child] the [heads] it reaches round.
class BarHeadsScope extends InheritedWidget {
  /// Creates it.
  const BarHeadsScope({super.key, required this.heads, required super.child});

  /// Those of the page under the bar.
  final BarHeads heads;

  /// The ones for an edge at [context]; null where it is no room's.
  static BarHeads? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BarHeadsScope>()?.heads;

  @override
  bool updateShouldNotify(BarHeadsScope old) => heads != old.heads;
}

/// Draws those of the [heads] that lie on the bar's edge, over it.
class HeadsOver extends LeafRenderObjectWidget {
  /// Creates it.
  const HeadsOver({super.key, required this.heads});

  /// Those of the page under the bar.
  final BarHeads heads;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderOver(heads);

  @override
  void updateRenderObject(BuildContext context, _RenderOver renderObject) =>
      renderObject.heads = heads;
}

class _RenderOver extends RenderBox {
  _RenderOver(this._heads);

  BarHeads _heads;
  set heads(BarHeads value) {
    if (value == _heads) return;
    _heads = value;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  bool get isRepaintBoundary => true;

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  final _drawn = LayerHandle<_OverLayer>();

  @override
  void paint(PaintingContext context, Offset offset) {
    final over = _drawn.layer ??= _OverLayer();
    context.addLayer(over..heads = _heads);
    _heads._over = over;
  }

  @override
  void dispose() {
    _drawn.layer = null;
    super.dispose();
  }
}

class _OverLayer extends BesideLayer with OneFrame {
  late BarHeads heads;

  List<(HeadLayer, Matrix4)> _drawn = const [];

  @override
  void addToScene(ui.SceneBuilder builder) {
    _drawn = heads._on(this);
    if (_drawn.isEmpty) return;
    rect = _drawn
        .map((head) => MatrixUtils.transformRect(head.$2, head.$1.rect))
        .reduce((a, b) => a.expandToInclude(b));
    super.addToScene(builder);
  }

  @override
  void addChildrenToScene(ui.SceneBuilder builder) {
    for (final (head, way) in _drawn) {
      final shown = (head._shown * 255).round();
      if (shown == 0) continue;
      forOneFrame(builder, builder.pushTransform(way.storage));
      if (shown < 255) forOneFrame(builder, builder.pushOpacity(shown));
      head._draw(builder);
      if (shown < 255) builder.pop();
      builder.pop();
    }
  }
}

/// A head of a list, which is drawn in its place, or over the bar's edge where it lies on that.
class HeadLayer extends ContainerLayer {
  /// Where it lies, in the points of the layer around it.
  Rect rect = Rect.zero;

  // How far down it needs the bar's edge there, while it stands or is pushed on, and how much of it shows then.
  double? _foot;
  double _shown = 1, _edge = 0;
  BarHeads? _under;

  void _tell(
    BarHeads? heads, {
    double? foot,
    double shown = 1,
    double edge = 0,
  }) {
    if (!identical(heads, _under)) _under?._heads.remove(this);
    _under = heads?.._heads.add(this);
    _foot = foot;
    _shown = shown;
    _edge = edge;
  }

  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  void addToScene(ui.SceneBuilder builder) {
    final heads = _under, over = heads?._over;
    if (over != null &&
        over.attached &&
        heads!._on(over).any((head) => identical(head.$1, this))) {
      return;
    }
    addChildrenToScene(builder);
  }

  void _draw(ui.SceneBuilder builder) => addChildrenToScene(builder);
}

// A Mac's own list (SwiftUI's `.plain`, macOS 27.3): its heads stand at its top without a bar too, over a line, and the next one goes in under
// the one that stands and takes its place at once.
/// The line under a head that stands at the top of a list without a bar; null but with a Mac's sizes, where alone one does.
typedef HeadRule = ({Color color, double high});

/// That of a list at [context], of the strength that a bar's edge ends with.
HeadRule? headRule(BuildContext context, double dark) => macSizesAt(context)
    ? (
        color: Color.lerp(
          const Color(0x1A000000),
          const Color(0x12FFFFFF),
          dark,
        )!,
        high: 1 / MediaQuery.devicePixelRatioOf(context),
      )
    : null;

// What a section's head stands still under: the bar round it, how much that covers once a large title has gone, and what it covers now, less
// as it goes. Until the title has gone the head goes along with it.
typedef _Stops = ({
  UnderBar? bar,
  double scrolled,
  ValueListenable<EdgeInsets>? now,
  HeadRule? rule,
});

_Stops _stopsAt(BuildContext context, HeadRule? rule) {
  final covered = RawScrollPadding.maybeOf(context);
  return (
    bar: UnderBar.of(context),
    scrolled: covered?.scrolled.top ?? 0,
    now: covered?.current,
    rule: rule,
  );
}

// A section with a head that stands still under the bar until the section's end pushes it on.
mixin _Sticks on RenderObject {
  _Stops _stops = (bar: null, scrolled: 0, now: null, rule: null);
  set stops(_Stops value) {
    if (value == _stops) return;
    if (attached) {
      _stops.now?.removeListener(markNeedsPaint);
      value.now?.addListener(markNeedsPaint);
    }
    _stops = value;
    if (attached) _hearKeys();
    markNeedsPaint();
  }

  // A bar brings what the keys go to out from under it, and from under the head that stands there; where none is, the head does.
  FocusManager? _keys;
  void _hearKeys() {
    _keys?.removeListener(_keysMoved);
    _keys = _stops.rule == null || _stops.bar != null
        ? null
        : (FocusManager.instance..addListener(_keysMoved));
  }

  void _keysMoved() {
    final part = FocusManager.instance.primaryFocus?.context;
    if (part == null || HardwareKeyboard.instance.logicalKeysPressed.isEmpty) {
      return;
    }
    // The list has scrolled as far as it goes for the part by itself.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!attached || !part.mounted) return;
      final box = part.findRenderObject();
      if (box is! RenderBox || _around(box) != this) return;
      final page = Scrollable.maybeOf(part, axis: Axis.vertical)?.position,
          hidden = _over(box);
      if (page == null ||
          hidden <= 0 ||
          box.size.height + _high > page.viewportDimension) {
        return;
      }
      page.jumpTo(math.max(page.pixels - hidden, page.minScrollExtent));
    });
  }

  static _Sticks? _around(RenderObject part) {
    RenderObject? up = part.parent;
    while (up != null && up is! _Sticks) {
      up = up.parent;
    }
    return up as _Sticks?;
  }

  // How much of [part], and of a little room over it, the head covers.
  double _over(RenderBox part) {
    final line = _line;
    if (line == null) return 0;
    final top = part.localToGlobal(Offset.zero, ancestor: this).dy,
        room = top - _natural - _high;
    // In the head itself.
    if (room < -.5) return 0;
    return math.max(0, line + _high + room.clamp(0, 8) - top);
  }

  RenderBox get _head;

  // From where this is painted: where the head comes in, and where the section ends.
  double get _natural;
  double get _end;

  // The head of the section before this one, whose height the edge gives up only as the page goes on.
  double get _before;

  double get _high => _head.size.height;

  // Where the bar ends there, or with a Mac's sizes the list begins; null where neither holds a head.
  double? get _line {
    final (:bar, :scrolled, :now, :rule) = _stops;
    final page =
        bar?.page ??
        (rule == null ? null : RenderAbstractViewport.maybeOf(this));
    if (page == null) return null;
    final stop = math.min(scrolled, now?.value.top ?? scrolled);
    return stop -
        MatrixUtils.transformPoint(getTransformTo(page), Offset.zero).dy;
  }

  // Whether the bar holds it. It does where it only just touches the bar: a jump to a section ends there.
  static bool _held(double natural, double? line) =>
      line != null && natural <= line + .01;

  // Where the head is.
  double get _at {
    final natural = _natural, line = _line;
    if (!_held(natural, line)) return natural;
    return _stops.rule != null && _end > line!
        ? line
        : math.min(line!, _end - _high);
  }

  // From where down the section shows with no bar over it: under its own head while that stands, or under the one before it.
  double? get _from {
    if (_stops.rule == null || _stops.bar != null) return null;
    final line = _line;
    if (line == null) return null;
    final foot = line + (_held(_natural, line) ? _high : _before);
    return foot > _natural ? foot : null;
  }

  // Paints the rows, and where a head stands over them only what is under it.
  void _paintRows(
    PaintingContext context,
    Offset offset,
    Size size,
    PaintingContextCallback paint,
  ) {
    final from = _from;
    _clip.layer = from == null
        ? null
        : context.pushClipRect(
            needsCompositing,
            offset,
            Rect.fromLTRB(0, from, size.width, math.max(from, size.height)),
            paint,
            oldLayer: _clip.layer,
          );
    if (from == null) paint(context, offset);
  }

  final _clip = LayerHandle<ClipRectLayer>(),
      _headClip = LayerHandle<ClipRectLayer>();

  // Whether the head lies at [y], over rows that take no touch there.
  bool _covers(double y) {
    final at = _at;
    return _held(_natural, _line) && y >= at && y < at + _high ||
        y < (_from ?? double.negativeInfinity);
  }

  final _layer = LayerHandle<HeadLayer>();

  @override
  bool get alwaysNeedsCompositing => true;

  void _paintHead(PaintingContext context, Offset offset) {
    final y = _at, natural = _natural, line = _line, at = offset + Offset(0, y);
    final layer = _layer.layer ??= HeadLayer();
    layer.rect = at & _head.size;
    if (_stops.bar case final bar? when _held(natural, line)) {
      layer._tell(
        bar.heads,
        foot:
            offset.dy +
            math.max(math.min(line!, _end) + _high, natural + _before),
        shown: _high == 0 ? 1 : (1 - (line - y) / _high).clamp(0.0, 1.0),
        // As under the bar alone it comes in over the first points; where a section lies before this one that is under it already.
        edge: _before > 0
            ? 1
            : ((line - natural) / GlassScrollEdge.comesIn).clamp(0.0, 1.0),
      );
    } else {
      layer._tell(_stops.bar?.heads);
    }
    final rule = _stops.bar == null ? _stops.rule : null,
        held = _held(natural, line);
    // The next one has taken its place.
    if (rule != null && held && _end <= line!) return;
    context.pushLayer(layer, (context, at) {
      final from = _from;
      if (rule != null && !held && from != null) {
        // It goes in under the one that stands.
        final cut = Rect.fromLTRB(0, from - y, _head.size.width, _high);
        if (cut.height <= 0) return;
        _headClip.layer = context.pushClipRect(
          needsCompositing,
          at,
          cut,
          (context, at) => context.paintChild(_head, at),
          oldLayer: _headClip.layer,
        );
        return;
      }
      context.paintChild(_head, at);
      if (rule != null && held) {
        context.canvas.drawRect(
          Rect.fromLTWH(
            at.dx,
            at.dy + _high - rule.high,
            _head.size.width,
            rule.high,
          ),
          Paint()..color = rule.color,
        );
      }
    }, at);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _stops.now?.addListener(markNeedsPaint);
    _hearKeys();
  }

  @override
  void detach() {
    _stops.now?.removeListener(markNeedsPaint);
    _keys?.removeListener(_keysMoved);
    _keys = null;
    super.detach();
  }

  @override
  void dispose() {
    _layer.layer?._tell(null);
    _layer.layer = null;
    _clip.layer = null;
    _headClip.layer = null;
    super.dispose();
  }
}

/// How far the page has to come down for [part], a row in a plain list, to be clear of the head that stands over it; 0 where it is.
double coveredByHead(RenderBox part) => _Sticks._around(part)?._over(part) ?? 0;

enum _Part { head, body }

/// A section of a plain list: its [body] begins with a [HeadRoom], and there its [head] lies until it comes to the bar. There it stands still
/// until the section's end pushes it on.
class HeadedSection
    extends SlottedMultiChildRenderObjectWidget<_Part, RenderObject> {
  /// Creates it.
  const HeadedSection({
    super.key,
    this.rule,
    required this.head,
    required this.body,
  });

  /// The line under the head where it stands without a bar.
  final HeadRule? rule;

  /// The words over the section.
  final Widget head;

  /// The sliver with the room for them and the rows.
  final Widget body;

  @override
  Iterable<_Part> get slots => _Part.values;

  @override
  Widget childForSlot(_Part slot) => slot == _Part.head ? head : body;

  @override
  RenderHeadedSection createRenderObject(BuildContext context) =>
      RenderHeadedSection()..stops = _stopsAt(context, rule);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderHeadedSection renderObject,
  ) => renderObject.stops = _stopsAt(context, rule);
}

/// The render object of a [HeadedSection].
class RenderHeadedSection extends RenderSliver
    with
        RenderSliverHelpers,
        SlottedContainerRenderObjectMixin<_Part, RenderObject>,
        _Sticks {
  double _roomHigh = 0;
  _RenderHeadRoom? _room;

  @override
  RenderBox get _head => childForSlot(_Part.head)! as RenderBox;
  RenderSliver get _body => childForSlot(_Part.body)! as RenderSliver;

  @override
  double get _natural => -constraints.scrollOffset;

  @override
  double get _end => _natural + geometry!.scrollExtent;

  @override
  double get _before => switch (parentData) {
    ContainerParentDataMixin<RenderSliver>(
      previousSibling: final RenderHeadedSection before,
    ) =>
      before._high,
    _ => 0,
  };

  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! SliverPhysicalParentData) {
      child.parentData = SliverPhysicalParentData();
    }
  }

  @override
  void performLayout() {
    final head = _head
      ..layout(constraints.asBoxConstraints(), parentUsesSize: true);
    if (head.size.height != _roomHigh) {
      _roomHigh = head.size.height;
      if (_room case final room?) {
        invokeLayoutCallback<SliverConstraints>((_) => room.markNeedsLayout());
      }
    }
    final body = _body..layout(constraints, parentUsesSize: true);
    geometry = body.geometry;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!geometry!.visible) return;
    _paintRows(
      context,
      offset,
      Size(constraints.crossAxisExtent, geometry!.paintExtent),
      (context, offset) => context.paintChild(_body, offset),
    );
    _paintHead(context, offset);
  }

  @override
  double childMainAxisPosition(RenderObject child) => child == _body ? 0 : _at;

  @override
  double childScrollOffset(RenderObject child) => 0;

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    if (child != _body) transform.translateByDouble(0, _at, 0, 1);
  }

  @override
  bool hitTestChildren(
    SliverHitTestResult result, {
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) =>
      hitTestBoxChild(
        BoxHitTestResult.wrap(result),
        _head,
        mainAxisPosition: mainAxisPosition,
        crossAxisPosition: crossAxisPosition,
      ) ||
      _covers(mainAxisPosition) ||
      _body.hitTest(
        result,
        mainAxisPosition: mainAxisPosition,
        crossAxisPosition: crossAxisPosition,
      );
}

/// The same for a section that is one box of a scroll view: its [head] lies over its [body] until it comes to the bar.
///
/// It has to be painted anew as the page scrolls: no repaint boundary between it and the scroll view.
class HeadedBox extends SlottedMultiChildRenderObjectWidget<_Part, RenderBox> {
  /// Creates it.
  const HeadedBox({
    super.key,
    this.rule,
    required this.head,
    required this.body,
  });

  /// The line under the head where it stands without a bar.
  final HeadRule? rule;

  /// The words over the section.
  final Widget head;

  /// The rows.
  final Widget body;

  @override
  Iterable<_Part> get slots => _Part.values;

  @override
  Widget childForSlot(_Part slot) => slot == _Part.head ? head : body;

  @override
  RenderHeadedBox createRenderObject(BuildContext context) =>
      RenderHeadedBox()..stops = _stopsAt(context, rule);

  @override
  void updateRenderObject(BuildContext context, RenderHeadedBox renderObject) =>
      renderObject.stops = _stopsAt(context, rule);
}

/// The render object of a [HeadedBox].
class RenderHeadedBox extends RenderBox
    with SlottedContainerRenderObjectMixin<_Part, RenderBox>, _Sticks {
  @override
  RenderBox get _head => childForSlot(_Part.head)!;
  RenderBox get _body => childForSlot(_Part.body)!;

  @override
  double get _natural => 0;

  @override
  double get _end => size.height;

  @override
  double get _before {
    RenderObject? at = this;
    while (at != null && at.parentData is! SliverMultiBoxAdaptorParentData) {
      at = at.parent is RenderBox ? at.parent : null;
    }
    at = (at?.parentData as SliverMultiBoxAdaptorParentData?)?.previousSibling;
    while (at != null && at is! RenderHeadedBox) {
      RenderObject? only;
      var count = 0;
      at.visitChildren((child) {
        only = child;
        count++;
      });
      at = count == 1 ? only : null;
    }
    return at == null ? 0 : (at as RenderHeadedBox)._high;
  }

  Size _lay(BoxConstraints constraints, ChildLayouter lay) {
    final wide = constraints.tighten(width: constraints.maxWidth).loosen(),
        across = BoxConstraints.tightFor(width: wide.maxWidth);
    return constraints.constrain(
      Size(
        wide.maxWidth,
        lay(_head, across).height + lay(_body, across).height,
      ),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _lay(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  void performLayout() {
    size = _lay(constraints, ChildLayoutHelper.layoutChild);
    (_body.parentData! as BoxParentData).offset = Offset(0, _high);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _head.getMinIntrinsicHeight(width) + _body.getMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _head.getMaxIntrinsicHeight(width) + _body.getMaxIntrinsicHeight(width);

  @override
  void paint(PaintingContext context, Offset offset) {
    _paintRows(
      context,
      offset,
      size,
      (context, offset) => context.paintChild(_body, offset + Offset(0, _high)),
    );
    _paintHead(context, offset);
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) =>
      transform.translateByDouble(0, child == _body ? _high : _at, 0, 1);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    bool hit(RenderBox child, double y) => result.addWithPaintOffset(
      offset: Offset(0, y),
      position: position,
      hitTest: (result, at) => child.hitTest(result, position: at),
    );
    return hit(_head, _at) || _covers(position.dy) || hit(_body, _high);
  }
}

/// The room of a [HeadedSection]'s head, as the first of its rows.
class HeadRoom extends LeafRenderObjectWidget {
  /// Creates it.
  const HeadRoom({super.key});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHeadRoom();
}

class _RenderHeadRoom extends RenderBox {
  RenderHeadedSection? _section;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    for (var up = parent; up != null; up = up.parent) {
      if (up is RenderHeadedSection) {
        _section = up.._room = this;
        return;
      }
    }
  }

  @override
  void detach() {
    if (identical(_section?._room, this)) _section!._room = null;
    _section = null;
    super.detach();
  }

  @override
  void performLayout() => size = constraints.constrain(
    Size(constraints.maxWidth, _section?._roomHigh ?? 0),
  );
}
