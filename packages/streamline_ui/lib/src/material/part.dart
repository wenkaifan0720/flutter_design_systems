// Drives a Streamline part's paint from ui_core's states. Internal.
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'ink.dart';
import 'metal.dart';
import 'touch.dart';

/// Paints a part at its state.
typedef MetalPaint = void Function(Canvas c, Size s, PV v);

/// A part's material, animated from the [states] its ui_core behaviour
/// reports: press travel (70 ms in, 240 ms back with a small spring), the
/// focus lamp (only while the focus should show), and [on] (latched, chosen,
/// thrown) with its own timing. A mouse pointer over it brings the lamp's
/// reflection; it repaints on its own layer, so a hover or press repaints
/// only this part. With Reduce Motion every state comes at once. Disabled, it
/// stays solid, its colour drained, and takes no pointer.
class MetalPart extends StatefulWidget {
  /// A part painted by [paint] in [states].
  const MetalPart({
    super.key,
    required this.states,
    required this.paint,
    this.on = 0,
    this.onDuration = const Duration(milliseconds: 240),
    this.offDuration,
    this.onCurve = Curves.easeOutBack,
    this.offCurve,
    this.reactive = true,
    this.travel,
    this.child,
    this.builder,
  }) : assert(child == null || builder == null);

  /// The states ui_core reports.
  final Set<WidgetState> states;

  /// The painter.
  final MetalPaint paint;

  /// Latched, chosen or thrown: 0 or 1.
  final double on;

  /// How long [on] takes to reach 1, and back to 0.
  final Duration onDuration;

  /// How long [on] takes back to 0; [onDuration] when null.
  final Duration? offDuration;

  /// The curves of [on] going to 1 and back.
  final Curve onCurve;

  /// The curve of [on] back to 0; [onCurve] when null.
  final Curve? offCurve;

  /// Whether the lamp's reflection follows a mouse pointer over it.
  final bool reactive;

  /// How far [child] travels down with the part.
  final double Function(PV v)? travel;

  /// What sits on the part (a legend, an icon).
  final Widget? child;

  /// Builds what sits on the part from its state, for words and icons that
  /// change with it (lit as it turns on); in place of [child].
  final Widget Function(BuildContext context, PV v)? builder;

  @override
  State<MetalPart> createState() => _MetalPartState();
}

class _MetalPartState extends State<MetalPart> with TickerProviderStateMixin {
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 70),
    reverseDuration: const Duration(milliseconds: 240),
  );
  late final CurvedAnimation _pressC = CurvedAnimation(
    parent: _press,
    curve: Curves.easeOut,
    reverseCurve: Curves.easeOutBack.flipped,
  );
  late final AnimationController _focus = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    reverseDuration: const Duration(milliseconds: 200),
  );
  late final AnimationController _on = AnimationController.unbounded(
    vsync: this,
    value: widget.on,
  );
  Touch? _touch;
  bool _still = false;
  bool _down = false;
  double? _target;

  bool get _enabled => !widget.states.contains(WidgetState.disabled);

  // Whether it answers a mouse.
  bool get _lit => widget.reactive && _enabled;

  @override
  void initState() {
    super.initState();
    if (widget.reactive) _touch = Touch(this);
    _sync(initial: true);
  }

  ValueNotifier<Offset?>? _relay;
  bool _spread = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _touch
      ?..still = _still
      ..behind = context.getInheritedWidgetOfExactType<_Behind>()?.touch;
    final hover = context.getInheritedWidgetOfExactType<_HoverRelay>();
    _spread = hover?.spread ?? true;
    final relay = hover?.pointer;
    if (relay != _relay) {
      _relay?.removeListener(_relayed);
      _relay = relay?..addListener(_relayed);
    }
  }

  // The mouse over the control round the part: the reflection under it
  // where it is over the part, at the part's middle elsewhere.
  void _relayed() {
    final t = _touch;
    final at = _relay?.value;
    final box = context.findRenderObject();
    if (t == null || box is! RenderBox || !box.hasSize) return;
    if (at == null || !_lit) {
      t.leave();
      return;
    }
    final local = box.globalToLocal(at);
    if ((Offset.zero & box.size).contains(local)) {
      t.aim(local);
    } else if (_spread) {
      t.aim(box.size.center(Offset.zero));
    } else {
      t.leave();
    }
  }

  @override
  void didUpdateWidget(MetalPart old) {
    super.didUpdateWidget(old);
    if (widget.reactive && _touch == null) {
      _touch = Touch(this)
        ..still = _still
        ..behind = context.getInheritedWidgetOfExactType<_Behind>()?.touch;
    }
    // It takes the mouse no more, so it hears nothing of it leaving.
    if (!_lit) _touch?.leave();
    _sync();
  }

  void _sync({bool initial = false}) {
    final s = widget.states;
    final pressed = s.contains(WidgetState.pressed) && _enabled;
    if (pressed != _down) {
      _down = pressed;
      if (_still) {
        _press.value = pressed ? 1 : 0;
      } else if (pressed) {
        unawaited(_press.forward());
      } else if (_press.isAnimating && _press.value < 1) {
        // A quick tap still shows the key's whole travel.
        unawaited(
          _press.forward().then((_) {
            if (!_down && mounted) unawaited(_press.reverse());
          }),
        );
      } else {
        unawaited(_press.reverse());
      }
    }
    final focused = s.contains(WidgetState.focused) && _enabled;
    if (_still || initial) {
      _focus.value = focused ? 1 : 0;
    } else if (focused) {
      unawaited(_focus.forward());
    } else {
      unawaited(_focus.reverse());
    }
    if (_on.value != widget.on) {
      if (initial || _still) {
        _on.value = widget.on;
      } else if (!_on.isAnimating || _target != widget.on) {
        final up = widget.on > _on.value;
        _target = widget.on;
        unawaited(
          _on.animateTo(
            widget.on,
            duration: up
                ? widget.onDuration
                : (widget.offDuration ?? widget.onDuration),
            curve: up ? widget.onCurve : (widget.offCurve ?? widget.onCurve),
          ),
        );
      }
    }
  }

  PV get _pv => PV(
    press: _pressC.value,
    focus: Curves.easeInOut.transform(_focus.value),
    on: _on.value,
    enabled: _enabled,
    touch: _lit ? _touch : null,
  );

  @override
  void dispose() {
    _relay?.removeListener(_relayed);
    _pressC.dispose();
    _press.dispose();
    _focus.dispose();
    _on.dispose();
    _touch?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repaint = Listenable.merge([_press, _focus, _on, ?_touch]);
    Widget? child = widget.child;
    final build = widget.builder;
    if (build != null) {
      child = AnimatedBuilder(
        animation: Listenable.merge([_press, _on]),
        builder: (context, _) => build(context, _pv),
      );
    }
    final travel = widget.travel;
    if (child != null && travel != null) {
      final inner = child;
      child = AnimatedBuilder(
        animation: Listenable.merge([_press, _on]),
        builder: (context, _) =>
            Transform.translate(offset: Offset(0, travel(_pv)), child: inner),
      );
    }
    final t = _touch;
    Widget body = InkPaint(
      painter: _MetalPainter(widget.paint, () => _pv, repaint),
      child: t == null || child == null
          ? child
          : _Behind(touch: t, child: child),
    );
    if (t != null && _lit && _relay == null) {
      body = MouseRegion(
        opaque: false,
        onEnter: t.enter,
        onHover: t.move,
        onExit: t.exit,
        child: RepaintBoundary(child: body),
      );
    } else {
      body = RepaintBoundary(child: body);
    }
    if (!_enabled) {
      final night = Metal.of(context).night;
      body = ColorFiltered(
        colorFilter: ColorFilter.matrix(unlit(night ? 0.58 : 0.84)),
        child: body,
      );
    }
    return body;
  }
}

