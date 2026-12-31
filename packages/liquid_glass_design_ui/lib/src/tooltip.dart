import 'dart:math' as math;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawTooltipFocusTrigger, RawTooltipSemantics;

import 'hover.dart' show presentsAsPhone;
import 'over_all.dart' show DrawnOver;
import 'tones.dart';
import 'squircle.dart';

// Apple's tooltip, measured on a Mac: 21 high, its words 11 points with about 6 either side; its leading edge at the pointer and its top 26
// under it. A plain plate, not glass, as its window looks captured alone.
const double _high = 21,
    _side = 6,
    _over = 2.5,
    _under = 26,
    _margin = 4,
    _radius = 5,
    _gap = 6,
    _widest = 300;
// How far beside it a pointer is still on it, ours: one that comes straight down from the control comes along its edge.
const double _beside = 8;
const _plate = Tones(
  Color(0xFFE2E2E2),
  Color(0xFF464646),
  Color(0xFFE2E2E2),
  Color(0xFF464646),
);
const _words = Tones(
  Color(0xD9000000),
  Color(0xD9FFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);

/// A few words on what a control does, shown while a pointer rests on it or the keyboard's focus is on it, as a Mac shows a control's help.
///
/// Put it round the control, with [enabled] as the control's: a disabled control shows none, as on a Mac. A finger never shows it (a touch
/// screen has no resting pointer), and on an iPhone it never shows at all, so say on the page what people there have to know. It is a plain plate, not glass: light grey on a light page, dark grey on a dark one, the same over a
/// photograph. Its leading edge is at the pointer and its top 26 under it; from the keys it shows under the control. It keeps to the screen,
/// above the pointer where there is no room under it, and mirrors in right to left. A screen reader hears [message] with the control, and once
/// where the control already says it.
///
/// It stays while the pointer is on the control, on the tooltip or on the short way between them, so that someone who magnifies the screen can
/// read it to its end. It takes nothing from what lies under it: a press, a wheel and a hover go through. A press closes it, and so do a wheel
/// and Escape; over another control with a tooltip that one's shows at once instead.
///
/// Words that a list, a table or a sidebar has cut off need none. With a Mac's sizes they show whole by themselves while a pointer rests on them,
/// and not where one of these lies round them.
///
/// ```dart
/// GlassTooltip(
///   message: 'Share this photograph',
///   child: GlassButton.round(icon: const Icon(Symbols.ios_share), semanticLabel: 'Share', onPressed: share),
/// )
/// ```
///
/// {@category Overlays}
class GlassTooltip extends StatefulWidget {
  /// Shows [message] for [child].
  const GlassTooltip({
    super.key,
    required this.message,
    this.enabled = true,
    this.brightness,
    required this.child,
  }) : _name = false;

  /// The name of a control that shows only an icon: for a resting pointer alone, not for the keys, and nothing more to a screen reader, which has it
  /// from the control. The control keeps its state when [enabled] changes.
  @internal
  const GlassTooltip.internal({
    super.key,
    required this.message,
    required this.enabled,
    required this.child,
  }) : _name = true,
       brightness = null;

  final bool _name;

  /// What it says: a few words, wrapped past 300 points.
  final String message;

  /// Whether the control is on; when not, it shows nothing, and a screen reader still hears [message].
  final bool enabled;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The control it tells of.
  final Widget child;

  /// How long a pointer rests on the control before it shows.
  static const Duration wait = Duration(seconds: 1);

  @override
  State<GlassTooltip> createState() => _GlassTooltipState();
}

class _GlassTooltipState extends State<GlassTooltip> {
  // Where the pointer is on the control while it is over it; null: it is not, and the keys show the tip under the control.
  Offset? _pointer;

  // The same as the tip came: it stays in its place while the pointer goes on.
  Offset? _from;

  final _tip = GlobalKey(debugLabel: 'GlassTooltip');

  // Where the pointer was last in the window, and where it left the control for the tip; null: it hasn't.
  Offset? _last, _left;

  // How long the tip waits once the pointer has left the control: until it is told to go. RawTooltip can't be told so before it has left.
  static const _told = Duration(days: 1);

  void _hovers(PointerEvent e) {
    _pointer = e.localPosition;
    _last = e.position;
    _come();
  }

  // The pointer has left the control. RawTooltip takes nothing under the pointer for the tip, which lets everything through, so this looks where
  // it goes. One that hasn't moved had the control taken from under it, by a page that scrolls or something that has opened.
  void _leaves(PointerExitEvent e) {
    final last = _last;
    _pointer = _last = null;
    if (_tip.currentContext == null) return;
    if (last == null || last == e.position || !_nears(e.position, last)) {
      RawTooltip.dismissAllToolTips();
      return;
    }
    if (_left == null) {
      GestureBinding.instance.pointerRouter.addGlobalRoute(_goesOn);
    }
    _left = last;
  }

  void _goesOn(PointerEvent e) {
    final left = _left;
    if (left == null || e.kind != PointerDeviceKind.mouse) return;
    if (e is PointerHoverEvent
        ? !_nears(e.position, left)
        : e is PointerRemovedEvent || e is PointerSignalEvent) {
      _come();
      RawTooltip.dismissAllToolTips();
    }
  }

  // The pointer is back on the control, or the tip is gone.
  void _come() {
    if (_left == null) return;
    _left = null;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_goesOn);
  }

  // Whether [at] is on the tip or between it and [from], both in the window: whether the line from [from] through [at] meets the tip there or
  // further on.
  bool _nears(Offset at, Offset from) {
    final box = _tip.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return false;
    final tip = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    ).inflate(_beside);
    if (tip.contains(at)) return true;
    var first = 1.0, last = double.infinity;
    for (final (from, way, low, high) in [
      (from.dx, at.dx - from.dx, tip.left, tip.right),
      (from.dy, at.dy - from.dy, tip.top, tip.bottom),
    ]) {
      if (way == 0) {
        if (from < low || from > high) return false;
        continue;
      }
      final a = (low - from) / way, b = (high - from) / way;
      first = math.max(first, math.min(a, b));
      last = math.min(last, math.max(a, b));
    }
    return first <= last;
  }

  @override
  void dispose() {
    _come();
    super.dispose();
  }

  Offset _place(TooltipPositionContext tip) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final pad = MediaQuery.maybePaddingOf(context) ?? EdgeInsets.zero;
    final control = Rect.fromCenter(
      center: tip.target,
      width: tip.targetSize.width,
      height: tip.targetSize.height,
    );
    final size = tip.tooltipSize, room = tip.overlaySize;
    final minX = pad.left + _margin,
        maxX = room.width - pad.right - _margin - size.width;
    final minY = pad.top + _margin,
        maxY = room.height - pad.bottom - _margin - size.height;
    double x, y;
    if (_from case final p?) {
      final at = control.topLeft + p;
      x = rtl ? at.dx - size.width : at.dx;
      y = at.dy + _under;
      if (y > maxY) y = at.dy - _gap - size.height;
    } else {
      x = rtl ? control.right - size.width : control.left;
      y = control.bottom + _gap;
      if (y > maxY) y = control.top - _gap - size.height;
    }
    return Offset(
      maxX < minX ? minX : x.clamp(minX, maxX),
      maxY < minY ? minY : y.clamp(minY, maxY),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget._name) return _tooltip(widget.child);
    // An iPhone shows no tips: it has no pointer to rest on a part.
    if (!widget.enabled || presentsAsPhone(context)) {
      return RawTooltipSemantics(
        child: Semantics(tooltip: widget.message, child: widget.child),
      );
    }
    return RawTooltipSemantics(
      child: _tooltip(RawTooltipFocusTrigger(child: widget.child)),
    );
  }

  Widget _tooltip(Widget child) => RawTooltip(
    semanticsTooltip: widget._name ? null : widget.message,
    // Round a control that is off, and stays in its place, it waits for ever; it would still come at once after another's.
    hoverDelay: widget.enabled ? GlassTooltip.wait : _told,
    dismissDelay: _told,
    triggerMode: TooltipTriggerMode.manual,
    enableFeedback: false,
    ignorePointer: true,
    animationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 100),
      reverseDuration: Duration(milliseconds: 100),
    ),
    positionDelegate: _place,
    tooltipBuilder: (context, animation) => !widget.enabled
        ? const SizedBox.shrink()
        : _Tip(
            key: _tip,
            onCome: () => _from = _pointer,
            onGone: _come,
            child: ExcludeSemantics(
              child: DrawnOver(
                child: FadeTransition(
                  opacity: animation,
                  child: TipPlate(
                    brightness: widget.brightness,
                    widest: _widest,
                    builder: (context, ink) => Text(
                      widget.message,
                      style: DefaultTextStyle.of(context).style.merge(
                        TextStyle(
                          fontSize: 11,
                          height: 16 / 11,
                          leadingDistribution: TextLeadingDistribution.even,
                          color: ink,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
    child: MouseRegion(
      opaque: false,
      onEnter: _hovers,
      onHover: _hovers,
      onExit: _leaves,
      child: child,
    ),
  );
}

// Tells when the tip comes, before it has a place, and when it is gone.
class _Tip extends StatefulWidget {
  const _Tip({
    super.key,
    required this.onCome,
    required this.onGone,
    required this.child,
  });

  final VoidCallback onCome, onGone;
  final Widget child;

  @override
  State<_Tip> createState() => _TipState();
}

class _TipState extends State<_Tip> {
  @override
  void initState() {
    super.initState();
    widget.onCome();
  }

  @override
  void dispose() {
    widget.onGone();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The plate that a tooltip's words lie on.
@internal
class TipPlate extends StatelessWidget {
  /// Creates it.
  const TipPlate({
    super.key,
    this.brightness,
    this.side = _side,
    this.widest = double.infinity,
    required this.builder,
  });

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// How far the words are from its sides, and how wide it gets at most.
  final double side, widest;

  /// Builds the words, in the colour they have on it.
  final Widget Function(BuildContext context, Color ink) builder;

  /// How far the words are under its top.
  static const double over = _over;

  @override
  Widget build(BuildContext context) {
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) => ConstrainedBox(
        constraints: BoxConstraints(minHeight: _high, maxWidth: widest),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: _plate.at(dark, strong),
            shape: GlassRoundedSuperellipseBorder(
              borderRadius: const BorderRadius.all(Radius.circular(_radius)),
              side: BorderSide(
                color: const Color(0xFFFFFFFF)
                    .withValues(alpha: .08 + .07 * dark),
                width: .5,
              ),
            ),
            shadows: const [
              BoxShadow(color: Color(0x1F000000), blurRadius: 1),
              BoxShadow(
                color: Color(0x24000000),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: side, vertical: _over),
            child: builder(context, _words.at(dark, strong)),
          ),
        ),
      ),
    );
  }
}
