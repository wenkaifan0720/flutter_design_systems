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
import '../button/button.dart';
import '../link/link.dart';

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

// ---------------------------------------------------------------------------
// Tour
// ---------------------------------------------------------------------------

/// One step of a [CivicTour]: the part it points at and what its card says.
@immutable
class CivicTourStep {
  /// A step pointing at [target]; with none its card stands in the middle of
  /// the screen (a welcome, a last word).
  const CivicTourStep({
    this.target,
    required this.title,
    required this.body,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the part the step points at; null: no part.
  final GlobalKey? target;

  /// What the step is about: its card's title, and the name a screen reader
  /// hears with the step's place ("Search, Step 1 of 3").
  final String title;

  /// What the card says.
  final String body;

  /// A picture over the title; null: none.
  final Widget? media;

  /// The side of the target the card stands on; it flips to the other side
  /// when that one lacks room.
  final RawPopoverSide side;

  /// Whether the target takes pointers through the spotlight.
  final bool targetInteractive;
}

/// A tour: walks a person through a screen a step at a time, each part it points at lifted out of the dim
/// in a spotlight with a panel's corners, and the popover's floating panel
/// beside it with the step's place, its title and words, and Skip as a link,
/// Back as a secondary button and Next as the button.
///
/// [step] is the step shown, null for none: the page holds it, as a tab
/// bar's index. Next moves on and finishes on the last step ([onFinish]),
/// Back returns a step, Skip or Escape ends the tour early ([onSkip]); each
/// calls [onStepChanged] with the step to show, null when it ends. The
/// target is scrolled into view and followed through scrolls and resizes;
/// the card stands beside it on [CivicTourStep.side], flipping when that
/// side lacks room, mirrored right to left. Focus moves into the card on
/// Next, Tab stays inside it, and returns to where it was when the tour
/// ends; each step is announced with its title and its place, and the
/// screen behind is hidden from a screen reader.
///
/// ```dart
/// CivicTour(steps: [CivicTourStep(target: searchKey, title: 'Search', body: 'Find any task by its words.')], step: step, onStepChanged: (s) => setState(() => step = s), child: page)
/// ```
class CivicTour extends StatelessWidget {
  /// A tour of [child] through [steps], at [step].
  const CivicTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
  });

  /// The steps, in order.
  final List<CivicTourStep> steps;

  /// The step shown; null: no tour.
  final int? step;

  /// Called with the step to show next; null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when Done ends the tour on its last step.
  final VoidCallback? onFinish;

  /// Called when Skip or Escape ends the tour early.
  final VoidCallback? onSkip;

  /// The screen the tour walks.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: CivicSpacing.s8,
              margin: CivicSpacing.s8,
            ),
            padding: const EdgeInsets.all(CivicSpacing.s8),
            radius: t.shapeScheme.corners.small,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      barrierBuilder: (context, hole, radius) => RawTourBarrier(
        hole: hole,
        radius: radius,
        // The dialog's scrim: by night black and deeper.
        color: t.isDark
            ? const Color(0xFF000000).withValues(alpha: 0.85)
            : const Color(0xFF0C1116).withValues(alpha: 0.6),
      ),
      cardBuilder: (context, tour) =>
          _TourCard(step: steps[tour.step], tour: tour),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<CivicTourStep>('steps', steps))
      ..add(IntProperty('step', step, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onStepChanged',
          onStepChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onFinish', onFinish))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onSkip', onSkip));
  }
}

// The widest a tour's card stands.
const double _tourWidth = 320;

// A step's card: the popover's floating panel (the page's surface, by night
// the raised band, on a hairline and the soft shadow) holding the step's
// place, its title and words, and its controls.
class _TourCard extends StatelessWidget {
  const _TourCard({required this.step, required this.tour});

  final CivicTourStep step;
  final RawTourDetails tour;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final words = RawWidgetsLocalizations.of(context);
    final so = RawStyleOf([t.popoverStyle], const {});
    // By night what floats stands on the raised band.
    final face = t.isDark ? t.surface : t.background;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // In a short window the words scroll, the buttons stay in view.
        Flexible(
          child: SingleChildScrollView(
            // Each step starts at its top.
            key: ValueKey(tour.step),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tour.stepLabel,
                  style: text.caption.copyWith(color: t.textSecondary),
                ),
                const SizedBox(height: CivicSpacing.s4),
                if (step.media case final media?) ...[
                  media,
                  const SizedBox(height: CivicSpacing.s8),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    step.title,
                    style: text.headingS.copyWith(color: t.textPrimary),
                  ),
                ),
                const SizedBox(height: CivicSpacing.s4),
                Text(
                  step.body,
                  style: text.body.copyWith(color: t.textPrimary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: CivicSpacing.s16),
        // Skip (not on the last step), Back (from the second), and Next or
        // Done, which takes the first focus. Keyed, so the focus stays on
        // Next as Back appears before it.
        Wrap(
          // On a phone Next spans the card, and Skip stands over its middle.
          alignment: MediaQuery.sizeOf(context).width < CivicLayout.medium
              ? WrapAlignment.center
              : WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: CivicSpacing.s8,
          runSpacing: CivicSpacing.s8,
          children: [
            if (!tour.isLast)
              // Its words in the middle of its target, a link's own stand at
              // the start.
              RawTapTargetPadding(
                key: const ValueKey('skip'),
                minSize: civicTapTarget(
                  context,
                  RawStyleOf([t.linkStyle], const {}),
                ),
                child: RawTapTargetScope(
                  targets: const RawTapTargets(
                    touch: Size.zero,
                    pointer: Size.zero,
                  ),
                  child: CivicLink(
                    onPressed: tour.skip,
                    style: const CivicStyle(tapTargetSize: Size.zero),
                    child: Text(words.tourSkipButtonLabel),
                  ),
                ),
              ),
            if (tour.back case final back?)
              CivicButton.secondary(
                key: const ValueKey('back'),
                onPressed: back,
                child: Text(words.backButtonTooltip),
              ),
            CivicButton(
              key: const ValueKey('next'),
              autofocus: true,
              onPressed: tour.next,
              child: Text(
                tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel,
              ),
            ),
          ],
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth < _tourWidth ? box.maxWidth : _tourWidth;
        return SizedBox(
          width: width,
          child: DecoratedBox(
            decoration: civicFloating(
              color: face,
              hairline: t.floatingEdge,
              dark: t.isDark,
              shape: civicShape(t, so, RawCorner.small),
            ),
            child: CivicTheme(
              data: t.copyWith(background: face),
              child: Padding(
                padding: const EdgeInsets.all(CivicSpacing.s16),
                child: DefaultTextStyle(
                  style: text.body.copyWith(color: t.textPrimary),
                  child: content,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
