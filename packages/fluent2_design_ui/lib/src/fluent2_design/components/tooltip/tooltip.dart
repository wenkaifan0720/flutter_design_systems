import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/relief.dart';
import '../../parts/mobile.dart';
import '../../parts/sizes.dart';
import '../../parts/arrow.dart';
import '../../parts/corners.dart';
import '../../styled.dart';
import '../../theme.dart';
import 'arrow_placement.dart';

/// The space around a tooltip's text.
const EdgeInsets _bubbleInsets = EdgeInsets.fromLTRB(12, 5, 12, 7);

// On a phone: TooltipTokenSet.swift and TooltipTokens.kt.
const EdgeInsets _iosInsets = EdgeInsets.symmetric(horizontal: 12, vertical: 8);
const EdgeInsets _androidInsets = EdgeInsets.symmetric(
  horizontal: 8,
  vertical: 12,
);

/// A tooltip's background.
enum Fluent2TooltipAppearance {
  /// The surface colour, the default.
  normal,

  /// Dark, with light text, also in dark mode.
  inverted,
}

/// Where a tooltip opens. When there is no room, it opens on the opposite side.
enum Fluent2TooltipPosition {
  /// Above, the default.
  above,

  /// Below.
  below,

  /// At the end side, as for a navigation rail.
  after,
}

/// Only the bubble of a [Fluent2Tooltip], drawn in place.
///
/// ```dart
/// Fluent2TooltipBubble(message: 'Share', appearance: Fluent2TooltipAppearance.inverted)
/// ```
class Fluent2TooltipBubble extends StatelessWidget {
  /// A bubble with [message].
  const Fluent2TooltipBubble({
    required this.message,
    this.appearance = Fluent2TooltipAppearance.normal,
    this.placement,
    this.style,
    super.key,
  });

  /// Its style, over [Fluent2ThemeData.tooltipTheme].
  ///
  /// Doesn't use `iconSize` and `tapTargetSize`. Also uses `depth` and
  /// `shadows`.
  final Fluent2Style? style;

  /// The text.
  final String message;

  /// The background.
  final Fluent2TooltipAppearance appearance;

  /// Where the arrow is; null draws none.
  final Fluent2ArrowPlacement? placement;

  /// The height of the arrow.
  static const double arrow = 6;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final phone = fluent2OnMobile(t);
    // A phone's tooltip is always the dark one.
    final inverted = phone || appearance == Fluent2TooltipAppearance.inverted;
    final look = Fluent2StyleOf(
      [style, t.tooltipTheme],
      {if (inverted) WidgetState.selected},
    );
    final fill =
        look.backgroundColor ??
        (inverted
            ? t.colors.neutralBackgroundStatic
            : t.colors.neutralBackground1);
    final ink =
        look.foregroundColor ??
        (inverted
            ? t.colors.neutralForegroundStaticInverted
            : t.colors.neutralForeground1);
    final p = placement;
    final shadows = fluent2Shadows(look, t.shadows.shadow8);
    // A line only where no shadow sets the bubble apart.
    final side = fluent2Border(
      t,
      look,
      inverted || (shadows?.isNotEmpty ?? false)
          ? t.colors.transparentStroke
          : fluent2FloatingLine(t, shadows),
    );
    final bubble = ConstrainedBox(
      constraints: fluent2Constraints(
        look,
        maxWidth: phone ? Fluent2Mobile.pick(t, 250, 300) : 240,
      ),
      child: Fluent2Plate(
        fill: fill,
        side: side,
        radius: Fluent2Mobile.menuRadius(t),
        shape: look.outline(t, Fluent2Mobile.menuCorner(t)),
        shadows: shadows,
        padding:
            look.padding(Directionality.of(context)) ??
            (phone
                ? Fluent2Mobile.pick(t, _iosInsets, _androidInsets)
                : _bubbleInsets),
        child: Text(
          message,
          style: (phone ? Fluent2Mobile.body2(t) : t.caption1)
              .merge(look.textStyle)
              .c(ink),
        ),
      ),
    );
    if (p == null) return bubble;
    return CustomPaint(
      foregroundPainter: _ArrowPainter(
        placement: p,
        fill: fill,
        line: side.color,
        height: arrow,
        corner: t.radiusMedium,
        // A placement that notifies repaints the arrow as it moves.
        repaint: p is Listenable ? p as Listenable : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: arrow),
        child: bubble,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(StringProperty('message', message))
      ..add(
        EnumProperty<Fluent2TooltipAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2TooltipAppearance.normal,
        ),
      )
      ..add(
        DiagnosticsProperty<Fluent2ArrowPlacement>(
          'placement',
          placement,
          defaultValue: null,
        ),
      );
  }
}