/// A control larger than its part (a check box with its words, a slider's
/// track): a mouse anywhere over [child] brings the reflection of the
/// [MetalPart]s in it, under the pointer where it is over a part, at the
/// part's middle elsewhere, as a press on the words presses the part.
class PartHover extends StatefulWidget {
  /// Relays a mouse over [child] to its parts.
  const PartHover({super.key, this.spread = true, required this.child});

  /// Whether a part catches the reflection wherever the mouse is over
  /// [child]; when false, only the part under the mouse does.
  final bool spread;

  /// The control.
  final Widget child;

  @override
  State<PartHover> createState() => _PartHoverState();
}

class _PartHoverState extends State<PartHover> {
  final ValueNotifier<Offset?> _pointer = ValueNotifier(null);

  void _at(PointerEvent e) {
    if (e.kind == PointerDeviceKind.mouse) _pointer.value = e.position;
  }

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    opaque: false,
    onEnter: _at,
    onHover: _at,
    onExit: (_) => _pointer.value = null,
    child: _HoverRelay(
      pointer: _pointer,
      spread: widget.spread,
      child: widget.child,
    ),
  );
}

class _HoverRelay extends InheritedWidget {
  const _HoverRelay({
    required this.pointer,
    required this.spread,
    required super.child,
  });

  final ValueNotifier<Offset?> pointer;
  final bool spread;

  @override
  bool updateShouldNotify(_HoverRelay old) =>
      old.pointer != pointer || old.spread != spread;
}

/// The reflection of the part the parts in [child] lie on.
class _Behind extends InheritedWidget {
  const _Behind({required this.touch, required super.child});

  final Touch touch;

  @override
  bool updateShouldNotify(_Behind old) => old.touch != touch;
}

class _MetalPainter extends CustomPainter {
  _MetalPainter(this.fn, this.state, Listenable repaint)
    : super(repaint: repaint);

  final MetalPaint fn;
  final PV Function() state;

  @override
  void paint(Canvas canvas, Size size) => fn(canvas, size, state());

  @override
  bool shouldRepaint(_MetalPainter old) => true;
}

// Saturation 0.2: a dead part keeps a trace of its colour, darkened by [k].
const List<double> _dead = [
  0.37, 0.572, 0.058, 0, 0, //
  0.17, 0.772, 0.058, 0, 0, //
  0.17, 0.572, 0.258, 0, 0, //
  0, 0, 0, 1, 0, //
];

/// The colour matrix of a part that takes no input: unlit and drained.
List<double> unlit(double k) => [
  for (var r = 0; r < 3; r++) ...[
    for (var c = 0; c < 3; c++) _dead[r * 5 + c] * k,
    0,
    0,
  ],
  0, 0, 0, 1, 0, //
];
