/// What a Minimal press draws over its control: the overlay under a press,
/// the focus ring, the dimming while it is disabled.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import 'kit_paint.dart';
import 'menu_keys.dart';
import 'pointer_tint.dart';
import 'styled.dart';
import '../theme.dart';

/// [child] wearing a Minimal press's feedback for its state: dimmed while it
/// is not [enabled], tinted while the pointer is over it (its [states] say
/// hovered), overlaid in its press colour while [pressed], ringed while
/// [focused] (unless the row it stands in paints the keyboard's place). Over
/// its own box, or with [outset] over that box grown by the outset.
///
/// `MinimalPressable` draws it; so does a radio standing on Flutter's
/// `RawRadio`, so both look and move alike.
class MinimalPressFeedback extends StatelessWidget {
  /// The feedback for a press in [states].
  const MinimalPressFeedback({
    super.key,
    required this.states,
    required this.enabled,
    required this.pressed,
    required this.focused,
    required this.child,
    this.radius,
    this.shape,
    this.style,
    this.focusInside,
    this.backgroundColor,
    this.foregroundColor,
    this.outset,
    this.invalid = false,
  });

  /// The press's states, for the style's shape and overlay.
  final Set<WidgetState> states;

  /// False dims it.
  final bool enabled;

  /// True overlays it.
  final bool pressed;

  /// True rings it.
  final bool focused;

  /// The surface.
  final Widget child;

  /// See `MinimalPressable.radius`.
  final double? radius;

  /// See `MinimalPressable.shape`.
  final OutlinedBorder? shape;

  /// See `MinimalPressable.style`.
  /// It reads `shape`, `borderRadius` and `corners`.
  /// `side` doesn't apply: the feedback draws no border of its own (its ring is
  /// the theme's focus ring); the part it wraps draws the border.
  /// It also reads `overlay`.
  final MinimalStyle? style;

  /// See `MinimalPressable.focusInside`.
  final bool? focusInside;

  /// See `MinimalPressable.backgroundColor`.
  final Color? backgroundColor;

  /// See `MinimalPressable.foregroundColor`.
  final Color? foregroundColor;

  /// See `MinimalPressable.outset`.
  final EdgeInsetsGeometry? outset;

  /// See `MinimalPressable.invalid`: the ring in the destructive colour.
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    // A style's outline (its `shape`, `borderRadius` or `corners`) wins
    // over [shape] and [radius].
    final so = RawStyleOf([style], states);
    final shape =
        so.shape != null || so.borderRadius != null || so.corners != null
        ? so.outline(t, RawCorner.small)
        : this.shape ??
              (radius == null
                  ? t.shapes.small
                  : RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(radius!),
                    ));
    final inside = focusInside ?? radius == 0;
    // The ring, unless the row it presses paints the keyboard's place (an
    // open menu's item, on the muted fill).
    final ringed = focused && enabled && !MinimalPaintsFocus.of(context);
    // The look's overlay: the press colour at 8% while pressed, over
    // shadcn's hover tint while the pointer is on it (the accent fill under
    // a bare part, a filled one at 90%); an app's overlay may say otherwise.
    // A row that paints the pointer's place itself (an open menu's item, in
    // the muted fill) takes no tint over that.
    final hovered =
        enabled &&
        states.contains(WidgetState.hovered) &&
        !MinimalStillUnderPointer.of(context) &&
        !MinimalPaintsFocus.of(context);
    final wash =
        so.overlayColor?.resolve(states) ??
        minimalPressColor(
          t,
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
        ).withValues(
          alpha:
              (hovered ? minimalHoverShare(t, backgroundColor) : 0.0) +
              (enabled && pressed ? 0.08 : 0.0),
        );
    return AnimatedOpacity(
      opacity: enabled ? 1 : t.disabledOpacity,
      duration: MinimalMotion.of(context).fast,
      child: _reach(
        context,
        // Outside the edge the ring stands past a gap of the ground, so it
        // reads on a face filled in its own ink.
        inside
            ? minimalFrame(
                shape,
                fill: wash,
                side: ringed
                    ? minimalLineSide(
                        invalid ? t.destructive : t.ring,
                        t.focusWidth,
                      ).copyWith(strokeAlign: BorderSide.strokeAlignInside)
                    : BorderSide.none,
              )
            : minimalRingFrame(
                shape,
                overlayColor: wash,
                ring: ringed ? (invalid ? t.destructive : t.ring) : null,
                gapColor: minimalBackgroundColor(context),
                width: t.focusWidth,
              ),
      ),
    );
  }

  /// [child] wearing [feedback] (the overlay and the ring): over its own box,
  /// or with [outset] over that box grown by the outset, the child laid out
  /// as it would be without it.
  Widget _reach(BuildContext context, Decoration feedback) {
    final outset = this.outset?.resolve(Directionality.of(context));
    if (outset == null || outset == EdgeInsets.zero) {
      return AnimatedContainer(
        duration: MinimalMotion.of(context).fast,
        curve: MinimalMotion.of(context).curve,
        foregroundDecoration: feedback,
        child: child,
      );
    }
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned(
          left: -outset.left,
          top: -outset.top,
          right: -outset.right,
          bottom: -outset.bottom,
          child: IgnorePointer(
            child: AnimatedContainer(
              duration: context.minimalStill
                  ? Duration.zero
                  : MinimalMotion.of(context).fast,
              curve: MinimalMotion.of(context).curve,
              foregroundDecoration: feedback,
            ),
          ),
        ),
      ],
    );
  }
}