/// Paints the arrow.
class _ArrowPainter extends CustomPainter {
  _ArrowPainter({
    required this.placement,
    required this.fill,
    required this.line,
    required this.height,
    required this.corner,
    super.repaint,
  });

  final Fluent2ArrowPlacement placement;
  final Color fill;
  final Color line;
  final double height;
  final double corner;

  @override
  void paint(Canvas canvas, Size size) => fluent2PaintArrow(
    canvas,
    size,
    placement: placement,
    fill: fill,
    height: height,
    corner: corner,
    line: line,
  );

  // The placement is written during layout, after this painter was made.
  @override
  bool shouldRepaint(_ArrowPainter old) => true;
}

/// A short text about a control, shown when the pointer stays on it, on a long
/// press or when it gets the keyboard's focus. An icon button shows its own.
///
/// Don't put a button or anything important in it: not everybody gets to see
/// it.
///
/// ```dart
/// Fluent2Tooltip(message: 'Share', child: Fluent2IconButton(Fluent2Icon(Fluent2Icons.share), semanticLabel: 'Share', onPressed: share))
/// ```
class Fluent2Tooltip extends StatelessWidget {
  /// A tooltip with [message] for [child].
  const Fluent2Tooltip({
    required this.message,
    required this.child,
    this.appearance = Fluent2TooltipAppearance.normal,
    this.position = Fluent2TooltipPosition.above,
    this.withArrow = false,
    this.excludeFromSemantics = false,
    this.style,
    super.key,
  });

  /// Its style, over [Fluent2ThemeData.tooltipTheme].
  ///
  /// Doesn't use `iconSize` and `tapTargetSize`. Also uses `depth` and
  /// `shadows`.
  final Fluent2Style? style;

  /// The text.
  final String message;

  /// The control.
  final Widget child;

  /// Whether a screen reader leaves [message] out. A message that is the same
  /// as the control's name is always left out.
  final bool excludeFromSemantics;

  /// The background.
  final Fluent2TooltipAppearance appearance;

  /// Where it opens.
  final Fluent2TooltipPosition position;

  /// Whether an arrow points at [child].
  final bool withArrow;

  /// Where the bubble goes.
  RawPopoverPlacement get _placement => RawPopoverPlacement(
    side: switch (position) {
      Fluent2TooltipPosition.above => RawPopoverSide.above,
      Fluent2TooltipPosition.below => RawPopoverSide.below,
      Fluent2TooltipPosition.after => RawPopoverSide.end,
    },
    align: RawPopoverAlign.center,
    gap: 4,
    margin: 8,
    preferredExtent: 48,
    matchAnchorWidth: false,
  );

