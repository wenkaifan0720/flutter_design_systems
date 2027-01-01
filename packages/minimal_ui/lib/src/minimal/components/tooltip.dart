/// A short text that explains a control.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/styled.dart';
import '../theme.dart';

/// A short text that shows while the mouse rests on [child], such as the name
/// of an icon button. It also shows on a long press and with the keyboard's
/// focus.
///
/// Don't put anything in it that can't be found elsewhere.
///
/// ```dart
/// MinimalTooltip(message: 'Archive', child: MinimalIconButton(Icon(LucideIcons.archive), semanticLabel: 'Archive', onPressed: archive))
/// ```
class MinimalTooltip extends StatelessWidget {
  /// Shows [message] for [child].
  const MinimalTooltip({
    super.key,
    required this.message,
    required this.child,
    this.style,
    this.waitDuration = const Duration(milliseconds: 500),
  });

  /// The text. With an empty one there is no tooltip.
  final String message;

  /// What it explains.
  final Widget child;

  /// Its style, over [MinimalComponentThemes.tooltip].
  ///
  /// Doesn't use `iconSize`, `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  /// How long the mouse rests on [child] before it shows.
  final Duration waitDuration;

  /// The gap between [child] and the tooltip.
  static const double gap = 6;

  /// Where it stands: below [child], or above it when there is no room.
  static const RawPopoverPlacement placement = RawPopoverPlacement(
    side: RawPopoverSide.below,
    align: RawPopoverAlign.center,
    gap: gap,
    preferredExtent: 48,
    matchAnchorWidth: false,
  );

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.tooltip], const {});
    if (message.isEmpty) return child;
    final spring = RawMotionPolicy.of(context)
        .effects(dampingRatio: 1, stiffness: 1600);
    // The tip comes and goes on its own spring. RawTooltip's animation says
    // only whether it shows: at once when it shows, and while it hides, as
    // long as the spring takes to close from open, so the tip stays until
    // it has faded.
    final closing = _settleTime(spring);
    return RawTooltipSemantics(
      child: RawTooltipPlacement(
        placement: placement,
        builder: (context, positionDelegate) => RawTooltip(
          semanticsTooltip: message,
          hoverDelay: waitDuration,
          animationStyle: AnimationStyle(
            duration: Duration.zero,
            reverseDuration: closing,
          ),
          positionDelegate: positionDelegate,
          ignorePointer: true,
          tooltipBuilder: (context, shown) => RawTooltipContent(
            animation: shown,
            child: ExcludeSemantics(
              child: _TipPresence(
                shown: shown,
                spring: spring,
                builder: (context, presence) => _tip(context, so, presence),
              ),
            ),
          ),
          child: RawTooltipFocusTrigger(child: child),
        ),
      ),
    );
  }

  Widget _tip(BuildContext context, RawStyleOf so, Animation<double> presence) {
    final t = context.minimalTheme;
    return AnimatedBuilder(
      animation: presence,
      builder: (context, child) =>
          Opacity(opacity: presence.value.clamp(0.0, 1.0), child: child),
      // At most 280 wide, or as a style's `minimumSize`, `fixedSize` and
      // `maximumSize` hold the tip.
      child: ConstrainedBox(
        constraints: so.boxConstraints(const BoxConstraints(maxWidth: 280)),
        child: Container(
          padding:
              so.paddingIn(context) ??
              const EdgeInsets.symmetric(
                horizontal: MinimalSpacing.s8,
                vertical: MinimalSpacing.s4,
              ),
          decoration: minimalFrame(
            so.outline(t, RawCorner.small),
            fill: so.backgroundColor ?? t.surfaceInverse,
            side: so.borderSide(null, t.borderWidth),
            shadows: so.lift(t, null),
          ),
          // The overlay may sit above any text style of the app's: the
          // words carry their whole style with them.
          child: DefaultTextStyle(
            style: so.text(t.caption, so.foregroundColor ?? t.textInverse),
            child: Text(message),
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
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'waitDuration',
          waitDuration,
          defaultValue: const Duration(milliseconds: 500),
        ),
      );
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
