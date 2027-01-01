import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'bar.dart' show inGlassBar, isBarButton;
import 'sizes.dart' show macSizesAt;
import 'tab_bar.dart' show inAccessory;

// A finger beside a button presses it, the nearest one, as Apple's buttons answer (SwiftUI's on iOS 27.2, taps a point each): one alone up to 18
// points outside its shape on every side, at 20 no more; one in a row that can be tapped itself 12 above and below and 10 beside, and further off
// the row has it; between two buttons the gap is split in its middle. An iPad's trackpad presses one up to 15 points off, at 18 no more; with a
// Mac's sizes nothing beside a button presses it, as in AppKit. No layout changes by it, and hover and the cursor know nothing of it.

/// Hears a finger beside the buttons under it that are a [NearTap]. Not exported.
class NearTaps extends SingleChildRenderObjectWidget {
  /// Hears for [child].
  const NearTaps({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderNearTaps();
}

/// A button that a finger beside it presses too, unless it has a Mac's sizes or stands in a bar, whose glass is shared out among its buttons. One
/// within another that is [on] is a part of that one. Not exported.
class NearTap extends SingleChildRenderObjectWidget {
  /// Makes [child] one while it is [on]; its box is what a finger reaches without this.
  const NearTap({super.key, required this.on, required Widget super.child});

  /// Whether it can be pressed.
  final bool on;

  bool _on(BuildContext context) =>
      on &&
      !macSizesAt(context) &&
      !inGlassBar(context) &&
      !isBarButton(context) &&
      !inAccessory(context);

  static bool _closes(BuildContext context) =>
      ModalRoute.of(context)?.barrierDismissible ?? false;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderNearTap(_on(context), _closes(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderNearTap)
        ..on = _on(context)
        ..closes = _closes(context);
}

class _RenderNearTap extends RenderProxyBox {
  _RenderNearTap(this.on, this.closes);

  // Whether it can be pressed; whether a touch beside what it lies on closes that.
  bool on, closes;
  _RenderNearTaps? _host;

  // The one it lies in.
  _RenderNearTap? _round;

  bool get _answers => on && !_isPart;

  bool get _isPart => _round != null && (_round!.on || _round!._isPart);

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    RenderObject? up = parent;
    while (up != null && up is! _RenderNearTaps) {
      if (up is _RenderNearTap) _round ??= up;
      up = up.parent;
    }
    _host = (up as _RenderNearTaps?)?.._buttons.add(this);
  }

  @override
  void detach() {
    _host?._buttons.remove(this);
    _host = null;
    _round = null;
    super.detach();
  }
}

class _RenderNearTaps extends RenderProxyBox {
  static const _alone = Size(18, 18), _inRow = Size(10, 12), _pointer = 15.0;

  final _buttons = <_RenderNearTap>{};

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (_buttons.isNotEmpty && size.contains(position)) {
      // First, so that the button wins over a row round it, as it does where it is pressed itself.
      if (_beside(position) case final button?) {
        result.add(button);
        super.hitTest(result, position: position);
        return true;
      }
    }
    return super.hitTest(result, position: position);
  }

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (entry is _Beside) entry.tell(event);
  }

