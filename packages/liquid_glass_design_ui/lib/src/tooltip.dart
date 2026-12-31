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
    _under = 26,
    _margin = 4,
    _radius = 5,
    _gap = 6,
    _widest = 300;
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
/// above the pointer where there is no room under it, and mirrors in right to left. Escape hides it. A screen reader hears [message] with the
/// control, and once where the control already says it.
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
  });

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
    if (_pointer case final p?) {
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
    // An iPhone shows no tips: it has no pointer to rest on a part.
    if (!widget.enabled || presentsAsPhone(context)) {
      return RawTooltipSemantics(
        child: Semantics(tooltip: widget.message, child: widget.child),
      );
    }
    return RawTooltipSemantics(
      child: RawTooltip(
        semanticsTooltip: widget.message,
        hoverDelay: GlassTooltip.wait,
        dismissDelay: Duration.zero,
        triggerMode: TooltipTriggerMode.manual,
        enableFeedback: false,
        ignorePointer: true,
        animationStyle: const AnimationStyle(
          duration: Duration(milliseconds: 100),
          reverseDuration: Duration(milliseconds: 100),
        ),
        positionDelegate: _place,
        tooltipBuilder: (context, animation) => ExcludeSemantics(
          child: DrawnOver(
            child: FadeTransition(
              opacity: animation,
              child: _Plate(
                message: widget.message,
                brightness: widget.brightness,
              ),
            ),
          ),
        ),
        child: RawTooltipFocusTrigger(
          child: MouseRegion(
            opaque: false,
            onEnter: (e) => _pointer = e.localPosition,
            onHover: (e) => _pointer = e.localPosition,
            onExit: (_) => _pointer = null,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class _Plate extends StatelessWidget {
  const _Plate({required this.message, required this.brightness});

  final String message;
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _high, maxWidth: _widest),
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
            padding: const EdgeInsets.symmetric(
              horizontal: _side,
              vertical: 2.5,
            ),
            child: Text(
              message,
              style: DefaultTextStyle.of(context).style.merge(
                TextStyle(
                  fontSize: 11,
                  height: 16 / 11,
                  color: _words.at(dark, strong),
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
