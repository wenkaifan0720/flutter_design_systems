import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../knobs.dart' show civicSpringOf;
import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../parts/menu_row.dart';
import '../../parts/paint.dart';
import '../../parts/style_slots.dart';
import '../../parts/tip_hold.dart';
import '../../theme.dart';

/// A little more about something, on a panel beside the control [builder]
/// paints: an explanation ("What counts as a visitor?"), a short form (a
/// filter of two answers). The page's surface (in dark mode the raised band)
/// floating on a hairline and the soft shadow, as an open list does, [width]
/// wide, with its [title] as a heading over [content]: ui_core's
/// [RawPopover] as a popover, Civic's painting.
///
/// A press on the control, Enter or Space opens it and the focus moves
/// into it (Tab stays inside); Escape, a press outside and Android's back
/// close it, and the focus goes back to the control. Nothing opens it on
/// hover alone. What the reader must know to finish the page stands on the
/// page, never only here.
///
/// Reads [CivicStyle]'s fill, edge, corners (or shape) and shadows of the panel,
/// foreground, padding and textStyle (the title): its `style:`, then [CivicThemeData.popoverStyle].
///
/// ```dart
/// CivicPopover(
///   title: Text('Who counts as a visitor'),
///   content: const Text('Anyone staying less than 14 days who does not live at the address.'),
///   builder: (context, anchor) => CivicLink(
///     onPressed: anchor.toggle,
///     child: const Text('Who counts as a visitor?'),
///   ),
/// )
/// ```
class CivicPopover extends StatelessWidget {
  /// A popover of [content] opened from [builder]'s control.
  const CivicPopover({
    super.key,
    required this.builder,
    required this.content,
    this.title,
    this.semanticLabel,
    this.width = 320,
    this.controller,
    this.onOpenChanged,
    this.side = RawPopoverSide.below,
    this.align = RawPopoverAlign.start,
    this.style,
  });

  /// Paints the control that opens it: call the anchor's `toggle` on its
  /// press.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// What it holds.
  final Widget content;

  /// Its heading.
  final Widget? title;

  /// What a screen reader calls it; null: [title].
  final String? semanticLabel;

  /// Its width, narrowed to the screen's less its margins.
  final double width;

  /// Opens and closes it from outside; null: its own.
  final MenuController? controller;

  /// Told when it opens (true) and closes (false).
  final ValueChanged<bool>? onOpenChanged;

  /// The side of the control it prefers; the other where there is no space.
  final RawPopoverSide side;

  /// Which edge of the control it lines up with.
  final RawPopoverAlign align;

  /// Overrides for this popover's look.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `shadows`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: civicSpringOf(context.civicTheme.motion.state).dampingRatio,
      stiffness: civicSpringOf(context.civicTheme.motion.state).stiffness,
    ),
    controller: controller,
    semanticLabel: semanticLabel ?? civicTextOf(title),
    onOpenChanged: onOpenChanged,
    placement: RawPopoverPlacement(
      side: side,
      align: align,
      gap: CivicSpacing.s8,
      preferredExtent: 200,
      matchAnchorWidth: false,
      maxWidth: width,
    ),
    // While the popover is open the control's tip stands down.
    anchorBuilder: (context, anchor) =>
        CivicTipHold(held: anchor.isOpen, child: builder(context, anchor)),
    overlayBuilder: (context, info) {
      final t = context.civicTheme;
      final text = context.civicText;
      final so = RawStyleOf([style, t.popoverStyle], const {});
      final heading = title;
      final ink = so.foregroundColor ?? t.textPrimary;
      // By night what floats stands on the raised band, and what it holds
      // takes that band for its page.
      final face = so.backgroundColor ?? (t.isDark ? t.surface : t.background);
      // Its width: an app's, else [width]; never past the room it has.
      final asked = civicAskedSize(so, Size(width, 0));
      return civicRise(
        animation: info.animation,
        fromAbove: info.side == RawPopoverSide.below,
        child: SizedBox(
          width: math.min(asked.width, info.maxSize.width),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: info.maxSize.height),
            child: civicSized(
              so,
              DecoratedBox(
                decoration: civicFloating(
                  color: face,
                  hairline: so.sideColor ?? t.floatingEdge,
                  dark: t.isDark,
                  shape: civicShape(t, so, RawCorner.small),
                  shadows: so.shadows,
                  side: so.side,
                ),
                child: CivicTheme(
                  data: t.copyWith(background: face),
                  child: SingleChildScrollView(
                    padding:
                        so.padding(Directionality.of(context)) ??
                        const EdgeInsets.all(CivicSpacing.s16),
                    child: DefaultTextStyle(
                      style: text.body.copyWith(color: ink),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: CivicSpacing.s8,
                        children: [
                          if (heading != null)
                            Semantics(
                              header: true,
                              child: civicText(
                                heading,
                                text.headingS
                                    .merge(so.textStyle)
                                    .copyWith(color: ink),
                              ),
                            ),
                          content,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DoubleProperty('width', width, defaultValue: 320))
      ..add(
        EnumProperty<RawPopoverSide>(
          'side',
          side,
          defaultValue: RawPopoverSide.below,
        ),
      )
      ..add(
        EnumProperty<RawPopoverAlign>(
          'align',
          align,
          defaultValue: RawPopoverAlign.start,
        ),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
