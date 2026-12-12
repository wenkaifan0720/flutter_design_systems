/// A tour, [RetroDesktopTour]: one step at a time, a raised panel beside a part
/// of the desktop, the rest dimmed, saying what the part does. On ui_core's
/// [RawTour].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'acts.dart';
import 'parts/common.dart' show retroDesktopPanel;
import 'theme.dart';
import 'tokens.dart' show RetroDesktopSpacing;

export 'package:ui_core/ui_core.dart' show RawPopoverSide;

/// One step of a [RetroDesktopTour]: the part it points at and the words on its
/// card.
///
/// ```dart
/// RetroDesktopTourStep(target: searchKey, title: 'Search', description: const Text('Find any note by its words.'))
/// ```
@immutable
class RetroDesktopTourStep {
  /// A step pointing at [target]'s widget; with no [target], a card in the
  /// middle of the screen (a welcome, a last word).
  const RetroDesktopTourStep({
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

/// A tour of a screen: the desktop dims round one part at a time and a
/// raised panel says what it does beside it, with buttons to go on (the
/// default button, ringed, as an alert's), back and to skip the tour.
///
/// [step] says which step shows (null: no tour); the card's buttons and
/// Escape move it through [onStepChanged], which gets null as the tour ends,
/// after [onFinish] (Done on the last step) or [onSkip] (Skip or Escape).
/// Focus goes to the card's Next and stays in the card until the tour ends,
/// then returns to where it was; each step is announced by its title and
/// place. The part a step points at is scrolled into view and followed.
///
/// ```dart
/// RetroDesktopTour(steps: [RetroDesktopTourStep(target: searchKey, title: 'Search', description: const Text('Find any note.'))], step: step, onStepChanged: (s) => setState(() => step = s), child: screen)
/// ```
class RetroDesktopTour extends StatelessWidget {
  /// A tour of [steps] over [child].
  const RetroDesktopTour({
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
  final List<RetroDesktopTourStep> steps;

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
    // The spotlight's corners: square, as the desktop's windows are.
    final hole = 0.0;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: RetroDesktopSpacing.s12,
              margin: RetroDesktopSpacing.s12,
              maxWidth: width,
              preferredExtent: 200,
            ),
            padding: const EdgeInsets.all(RetroDesktopSpacing.s4),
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
        color: const Color(0x73000000),
      ),
      cardBuilder: (context, tour) => _RetroDesktopTourCard(
        step: steps[tour.step],
        tour: tour,
        width: width,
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

class _RetroDesktopTourCard extends StatelessWidget {
  const _RetroDesktopTourCard({
    required this.step,
    required this.tour,
    required this.width,
  });

  final RetroDesktopTourStep step;
  final RawTourDetails tour;
  final double width;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final words = RawWidgetsLocalizations.of(context);
    // Keyed, so the button that moved the tour on keeps the focus as Back
    // comes and Next turns to Done.
    final next = RetroDesktopButton(
      Text(tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel),
      key: const ValueKey('next'),
      isDefaultAction: true,
      autofocus: true,
      onPressed: tour.next,
    );
    final back = tour.back == null
        ? null
        : RetroDesktopButton(
            Text(words.backButtonTooltip),
            key: const ValueKey('back'),
            onPressed: tour.back,
          );
    final wordsRetroDesktop = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (step.media != null) ...[
          step.media!,
          const SizedBox(height: RetroDesktopSpacing.s12),
        ],
        Text(
          tour.stepLabel,
          style: t.textTheme.meta.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: RetroDesktopSpacing.s4),
        Text(step.title, style: t.textTheme.head),
        if (step.description != null) ...[
          const SizedBox(height: RetroDesktopSpacing.s4),
          DefaultTextStyle.merge(
            style: t.textTheme.body,
            child: step.description!,
          ),
        ],
      ],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: retroDesktopPanel(
        context,
        padding: const EdgeInsets.all(RetroDesktopSpacing.s12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                // Each step starts at its top.
                key: ValueKey(tour.step),
                child: wordsRetroDesktop,
              ),
            ),
            const SizedBox(height: RetroDesktopSpacing.s12),
            // Skip at the start, Back and Next at the end; one under another
            // where a row does not fit.
            OverflowBar(
              alignment: tour.isLast
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              overflowSpacing: RetroDesktopSpacing.s8,
              spacing: RetroDesktopSpacing.s8,
              children: [
                if (!tour.isLast)
                  RetroDesktopButton.text(
                    Text(words.tourSkipButtonLabel),
                    key: const ValueKey('skip'),
                    onPressed: tour.skip,
                  ),
                OverflowBar(
                  overflowAlignment: OverflowBarAlignment.end,
                  overflowSpacing: RetroDesktopSpacing.s8,
                  spacing: RetroDesktopSpacing.s8,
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
