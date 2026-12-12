/// A tour, [SketchTour]: one step at a time, a sheet of paper beside a part
/// of the screen, the rest dimmed, saying what the part does. On ui_core's
/// [RawTour].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'parts/menu.dart' show SketchPanel;
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawPopoverSide;

/// One step of a [SketchTour]: the part it points at and the words on its
/// card.
///
/// ```dart
/// SketchTourStep(target: searchKey, title: 'Search', description: const Text('Find any note by its words.'))
/// ```
///
/// {@category Overlays}
@immutable
class SketchTourStep {
  /// A step pointing at [target]'s widget; with no [target], a card in the
  /// middle of the screen (a welcome, a last word).
  const SketchTourStep({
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
/// sheet of paper, pencilled round, says what it does beside it, with
/// buttons to go on (the primary), back and to skip the tour (a text
/// button). The spotlight is square-cornered, as the look's parts are.
///
/// [step] says which step shows (null: no tour); the card's buttons and
/// Escape move it through [onStepChanged], which gets null as the tour ends,
/// after [onFinish] (Done on the last step) or [onSkip] (Skip or Escape).
/// Focus goes to the card's Next and stays in the card until the tour ends,
/// then returns to where it was; each step is announced by its title and
/// place. The part a step points at is scrolled into view and followed.
///
/// ```dart
/// SketchTour(steps: [SketchTourStep(target: searchKey, title: 'Search', description: const Text('Find any note.'))], step: step, onStepChanged: (s) => setState(() => step = s), child: screen)
/// ```
///
/// {@category Overlays}
class SketchTour extends StatelessWidget {
  /// A tour of [steps] over [child].
  const SketchTour({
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
  final List<SketchTourStep> steps;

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
    final theme = SketchTheme.of(context);
    // The spotlight's corners: square, as the look's parts are.
    final hole = 0.0;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: SketchSpacing.medium,
              margin: SketchSpacing.regular,
              maxWidth: width,
              preferredExtent: 200,
            ),
            padding: const EdgeInsets.all(SketchSpacing.small),
            radius: hole,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      barrierBuilder: (context, hole, radius) =>
          RawTourBarrier(hole: hole, radius: radius, color: theme.colors.scrim),
      cardBuilder: (context, tour) =>
          _SketchTourCard(step: steps[tour.step], tour: tour, width: width),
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

class _SketchTourCard extends StatelessWidget {
  const _SketchTourCard({
    required this.step,
    required this.tour,
    required this.width,
  });

  final SketchTourStep step;
  final RawTourDetails tour;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    // Keyed, so the button that moved the tour on keeps the focus as Back
    // comes and Next turns to Done.
    final next = SketchButton.primary(
      key: const ValueKey('next'),
      autofocus: true,
      onPressed: tour.next,
      child: Text(
        tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel,
      ),
    );
    final back = tour.back == null
        ? null
        : SketchButton(
            key: const ValueKey('back'),
            onPressed: tour.back,
            child: Text(words.backButtonTooltip),
          );
    final wordsSketch = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (step.media != null) ...[
          step.media!,
          const SizedBox(height: SketchSpacing.regular),
        ],
        Text(
          tour.stepLabel,
          style: theme.textTheme.bodySmall.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: SketchSpacing.tight),
        Text(step.title, style: theme.textTheme.section),
        if (step.description != null) ...[
          const SizedBox(height: SketchSpacing.tight),
          DefaultTextStyle.merge(
            style: theme.textTheme.body.copyWith(color: c.textMuted),
            child: step.description!,
          ),
        ],
      ],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: SketchPanel(
        seed: 0x746f7572,
        padding: const EdgeInsets.all(SketchSpacing.regular),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                // Each step starts at its top.
                key: ValueKey(tour.step),
                child: wordsSketch,
              ),
            ),
            const SizedBox(height: SketchSpacing.regular),
            // Skip at the start, Back and Next at the end; one under another
            // where a row does not fit.
            OverflowBar(
              alignment: tour.isLast
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              overflowSpacing: SketchSpacing.small,
              spacing: SketchSpacing.small,
              children: [
                if (!tour.isLast)
                  SketchButton.text(
                    key: const ValueKey('skip'),
                    onPressed: tour.skip,
                    child: Text(words.tourSkipButtonLabel),
                  ),
                OverflowBar(
                  overflowAlignment: OverflowBarAlignment.end,
                  overflowSpacing: SketchSpacing.small,
                  spacing: SketchSpacing.small,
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
