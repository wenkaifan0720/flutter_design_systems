/// A scrolling region with Ledger's margin rule for a scrollbar, on ui_core's
/// scroll area.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/corners.dart';
import '../../theme.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// A scrolling region (the terms of a transfer, a long note) whose scrollbar
/// is a fine rule in the margin: the light text colour 3 wide, the secondary text colour and 5
/// wide under a pointer or while dragged, fading after scrolling stops (at
/// once with reduced motion). Its pointer target is 12 across. It is a tab
/// stop the arrow keys scroll; while the keyboard is on it the double rule
/// stands round it. [child] is the scroll view, on the same [controller].
///
/// ```dart
/// LedgerScrollArea(controller: scroll, semanticLabel: 'Terms', child: SingleChildScrollView(controller: scroll, child: const Text('Terms')))
/// ```
class LedgerScrollArea extends StatelessWidget {
  /// [child] scrolling on [controller] with Ledger's rule for a scrollbar.
  const LedgerScrollArea({
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The controller [child] scrolls on; the caller's, who disposes it.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// The way it scrolls.
  final Axis axis;

  /// What a screen reader calls the region.
  final String? semanticLabel;

  /// Its look, over `components.scrollbar`.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize` and `fixedSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ScrollController>('controller', controller))
      ..add(DiagnosticsProperty<Axis>('axis', axis))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final motion = LedgerMotion.of(context).baseDuration;
    return RawScrollArea(
      controller: controller,
      axis: axis,
      semanticLabel: semanticLabel,
      thumbBuilder: (context, thumb) {
        final hot =
            thumb.states.contains(WidgetState.hovered) ||
            thumb.states.contains(WidgetState.pressed);
        final so = LedgerStyleOf([style, t.components.scrollbar], thumb.states);
        // Its thickness: the style's size across the axis, else 3 (5 hot).
        final own = hot ? _hot : _rest;
        final box = so.sized(BoxConstraints.tight(Size.square(own)));
        final across = axis == Axis.vertical ? box.maxWidth : box.maxHeight;
        return AnimatedOpacity(
          opacity: thumb.visible ? 1 : 0,
          duration: motion,
          child: Center(
            child: AnimatedContainer(
              duration: motion,
              width: axis == Axis.vertical ? across : null,
              height: axis == Axis.horizontal ? across : null,
              decoration: BoxDecoration(
                color:
                    so.backgroundColor ?? (hot ? t.textSecondary : t.textFaint),
                borderRadius: ledgerOwnRadius(
                  t,
                  so,
                  RawCorner.full,
                  BorderRadius.circular(across / 2),
                ),
                border: so.side == null
                    ? null
                    : Border.fromBorderSide(so.side!),
              ),
            ),
          ),
        );
      },
      frameBuilder: (context, states, area) {
        final focused = states.contains(WidgetState.focused);
        final so = LedgerStyleOf([style, t.components.scrollbar], states);
        final room = so.padding(Directionality.of(context));
        return DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: ledgerRadius(t, so, RawCorner.small),
            border: focused
                ? Border.all(
                    color: so.sideColor ?? t.textPrimary,
                    width: LedgerChromeMetrics.focusRing,
                  )
                : null,
          ),
          child: room == null ? area : Padding(padding: room, child: area),
        );
      },
      // The rule above is the view's one bar: the app's scroll behaviour
      // draws none of its own over it.
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: child,
      ),
    );
  }

  static const double _rest = 3;
  static const double _hot = 5;
}
