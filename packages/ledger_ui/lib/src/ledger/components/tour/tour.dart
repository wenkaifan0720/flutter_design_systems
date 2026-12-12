/// A tour, [LedgerTour]: one step at a time, a slip of paper beside a part
/// of the page, the rest dimmed, saying what the part does. On ui_core's
/// [RawTour].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/styled.dart';
import '../../style.dart';
import '../../theme.dart';
import '../button/button.dart';

export 'package:ui_core/ui_core.dart' show RawPopoverSide;

/// One step of a [LedgerTour]: the part it points at and the words on its
/// card.
///
/// ```dart
/// LedgerTourStep(target: searchKey, title: 'Search', description: const Text('Find any note by its words.'))
/// ```
@immutable
class LedgerTourStep {
  /// A step pointing at [target]'s widget; with no [target], a card in the
  /// middle of the screen (a welcome, a last word).
  const LedgerTourStep({
    this.target,
    required this.title,
    this.description,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget the step points at.
  final GlobalKey? target;

  /// What the step is about, in a few words; a screen reader hears it with
  /// the step's place ("Search, Step 1 of 3").
  final String title;

  /// What to know about it.
  final Widget? description;

  /// A picture over the words.
  final Widget? media;

  /// The side of the target the card takes where there is room; it takes
  /// the other where there is not.
  final RawPopoverSide side;

  /// Whether the target takes presses through the dim, to be tried while
  /// the step shows.
  final bool targetInteractive;
}

/// A tour of a screen: the page dims round one part at a time and a
/// slip of paper, ruled round, says what it does beside it, with buttons to
/// go on (the filled one), back and to skip the tour (a text button).
///
/// [step] says which step shows (null: no tour); the card's buttons and
/// Escape move it through [onStepChanged], which gets null as the tour ends,
/// after [onFinish] (Done on the last step) or [onSkip] (Skip or Escape).
/// Focus goes to the card's Next and stays in the card until the tour ends,
/// then returns to where it was; each step is announced by its title and
/// place. The part a step points at is scrolled into view and followed.
///
/// ```dart
/// LedgerTour(steps: [LedgerTourStep(target: searchKey, title: 'Search', description: const Text('Find any note.'))], step: step, onStepChanged: (s) => setState(() => step = s), child: screen)
/// ```
class LedgerTour extends StatelessWidget {
  /// A tour of [steps] over [child].
  const LedgerTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    this.onFinish,
    this.onSkip,
    this.width = 320,
    required this.child,
  });

  /// The steps, in order.
  final List<LedgerTourStep> steps;

  /// The step showing; null when no tour shows.
  final int? step;

  /// Called with the step to show next, or null as the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when Done on the last step ends the tour.
  final VoidCallback? onFinish;

  /// Called when Skip or Escape ends the tour.
  final VoidCallback? onSkip;

  /// The card's widest; it narrows on a narrow screen.
  final double width;

  /// The screen the tour is of.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    // The spotlight's corners: the slip's own, out by the room round it.
    final hole = LedgerSpacing.s6;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: LedgerSpacing.s8,
              margin: LedgerSpacing.s12,
              maxWidth: width,
              preferredExtent: 200,
            ),
            padding: const EdgeInsets.all(LedgerSpacing.s6),
            radius: hole,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      barrierBuilder: (context, hole, radius) =>
          RawTourBarrier(hole: hole, radius: radius, color: t.overlay),
      cardBuilder: (context, tour) =>
          _LedgerTourCard(step: steps[tour.step], tour: tour, width: width),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('steps', steps.length))
      ..add(IntProperty('step', step, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onStepChanged',
          onStepChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onFinish', onFinish))
      ..add(ObjectFlagProperty<VoidCallback>.has('onSkip', onSkip))
      ..add(DoubleProperty('width', width, defaultValue: 320));
  }
}

class _LedgerTourCard extends StatelessWidget {
  const _LedgerTourCard({
    required this.step,
    required this.tour,
    required this.width,
  });

  final LedgerTourStep step;
  final RawTourDetails tour;
  final double width;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([t.components.popover], const {});
    final words = RawWidgetsLocalizations.of(context);
    // Keyed, so the button that moved the tour on keeps the focus as Back
    // comes and Next turns to Done.
    final next = LedgerButton.filled(
      Text(tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel),
      key: const ValueKey('next'),
      autofocus: true,
      onPressed: tour.next,
    );
    final back = tour.back == null
        ? null
        : LedgerButton(
            Text(words.backButtonTooltip),
            key: const ValueKey('back'),
            onPressed: tour.back,
          );
    final wordsLedger = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (step.media != null) ...[
          step.media!,
          const SizedBox(height: LedgerSpacing.s16),
        ],
        Text(tour.stepLabel, style: t.meta.copyWith(color: t.textSecondary)),
        const SizedBox(height: LedgerSpacing.s4),
        Text(step.title, style: t.title),
        if (step.description != null) ...[
          const SizedBox(height: LedgerSpacing.s4),
          DefaultTextStyle.merge(
            style: t.body.copyWith(color: t.textSecondary),
            child: step.description!,
          ),
        ],
      ],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: DecoratedBox(
        decoration: so.paper(
          BoxDecoration(
            color: t.surface,
            borderRadius: ledgerRadius(t, so, RawCorner.small),
            border: Border.all(color: t.border),
            boxShadow: t.menuShadow,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(LedgerSpacing.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  // Each step starts at its top.
                  key: ValueKey(tour.step),
                  child: wordsLedger,
                ),
              ),
              const SizedBox(height: LedgerSpacing.s16),
              // Skip at the start, Back and Next at the end; one under another
              // where a row does not fit.
              OverflowBar(
                alignment: tour.isLast
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.spaceBetween,
                overflowAlignment: OverflowBarAlignment.end,
                overflowSpacing: LedgerSpacing.s8,
                spacing: LedgerSpacing.s8,
                children: [
                  if (!tour.isLast)
                    LedgerButton.text(
                      Text(words.tourSkipButtonLabel),
                      key: const ValueKey('skip'),
                      onPressed: tour.skip,
                    ),
                  OverflowBar(
                    overflowAlignment: OverflowBarAlignment.end,
                    overflowSpacing: LedgerSpacing.s8,
                    spacing: LedgerSpacing.s8,
                    children: [?back, next],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
