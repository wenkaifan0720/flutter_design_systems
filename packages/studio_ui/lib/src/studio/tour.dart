/// A tour, [StudioTour]: one step at a time, a raised panel of brushed
/// metal beside a part of the screen, the rest dimmed, saying what the part
/// does. On ui_core's
/// [RawTour].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'parts/corners.dart' show studioShadowed;
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawPopoverSide;

/// One step of a [StudioTour]: the part it points at and the words on its
/// card.
///
/// ```dart
/// StudioTourStep(target: searchKey, title: 'Search', description: const Text('Find any note by its words.'))
/// ```
@immutable
class StudioTourStep {
  /// A step pointing at [target]'s widget; with no [target], a card in the
  /// middle of the screen (a welcome, a last word).
  const StudioTourStep({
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

/// A tour of a screen: the rack dims round one part at a time and a
/// raised panel of brushed metal says what it does beside it, with keys to
/// go on (the lit one), back and to skip the tour (a printed legend).
///
/// [step] says which step shows (null: no tour); the card's buttons and
/// Escape move it through [onStepChanged], which gets null as the tour ends,
/// after [onFinish] (Done on the last step) or [onSkip] (Skip or Escape).
/// Focus goes to the card's Next and stays in the card until the tour ends,
/// then returns to where it was; each step is announced by its title and
/// place. The part a step points at is scrolled into view and followed.
///
/// ```dart
/// StudioTour(steps: [StudioTourStep(target: searchKey, title: 'Search', description: const Text('Find any note.'))], step: step, onStepChanged: (s) => setState(() => step = s), child: screen)
/// ```
class StudioTour extends StatelessWidget {
  /// A tour of [steps] over [child].
  const StudioTour({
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
  final List<StudioTourStep> steps;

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
    final theme = StudioTheme.of(context);
    // The spotlight's corners: a key's, out by the room round it.
    final hole = theme.radiusKey + StudioSpacing.small;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: StudioSpacing.medium,
              margin: StudioSpacing.regular,
              maxWidth: width,
              preferredExtent: 200,
            ),
            padding: const EdgeInsets.all(StudioSpacing.small),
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
          _StudioTourCard(step: steps[tour.step], tour: tour, width: width),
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

class _StudioTourCard extends StatelessWidget {
  const _StudioTourCard({
    required this.step,
    required this.tour,
    required this.width,
  });

  final StudioTourStep step;
  final RawTourDetails tour;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final night = c.brightness == Brightness.dark;
    final words = RawWidgetsLocalizations.of(context);
    // Keyed, so the button that moved the tour on keeps the focus as Back
    // comes and Next turns to Done.
    final next = StudioButton.lit(
      Text(tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel),
      key: const ValueKey('next'),
      autofocus: true,
      onPressed: tour.next,
    );
    final back = tour.back == null
        ? null
        : StudioButton(
            Text(words.backButtonTooltip),
            key: const ValueKey('back'),
            onPressed: tour.back,
          );
    final wordsStudio = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (step.media != null) ...[
          step.media!,
          const SizedBox(height: StudioSpacing.regular),
        ],
        Text(
          tour.stepLabel,
          style: theme.textTheme.caption.copyWith(color: c.legendMuted),
        ),
        const SizedBox(height: StudioSpacing.tight),
        Text(
          step.title,
          style: theme.textTheme.title.copyWith(color: c.legend),
        ),
        if (step.description != null) ...[
          const SizedBox(height: StudioSpacing.tight),
          DefaultTextStyle.merge(
            style: theme.textTheme.body.copyWith(color: c.legendMuted),
            child: step.description!,
          ),
        ],
      ],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: DecoratedBox(
        decoration: studioShadowed(
          radii: null,
          own: BorderRadius.circular(theme.radiusPanel),
          shadows: [
            BoxShadow(
              color: c.shadow.withValues(alpha: night ? 0.55 : 0.24),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: StudioSurface(
          decoration: c.panelDecoration.copyWith(
            radius: theme.radiusPanel,
            brushed: true,
          ),
          child: Padding(
            padding: const EdgeInsets.all(StudioSpacing.regular),
            // The card is a plate: a key on it sits in a socket.
            child: StudioGroundScope(
              ground: StudioGround.plate,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      // Each step starts at its top.
                      key: ValueKey(tour.step),
                      child: wordsStudio,
                    ),
                  ),
                  const SizedBox(height: StudioSpacing.regular),
                  // Skip at the start, Back and Next at the end; one under another
                  // where a row does not fit.
                  OverflowBar(
                    alignment: tour.isLast
                        ? MainAxisAlignment.end
                        : MainAxisAlignment.spaceBetween,
                    overflowAlignment: OverflowBarAlignment.end,
                    overflowSpacing: StudioSpacing.small,
                    spacing: StudioSpacing.small,
                    children: [
                      if (!tour.isLast)
                        StudioButton.text(
                          Text(words.tourSkipButtonLabel),
                          key: const ValueKey('skip'),
                          onPressed: tour.skip,
                        ),
                      OverflowBar(
                        overflowAlignment: OverflowBarAlignment.end,
                        overflowSpacing: StudioSpacing.small,
                        spacing: StudioSpacing.small,
                        children: [?back, next],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
