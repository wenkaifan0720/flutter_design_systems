/// A tour, [ExpressiveTour]: one step at a time, a menu surface beside a part of
/// the screen, the rest under the scrim, saying what the part does. On ui_core's
/// [RawTour].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../internal/tokens/scrim_tokens.g.dart';
import '../spacing.dart';
import '../theme.dart';
import 'buttons.dart';
import 'menus.dart' show ExpressivePopoverSurface;

export 'package:ui_core/ui_core.dart' show RawPopoverSide;

/// One step of a [ExpressiveTour]: the part it points at and the words on its
/// card.
///
/// ```dart
/// ExpressiveTourStep(target: searchKey, title: 'Search', description: const Text('Find any note by its words.'))
/// ```
@immutable
class ExpressiveTourStep {
  /// A step pointing at [target]'s widget; with no [target], a card in the
  /// middle of the screen (a welcome, a last word).
  const ExpressiveTourStep({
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

/// A tour of a screen: the scrim falls round one part at a time and a
/// surface beside it (a standalone menu's container, as Material's rich
/// tooltip stands) says what it does, with buttons to go on (filled), back
/// and to skip the tour (text buttons).
///
/// [step] says which step shows (null: no tour); the card's buttons and
/// Escape move it through [onStepChanged], which gets null as the tour ends,
/// after [onFinish] (Done on the last step) or [onSkip] (Skip or Escape).
/// Focus goes to the card's Next and stays in the card until the tour ends,
/// then returns to where it was; each step is announced by its title and
/// place. The part a step points at is scrolled into view and followed.
///
/// ```dart
/// ExpressiveTour(steps: [ExpressiveTourStep(target: searchKey, title: 'Search', description: const Text('Find any note.'))], step: step, onStepChanged: (s) => setState(() => step = s), child: screen)
/// ```
class ExpressiveTour extends StatelessWidget {
  /// A tour of [steps] over [child].
  const ExpressiveTour({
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
  final List<ExpressiveTourStep> steps;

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
    final theme = context.expressiveTheme;
    // The spotlight's corners: the medium step, out by the room round it.
    final hole = 12.0 + ExpressiveSpacing.s8;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: ExpressiveSpacing.s8,
              margin: ExpressiveSpacing.s16,
              maxWidth: width,
              preferredExtent: 200,
            ),
            padding: const EdgeInsets.all(ExpressiveSpacing.s8),
            radius: hole,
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
        color: theme.colors
            .role(ExpressiveScrimTokens.containerColor)
            .withValues(alpha: ExpressiveScrimTokens.containerOpacity),
      ),
      cardBuilder: (context, tour) =>
          _ExpressiveTourCard(step: steps[tour.step], tour: tour, width: width),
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

class _ExpressiveTourCard extends StatelessWidget {
  const _ExpressiveTourCard({
    required this.step,
    required this.tour,
    required this.width,
  });

  final ExpressiveTourStep step;
  final RawTourDetails tour;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final colors = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    // Keyed, so the button that moved the tour on keeps the focus as Back
    // comes and Next turns to Done.
    final next = ExpressiveFilledButton(
      key: const ValueKey('next'),
      autofocus: true,
      onPressed: tour.next,
      child: Text(
        tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel,
      ),
    );
    final back = tour.back == null
        ? null
        : ExpressiveTextButton(
            key: const ValueKey('back'),
            onPressed: tour.back,
            child: Text(words.backButtonTooltip),
          );
    final wordsExpressive = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (step.media != null) ...[
          step.media!,
          const SizedBox(height: ExpressiveSpacing.s16),
        ],
        Text(
          tour.stepLabel,
          style: theme.type.labelMedium.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: ExpressiveSpacing.s4),
        Text(
          step.title,
          style: theme.type.titleMedium.copyWith(color: colors.onSurface),
        ),
        if (step.description != null) ...[
          const SizedBox(height: ExpressiveSpacing.s4),
          DefaultTextStyle.merge(
            style: theme.type.bodyMedium.copyWith(
              color: colors.onSurfaceVariant,
            ),
            child: step.description!,
          ),
        ],
      ],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: ExpressivePopoverSurface(
        padding: const EdgeInsets.all(ExpressiveSpacing.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                // Each step starts at its top.
                key: ValueKey(tour.step),
                child: wordsExpressive,
              ),
            ),
            const SizedBox(height: ExpressiveSpacing.s16),
            // Skip at the start, Back and Next at the end; one under another
            // where a row does not fit.
            OverflowBar(
              alignment: tour.isLast
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              overflowSpacing: ExpressiveSpacing.s8,
              spacing: ExpressiveSpacing.s8,
              children: [
                if (!tour.isLast)
                  ExpressiveTextButton(
                    key: const ValueKey('skip'),
                    onPressed: tour.skip,
                    child: Text(words.tourSkipButtonLabel),
                  ),
                OverflowBar(
                  overflowAlignment: OverflowBarAlignment.end,
                  overflowSpacing: ExpressiveSpacing.s8,
                  spacing: ExpressiveSpacing.s8,
                  children: [?back, next],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
