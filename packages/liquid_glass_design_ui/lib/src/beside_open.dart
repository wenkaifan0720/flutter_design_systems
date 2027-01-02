import 'dart:async' show scheduleMicrotask;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

import 'too_soon.dart';

/// All of the screen beside an open menu or popover. A tap there closes it and goes no further. A finger that pulls there closes it too, and what
/// scrolls under that finger goes with the same pull, as on an iPhone; so do a wheel and two fingers on a trackpad, as on an iPad. The second tap
/// of the double tap that opened it leaves it open.
class BesideOpen extends StatefulWidget {
  /// Calls [onLeave] for a tap, and for a pull unless it [pulls] not.
  const BesideOpen({
    super.key,
    required this.open,
    this.pulls = true,
    this.waits = kDoubleTapTimeout,
    required this.onLeave,
    this.child,
  });

  /// Whether the menu is open, and not on its way back.
  final bool open;

  /// Whether a pull closes it, and not only a tap.
  final bool pulls;

  /// How long after it opens a tap leaves it open.
  final Duration waits;

  /// Asks to close the menu.
  final VoidCallback onLeave;

  /// What is drawn there, as a dim.
  final Widget? child;

  @override
  State<BesideOpen> createState() => _BesideOpenState();
}

/// An open popover or sheet with what closes it for a screen reader: all of the screen, the last thing that is read. Only Apple's screen
/// readers have it, as with Flutter's [ModalBarrier]; the others close by the system's back.
class LeaveTold extends StatelessWidget {
  /// Calls [onLeave]; null where nothing beside [child] closes it.
  const LeaveTold({super.key, required this.onLeave, required this.child});

  /// Asks to close it.
  final VoidCallback? onLeave;

  /// The popover or sheet.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final leave = switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => onLeave,
      _ => null,
    };
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        leave == null
            ? const SizedBox.shrink()
            : Semantics(
                container: true,
                sortKey: const OrdinalSortKey(1),
                label: RawWidgetsLocalizations.of(context)
                    .modalBarrierDismissLabel,
                onTap: leave,
                onDismiss: leave,
                child: const SizedBox.expand(),
              ),
        Semantics(
          container: true,
          explicitChildNodes: true,
          sortKey: const OrdinalSortKey(0),
          child: child,
        ),
      ],
    );
  }
}

class _BesideOpenState extends State<BesideOpen> with JustOpened {
  final _pane = GlobalKey();
  bool _second = false; // whether the tap that is down came too soon

  @override
  Duration get waits => widget.waits;

  @override
  void initState() {
    super.initState();
    if (widget.open) opens();
  }

  @override
  void didUpdateWidget(BesideOpen old) {
    super.didUpdateWidget(old);
    if (widget.open && !old.open) opens();
  }

  // What a pointer at [event] would touch if the menu weren't open.
  HitTestResult _under(PointerEvent event) {
    final pane = _pane.currentContext!.findRenderObject()! as _RenderPane,
        under = HitTestResult();
    pane.away = true;
    RendererBinding.instance.hitTestInView(under, event.position, event.viewId);
    pane.away = false;
    return under;
  }

  void _wheeled(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    GestureBinding.instance.dispatchEvent(event, _under(event));
    widget.onLeave();
  }

  // A finger went down, or two on a trackpad.
  void _down(PointerEvent down) {
    final under = {for (final entry in _under(down).path) entry.target},
        scrolls = <Axis, ScrollableState>{};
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
  Widget build(BuildContext context) {
    final pane = Listener(
      onPointerDown: (_) => _second = justOpened,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: () => _second ? null : widget.onLeave(),
        child: widget.child,
      ),
    );
    return !widget.pulls
        ? pane
        : _Pane(
            key: _pane,
            child: Listener(
              onPointerDown: _down,
              onPointerPanZoomStart: _down,
              onPointerSignal: _wheeled,
              child: pane,
            ),
          );
  }
}

// One finger that went down beside an open menu. It is on its own, since the menu is gone while the finger still pulls the page.
class _Pull {
  _Pull(
    PointerEvent down,
    Map<Axis, ScrollableState> scrolls, {
    required DeviceGestureSettings? settings,
    required this.onStart,
  }) {
    void add(DragGestureRecognizer finger) {
      _fingers.add(finger);
      switch (down) {
        case PointerDownEvent():
          finger.addPointer(down);
        case PointerPanZoomStartEvent():
          finger.addPointerPanZoom(down);
      }
    }

    // For a pull that moves nothing.
    add(
      PanGestureRecognizer()
        ..gestureSettings = settings
        ..onStart = ((_) => onStart()),
    );
    for (final MapEntry(key: axis, value: scrolled) in scrolls.entries) {
      final position = scrolled.position, physics = position.physics;
      add(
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
          ..onCancel = (() => _drag?.cancel()),
      );
    }
    GestureBinding.instance.pointerRouter.addRoute(down.pointer, _heard);
  }

  final VoidCallback onStart;
  final _fingers = <GestureRecognizer>[];
  Drag? _drag;

  void _heard(PointerEvent event) {
    if (event is! PointerUpEvent &&
        event is! PointerCancelEvent &&
        event is! PointerPanZoomEndEvent) {
      return;
    }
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