  _Beside? _beside(Offset position) {
    final beside = <({_RenderNearTap button, Offset at, double far})>[];
    for (final button in _buttons) {
      if (!button._answers || !button.hasSize || button.size.isEmpty) continue;
      final box = MatrixUtils.transformRect(
        button.getTransformTo(this),
        Offset.zero & button.size,
      );
      // It opens out of nothing, or goes into it.
      if (!(box.width > 1 && box.height > 1)) continue;
      final at = _nearest(box, position), off = position - at;
      if (off.dx.abs() > _alone.width || off.dy.abs() > _alone.height) continue;
      beside.add((button: button, at: at, far: off.distance));
    }
    if (beside.isEmpty) return null;
    final plain = BoxHitTestResult();
    super.hitTest(plain, position: position);
    // Who has the place itself: a part round the button, such as the row it stands in, leaves it some of its place.
    final round = <RenderObject>[];
    for (final HitTestEntry(:target) in plain.path) {
      // A double tap marks a word of these.
      if (target case RenderParagraph(registrar: _?)) return null;
      if (target is _RenderNearTap || target is RenderEditable) return null;
      if (target is RenderObject && _takes(target)) round.add(target);
    }
    final reach = round.any(_isPart) ? _inRow : _alone;
    beside.sort((a, b) => a.far.compareTo(b.far));
    for (final (:button, :at, :far) in beside) {
      // Only one in reach itself: not behind a sheet or a bar, nor scrolled out of sight or on a page that isn't shown.
      final there = BoxHitTestResult();
      super.hitTest(there, position: at);
      final path = there.path.toList(),
          depth = path.indexWhere((entry) => entry.target == button);
      if (depth < 0) continue;
      final over = {
        for (RenderObject? up = button; up != null; up = up.parent) up,
      };
      final off = position - at;
      return !round.every(
                (it) => over.contains(it) || !button.closes && _isBarrier(it),
              ) ||
              off.dx.abs() > reach.width ||
              off.dy.abs() > reach.height
          ? null
          : _Beside(
              this,
              position,
              path.sublist(0, depth),
              forPointer: far <= _pointer,
            );
    }
    return null;
  }

  static Offset _nearest(Rect box, Offset to) => Offset(
    to.dx.clamp(box.left + .01, box.right - .01),
    to.dy.clamp(box.top + .01, box.bottom - .01),
  );

  // Whether it does something of its own with a touch. A list that scrolls doesn't count: what lies in it does.
  static bool _takes(RenderObject it) => switch (it) {
    RenderPointerListener(onPointerDown: _?) => !_scrolls(it),
    _ => _isPart(it),
  };

  // Whether a screen reader could tap it: a row, a card, a button.
  static bool _isPart(RenderObject it) => switch (it) {
    RenderSemanticsGestureHandler(:final onTap, :final onLongPress) =>
      onTap != null || onLongPress != null,
    RenderSemanticsAnnotations(:final properties) => properties.onTap != null,
    _ => false,
  };

  // Whether it is what Flutter lays under every page, which only keeps touches from the page before.
  static bool _isBarrier(RenderObject it) {
    var up = it.parent;
    if (up is RenderSemanticsGestureHandler) up = up.parent;
    return up is RenderExcludeSemantics && up.parent is RenderBlockSemantics;
  }

  static bool _scrolls(RenderPointerListener it) {
    RenderObject? at = it.child;
    for (var i = 0; i < 8 && at != null; i++) {
      if (at is RenderAbstractViewport) return true;
      at = at is RenderObjectWithChildMixin ? at.child : null;
    }
    return false;
  }
}

// A touch beside a button. What it does then is told to all that is under the finger where the button itself is pressed.
class _Beside extends BoxHitTestEntry {
  _Beside(
    super.target,
    super.localPosition,
    this._way, {
    required this.forPointer,
  });

  final List<HitTestEntry> _way;

  // Whether it is near enough for a mouse or a trackpad too.
  final bool forPointer;

  bool _down = false;

  void tell(PointerEvent event) {
    if (event is PointerDownEvent) {
      _down =
          event.buttons == kPrimaryButton &&
          (forPointer ||
              event.kind != PointerDeviceKind.mouse &&
                  event.kind != PointerDeviceKind.trackpad);
    }
    if (!_down) return;
    final whole = event.original ?? event, host = event.transform;
    for (final entry in _way) {
      final own = entry.transform;
      entry.target.handleEvent(
        whole.transformed(
          own == null
              ? host
              : host == null
              ? own
              : own.multiplied(host),
        ),
        entry,
      );
    }
    if (event is PointerUpEvent || event is PointerCancelEvent) _down = false;
  }
}
