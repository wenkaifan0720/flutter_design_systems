import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/menu_row.dart';
import '../../parts/style_slots.dart';
import '../../parts/tip_hold.dart';
import '../../theme.dart';

/// A short text about a control, shown when the pointer stays on it, on a long press or when it gets the keyboard's
/// focus. An icon button shows its own.
///
/// Don't put anything important in it: not everybody gets to see it.
///
/// ```dart
/// CivicTooltip(
///   message: 'Print this page',
///   child: CivicIconButton(icon: Icon(LucideIcons.printer), semanticLabel: 'Print this page', onPressed: () {}),
/// )
/// ```
class CivicTooltip extends StatelessWidget {
  /// A tooltip with [message] for [child].
  const CivicTooltip({
    super.key,
    required this.message,
    required this.child,
    this.side = RawPopoverSide.above,
    this.triggerMode = TooltipTriggerMode.longPress,
    this.excludeFromSemantics = false,
    this.style,
  });

  /// The text; no tooltip when it is empty.
  final String message;

  /// The control.
  final Widget child;

  /// The side where it opens; the opposite one when there is no space.
  final RawPopoverSide side;

  /// What a finger does to show it.
  final TooltipTriggerMode triggerMode;

  /// Whether a screen reader leaves [message] out. A message that is the same as the control's name is always left out.
  final bool excludeFromSemantics;

  /// Its style, over [CivicThemeData.tooltipStyle].
  ///
  /// Doesn't use `edge` and `iconSize`.
  final CivicStyle? style;

  /// The largest width.
  static const double maxWidth = 280;

  @override
  Widget build(BuildContext context) {
    if (message.isEmpty) return child;
    // Over no Overlay (a toast shown above the app's Navigator) there is
    // nowhere to float the tip: the child keeps its words for a reader.
    if (Overlay.maybeOf(context) == null) {
      if (excludeFromSemantics) return child;
      return RawTooltipSemantics(
        child: Semantics(tooltip: message, child: child),
      );
    }
    return RawTooltipSemantics(
      child: RawTooltipPlacement(
        placement: RawPopoverPlacement(
          side: side,
          align: RawPopoverAlign.center,
          gap: CivicSpacing.s4,
          preferredExtent: 48,
          matchAnchorWidth: false,
          maxWidth: maxWidth,
        ),
        builder: (context, positionDelegate) => RawTooltip(
          semanticsTooltip: excludeFromSemantics ? null : message,
          hoverDelay: const Duration(milliseconds: 500),
          triggerMode: triggerMode,
          positionDelegate: positionDelegate,
          ignorePointer: true,
          animationStyle: _TipSpring.life,
          // Under a control whose menu or popover is open the tip paints
          // nothing (CivicTipHold).
          tooltipBuilder: (context, animation) => CivicTipHold.of(context)
              ? const SizedBox.shrink()
              : RawTooltipContent(
                  animation: animation,
                  child: ExcludeSemantics(
                    child: _TipSpring(
                      showing: animation,
                      builder: (context, presence) => _plate(context, presence),
                    ),
                  ),
                ),
          child: RawTooltipFocusTrigger(child: child),
        ),
      ),
    );
  }

  Widget _plate(BuildContext context, Animation<double> presence) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.tooltipStyle], const {});
    final plate = so.backgroundColor ?? t.textPrimary;
    return civicRise(
      animation: presence,
      fromAbove: RawTooltipPlacement.sideOf(context) == RawPopoverSide.below,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxWidth),
        child: civicSized(
          so,
          DecoratedBox(
            decoration: RawShapeDecoration(
              color: plate,
              shape: civicShape(
                t,
                so,
                RawCorner.small,
                side: so.side ?? BorderSide.none,
              ),
              shadows: so.shadows,
            ),
            child: Padding(
              padding:
                  so.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(
                    horizontal: CivicSpacing.s12,
                    vertical: CivicSpacing.s8,
                  ),
              child: Text(
                message,
                style: text.bodySmall
                    .merge(so.textStyle)
                    .copyWith(color: so.foregroundColor ?? t.background),
              ),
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
      ..add(StringProperty('message', message))
      ..add(
        EnumProperty<RawPopoverSide>(
          'side',
          side,
          defaultValue: RawPopoverSide.above,
        ),
      )
      ..add(
        EnumProperty<TooltipTriggerMode>(
          'triggerMode',
          triggerMode,
          defaultValue: TooltipTriggerMode.longPress,
        ),
      )
      ..add(
        FlagProperty(
          'excludeFromSemantics',
          value: excludeFromSemantics,
          ifTrue: 'excludeFromSemantics',
        ),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// Shows and hides the tooltip.
class _TipSpring extends StatefulWidget {
  const _TipSpring({required this.showing, required this.builder});

  /// How long a hidden tooltip stays in the tree, which is longer than it takes to disappear.
  static const AnimationStyle life = AnimationStyle(
    duration: Duration(milliseconds: 150),
    reverseDuration: Duration(milliseconds: 300),
  );

  final Animation<double> showing;
  final Widget Function(BuildContext context, Animation<double> presence)
  builder;

  @override
  State<_TipSpring> createState() => _TipSpringState();
}

class _TipSpringState extends State<_TipSpring>
    with SingleTickerProviderStateMixin {
  late final AnimationController _presence = AnimationController(vsync: this);
  bool? _shown;

  @override
  void initState() {
    super.initState();
    widget.showing.addStatusListener(_follow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow(widget.showing.status);
  }

  @override
  void didUpdateWidget(_TipSpring old) {
    super.didUpdateWidget(old);
    if (old.showing != widget.showing) {
      old.showing.removeStatusListener(_follow);
      widget.showing.addStatusListener(_follow);
      _follow(widget.showing.status);
    }
  }

  @override
  void dispose() {
    widget.showing.removeStatusListener(_follow);
    _presence.dispose();
    super.dispose();
  }

  void _follow(AnimationStatus status) {
    final shown = status.isForwardOrCompleted;
    if (shown == _shown) return;
    _shown = shown;
    _presence.springTo(
      shown ? 1 : 0,
      RawMotionPolicy.of(context).effects(dampingRatio: 1, stiffness: 1600),
    );
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _presence);
}