  @override
  Widget build(BuildContext context) {
    if (message.isEmpty) return child;
    final spring = RawMotionPolicy.of(context)
        .effects(dampingRatio: 1, stiffness: 1600);
    // The bubble comes and goes on its own spring. RawTooltip's animation
    // says only whether it shows: at once when it shows, and while it hides,
    // as long as the spring takes to close from open, so the bubble stays
    // until it has faded.
    final closing = _settleTime(spring);
    final aim = withArrow && position != Fluent2TooltipPosition.after
        ? _Aim()
        : null;
    return RawTooltipSemantics(
      child: RawTooltipPlacement(
        placement: _placement,
        builder: (context, positionDelegate) => RawTooltip(
          semanticsTooltip: excludeFromSemantics ? null : message,
          hoverDelay: const Duration(milliseconds: 250),
          dismissDelay: const Duration(milliseconds: 250),
          animationStyle: AnimationStyle(
            duration: Duration.zero,
            reverseDuration: closing,
          ),
          positionDelegate: positionDelegate,
          triggerMode: this is Fluent2MouseTooltip
              ? TooltipTriggerMode.manual
              : TooltipTriggerMode.longPress,
          ignorePointer: true,
          tooltipBuilder: (context, shown) => RawTooltipContent(
            animation: shown,
            child: ExcludeSemantics(
              child: _TipPresence(
                shown: shown,
                spring: spring,
                builder: (context, presence) => FadeTransition(
                  opacity: presence,
                  child: Builder(
                    builder: (context) {
                      aim?.bubble = context;
                      return Fluent2TooltipBubble(
                        message: message,
                        appearance: appearance,
                        style: style,
                        placement: aim,
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          child: RawTooltipFocusTrigger(
            child: Builder(
              builder: (context) {
                aim?.anchor = context;
                return child;
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(StringProperty('message', message))
      ..add(
        FlagProperty(
          'excludeFromSemantics',
          value: excludeFromSemantics,
          ifTrue: 'excluded from semantics',
        ),
      )
      ..add(
        EnumProperty<Fluent2TooltipAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2TooltipAppearance.normal,
        ),
      )
      ..add(
        EnumProperty<Fluent2TooltipPosition>(
          'position',
          position,
          defaultValue: Fluent2TooltipPosition.above,
        ),
      )
      ..add(FlagProperty('withArrow', value: withArrow, ifTrue: 'withArrow'));
  }
}

/// A tooltip that a finger doesn't open, for what a long press picks up.
class Fluent2MouseTooltip extends Fluent2Tooltip {
  /// A tooltip with [message] for [child].
  const Fluent2MouseTooltip({
    required super.message,
    required super.child,
    super.position,
    super.excludeFromSemantics,
    super.key,
  });
}

/// The arrow's place, from where the bubble is.
class _Aim extends Fluent2ArrowPlacement {
  /// The control and the bubble.
  BuildContext? anchor;
  BuildContext? bubble;

  RenderBox? _box(BuildContext? context) {
    final box = context != null && context.mounted
        ? context.findRenderObject()
        : null;
    return box is RenderBox && box.attached && box.hasSize ? box : null;
  }

  @override
  bool get isAbove {
    final control = _box(anchor);
    final tip = _box(bubble);
    if (control == null || tip == null) return true;
    return tip.localToGlobal(tip.size.center(Offset.zero)).dy <
        control.localToGlobal(control.size.center(Offset.zero)).dy;
  }

  @override
  double get offset {
    final control = _box(anchor);
    final tip = _box(bubble);
    if (control == null || tip == null) return 0;
    return control.localToGlobal(control.size.center(Offset.zero)).dx -
        tip.localToGlobal(Offset.zero).dx;
  }
}

// A tip's presence, 0 to 1, on [spring]: toward 1 while [shown] runs forward or has completed, toward 0 while it runs
// back.
class _TipPresence extends StatefulWidget {
  const _TipPresence({
    required this.shown,
    required this.spring,
    required this.builder,
  });

  final Animation<double> shown;
  final SpringDescription spring;
  final Widget Function(BuildContext context, Animation<double> presence)
  builder;

  @override
  State<_TipPresence> createState() => _TipPresenceState();
}

class _TipPresenceState extends State<_TipPresence>
    with SingleTickerProviderStateMixin {
  // Bounded: a tip's presence is an opacity, 0 to 1.
  late final AnimationController _presence = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    _presence.addStatusListener(_settled);
    widget.shown.addStatusListener(_follow);
    _follow(widget.shown.status);
  }

  @override
  void didUpdateWidget(_TipPresence oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shown != widget.shown) {
      oldWidget.shown.removeStatusListener(_follow);
      widget.shown.addStatusListener(_follow);
      _follow(widget.shown.status);
    }
  }

  @override
  void dispose() {
    widget.shown.removeStatusListener(_follow);
    _presence.dispose();
    super.dispose();
  }

  void _follow(AnimationStatus status) {
    final target = status.isForwardOrCompleted ? 1.0 : 0.0;
    if (_presence.value == target && !_presence.isAnimating) return;
    _presence.springTo(target, widget.spring);
  }

  // The spring started or came to rest: whether the tip is gone may change.
  void _settled(AnimationStatus status) {
    if (mounted) setState(() {});
  }

  // A hiding tip is gone once its spring has closed it, as ui_core's tooltip
  // took it away then. RawTooltip's own animation can run on (it lasts as
  // long as a close from fully open), and the tip would stay in place,
  // unseen, where a pointer could bring it back.
  bool get _gone =>
      !widget.shown.isForwardOrCompleted &&
      !_presence.isAnimating &&
      _presence.value == 0;

  @override
  Widget build(BuildContext context) =>
      _gone ? const SizedBox.shrink() : widget.builder(context, _presence);
}

// How long [spring] takes to close a tip from open: until its simulation is done, to the millisecond above.
Duration _settleTime(SpringDescription spring) {
  final closing = rawSpringSimulation(spring, from: 1, to: 0);
  var ms = 1;
  while (ms < 5000 && !closing.isDone(ms / 1000)) {
    ms++;
  }
  return Duration(milliseconds: ms);
}
