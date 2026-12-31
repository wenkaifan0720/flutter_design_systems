import 'dart:async' show scheduleMicrotask;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// All of the screen beside an open menu or popover. A tap there closes it and goes no further. A finger that pulls there closes it too, and what
/// scrolls under that finger goes with the same pull, as on an iPhone.
class BesideOpen extends StatefulWidget {
  /// Calls [onLeave] for a tap or a pull.
  const BesideOpen({super.key, required this.onLeave, this.child});

  /// Asks to close the menu.
  final VoidCallback onLeave;

  /// What is drawn there, as a dim.
  final Widget? child;

  @override
  State<BesideOpen> createState() => _BesideOpenState();
}

class _BesideOpenState extends State<BesideOpen> {
  final _pane = GlobalKey();

  // What a finger that goes down here would touch if the menu weren't open.
  Set<HitTestTarget> _under(PointerDownEvent down) {
    final pane = _pane.currentContext!.findRenderObject()! as _RenderPane,
        under = HitTestResult();
    pane.away = true;
    RendererBinding.instance.hitTestInView(under, down.position, down.viewId);
    pane.away = false;
    return {for (final entry in under.path) entry.target};
  }

  void _down(PointerDownEvent down) {
    final under = _under(down), scrolls = <Axis, ScrollableState>{};
    // The innermost of each direction that a pull with this kind of pointer moves.
    void visit(Element element) {
      if (element case StatefulElement(:final ScrollableState state)
          when under.contains(element.findRenderObject()) &&
              ScrollConfiguration.of(element).dragDevices.contains(down.kind) &&
              state.position.physics.shouldAcceptUserOffset(state.position)) {
        scrolls[axisDirectionToAxis(state.axisDirection)] = state;
      }
      element.visitChildren(visit);
    }

    Overlay.of(context, rootOverlay: true).context.visitChildElements(visit);
    _Pull(
      down,
      scrolls,
      settings: MediaQuery.maybeGestureSettingsOf(context),
      onStart: () {
        if (mounted) widget.onLeave();
      },
    );
  }

  @override
  Widget build(BuildContext context) => _Pane(
    key: _pane,
    child: Listener(
      onPointerDown: _down,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: widget.onLeave,
        child: widget.child,
      ),
    ),
  );
}

// One finger that went down beside an open menu. It is on its own, since the menu is gone while the finger still pulls the page.
class _Pull {
  _Pull(
    PointerDownEvent down,
    Map<Axis, ScrollableState> scrolls, {
    required DeviceGestureSettings? settings,
    required this.onStart,
  }) {
    // For a pull that moves nothing.
    _fingers.add(
      PanGestureRecognizer()
        ..gestureSettings = settings
        ..onStart = ((_) => onStart())
        ..addPointer(down),
    );
    for (final MapEntry(key: axis, value: scrolled) in scrolls.entries) {
      final position = scrolled.position, physics = position.physics;
      _fingers.add(
        (axis == Axis.vertical
              ? VerticalDragGestureRecognizer()
              : HorizontalDragGestureRecognizer())
          ..gestureSettings = settings
          ..dragStartBehavior = scrolled.widget.dragStartBehavior
          ..minFlingDistance = physics.minFlingDistance
          ..minFlingVelocity = physics.minFlingVelocity
          ..maxFlingVelocity = physics.maxFlingVelocity
          ..velocityTrackerBuilder = ScrollConfiguration.of(scrolled.context)
              .velocityTrackerBuilder(scrolled.context)
          ..onStart = (details) {
            if (scrolled.mounted) {
              _drag = position.drag(details, () => _drag = null);
            }
            onStart();
          }
          ..onUpdate = ((details) => _drag?.update(details))
          ..onEnd = ((details) => _drag?.end(details))
          ..onCancel = (() => _drag?.cancel())
          ..addPointer(down),
      );
    }
    GestureBinding.instance.pointerRouter.addRoute(down.pointer, _heard);
  }

  final VoidCallback onStart;
  final _fingers = <GestureRecognizer>[];
  Drag? _drag;

  void _heard(PointerEvent event) {
    if (event is! PointerUpEvent && event is! PointerCancelEvent) return;
    GestureBinding.instance.pointerRouter.removeRoute(event.pointer, _heard);
    // Once they have heard it too.
    scheduleMicrotask(() {
      for (final finger in _fingers) {
        finger.dispose();
      }
    });
  }
}

class _Pane extends SingleChildRenderObjectWidget {
  const _Pane({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPane();
}

class _RenderPane extends RenderProxyBox {
  /// Whether a finger goes through it, to find what is under it.
  bool away = false;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      !away && super.hitTest(result, position: position);
}
