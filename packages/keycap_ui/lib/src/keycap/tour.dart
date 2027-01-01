/// A tour of a page, step by step.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cap.dart';
import 'select.dart' show KeycapMenuPanel, KeycapMenuReveal, keycapListCloses;
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawPopoverSide;

/// A step of a [KeycapTour].
///
/// ```dart
/// KeycapTourStep(target: searchKey, title: 'Search', description: const Text('Find any note by its words.'))
/// ```
@immutable
class KeycapTourStep {
  /// A step that points at [target], or is in the middle of the screen without
  /// one, such as a welcome.
  const KeycapTourStep({
    this.target,
    required this.title,
    this.description,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget the step points at.
  final GlobalKey? target;

  /// The title. A screen reader reads it with the number of the step.
  final String title;

  /// A text or any other widget below the title.
  final Widget? description;

  /// A picture above the title.
  final Widget? media;

  /// The side of the target where the step is; the opposite one when there is
  /// no space.
  final RawPopoverSide side;

  /// Whether the target can be pressed while the step shows.
  final bool targetInteractive;
}

/// A tour of a page: a small panel beside one widget after the other, while the
/// rest of the page is darker.
///
/// [step] says which step shows. The buttons for the next and the previous
/// step, Skip and Escape call [onStepChanged], where you change it. The page
/// scrolls to the target by itself.
///
/// ```dart
/// KeycapTour(steps: [KeycapTourStep(target: searchKey, title: 'Search', description: const Text('Find any note.'))], step: step, onStepChanged: (s) => setState(() => step = s), child: screen)
/// ```
class KeycapTour extends StatelessWidget {
  /// A tour of [steps] over [child].
  const KeycapTour({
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
  final List<KeycapTourStep> steps;

  /// The index of the step that shows; null shows no tour.
  final int? step;

  /// Called with the index of the step to show, or with null when the tour
  /// ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when the tour ends with "Done" on the last step.
  final VoidCallback? onFinish;

  /// Called when the tour ends with "Skip" or Escape.
  final VoidCallback? onSkip;

  /// The largest width of a step.
  final double width;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    // The spotlight's corners: a key's, out by the room round it.
    final hole = theme.radius(RawCorner.small) + KeycapSpacing.small;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: KeycapSpacing.medium,
              margin: KeycapSpacing.pageMargin(MediaQuery.widthOf(context)),
              maxWidth: width,
              preferredExtent: 200,
            ),
            padding: const EdgeInsets.all(KeycapSpacing.small),
            radius: hole,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: RawMotion.spring(
        dampingRatio: KeycapTheme.of(context).motion.panelSpring.dampingRatio,
        stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
      ),
      closeMotion: keycapListCloses(context),
      barrierBuilder: (context, hole, radius) =>
          RawTourBarrier(hole: hole, radius: radius, color: theme.colors.scrim),
      cardBuilder: (context, tour) => KeycapMenuReveal(
        animation: tour.animation,
        below: tour.side != RawPopoverSide.above,
        child: _KeycapTourCard(
          step: steps[tour.step],
          tour: tour,
          width: width,
        ),
      ),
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

class _KeycapTourCard extends StatelessWidget {
  const _KeycapTourCard({
    required this.step,
    required this.tour,
    required this.width,
  });

  final KeycapTourStep step;
  final RawTourDetails tour;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    // Keyed, so the button that moved the tour on keeps the focus as Back
    // comes and Next turns to Done.
    final next = KeycapButton.accent(
      key: const ValueKey('next'),
      autofocus: true,
      onPressed: tour.next,
      child: Text(
        tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel,
      ),
    );
    final back = tour.back == null
        ? null
        : KeycapButton.modifier(
            key: const ValueKey('back'),
            onPressed: tour.back,
            child: Text(words.backButtonTooltip),
          );
    final wordsKeycap = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (step.media != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(
              math.max(
                0,
                KeycapMenuPanel.radiusOf(theme) - KeycapSpacing.small,
              ),
            ),
            child: step.media!,
          ),
          const SizedBox(height: KeycapSpacing.regular),
        ],
        Text(
          tour.stepLabel,
          style: theme.textTheme.secondary.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: KeycapSpacing.tight),
        Text(step.title, style: theme.textTheme.heading),
        if (step.description != null) ...[
          const SizedBox(height: KeycapSpacing.tight),
          DefaultTextStyle.merge(
            style: theme.textTheme.body.copyWith(color: c.textMuted),
            child: step.description!,
          ),
        ],
      ],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: KeycapPanel(
        child: Padding(
          padding: const EdgeInsets.all(KeycapSpacing.regular),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  // Each step starts at its top.
                  key: ValueKey(tour.step),
                  child: wordsKeycap,
                ),
              ),
              const SizedBox(height: KeycapSpacing.regular),
              // Skip at the start, Back and Next at the end; one under another
              // where a row does not fit.
              KeycapKeyLine(
                keys: [back, next],
                child: OverflowBar(
                  alignment: tour.isLast
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.spaceBetween,
                  overflowAlignment: OverflowBarAlignment.end,
                  overflowSpacing: KeycapSpacing.small,
                  spacing: KeycapSpacing.small,
                  children: [
                    if (!tour.isLast)
                      KeycapButton.text(
                        key: const ValueKey('skip'),
                        onPressed: tour.skip,
                        child: Text(words.tourSkipButtonLabel),
                      ),
                    OverflowBar(
                      overflowAlignment: OverflowBarAlignment.end,
                      overflowSpacing: KeycapSpacing.small,
                      spacing: KeycapSpacing.small,
                      children: [?back, next],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
