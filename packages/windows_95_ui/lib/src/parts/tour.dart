import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'title_bar.dart';

/// A step of a [Win95Tour].
///
/// {@category Windows}
@immutable
class Win95TourStep {
  /// Creates a step that shows [target], or nothing but its text.
  const Win95TourStep({
    this.target,
    required this.title,
    this.body,
    this.semanticLabel,
    this.targetInteractive = false,
  });

  /// The key of the widget that the step is about.
  final GlobalKey? target;

  /// What the step is about, in the title of its window.
  final Widget title;

  /// What there is to know about it.
  final Widget? body;

  /// What a screen reader calls the step.
  final String? semanticLabel;

  /// Whether the user can press [target] during the step.
  final bool targetInteractive;
}

/// A tour of a screen: a small window for each step, and a ring round what it
/// is about.
///
/// ```dart
/// Win95Tour(
///   steps: [
///     Win95TourStep(
///       target: search,
///       title: const Text('Search'),
///       body: const Text('Finds tasks by any word in them.'),
///     ),
///   ],
///   step: step,
///   onStepChanged: (value) => setState(() => step = value),
///   child: page,
/// )
/// ```
///
/// {@category Windows}
class Win95Tour extends StatelessWidget {
  /// Creates a tour over [child].
  const Win95Tour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    this.onFinish,
    this.onSkip,
    this.width = 260,
    this.style,
    required this.child,
  });

  /// The steps, in order.
  final List<Win95TourStep> steps;

  /// The step that shows, or null while there is no tour.
  final int? step;

  /// Called with the next step, or with null at the end.
  final ValueChanged<int?> onStepChanged;

  /// Called when the user has seen the last step.
  final VoidCallback? onFinish;

  /// Called when the user closes the window before the last step.
  final VoidCallback? onSkip;

  /// The width of a step's window.
  final double width;

  /// How the tour differs from the theme's [Win95ThemeData.tourStyle].
  final Win95Style? style;

  /// The screen.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final layers = [style, theme.tourStyle];
    final times = win95TimesOf(context, theme.textTheme.body);
    return RawTour(
      steps: [
        for (final step in steps)
          RawTourStep(
            target: step.target,
            semanticLabel: step.semanticLabel,
            targetInteractive: step.targetInteractive,
            padding: EdgeInsets.all(6 * theme.pixelSize),
            radius: 0,
            placement: RawPopoverPlacement(
              side: RawPopoverSide.below,
              align: RawPopoverAlign.start,
              gap: 12,
              margin: 8,
              matchAnchorWidth: false,
              maxWidth: width * times,
            ),
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: RawMotion.none,
      barrierBuilder: (context, hole, _) => Win95Theme(
        data: theme,
        child: hole == null
            ? const SizedBox.expand()
            : Stack(
                children: [
                  Positioned.fromRect(
                    rect: hole,
                    child: IgnorePointer(child: _Ring(layers: layers)),
                  ),
                ],
              ),
      ),
      cardBuilder: (context, details) => Win95Theme(
        data: theme,
        child: _Step(
          step: steps[details.step],
          details: details,
          layers: layers,
        ),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('step', step))
      ..add(IntProperty('steps', steps.length))
      ..add(DoubleProperty('width', width, defaultValue: 260))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

// A frame round what the step is about.
class _Ring extends StatelessWidget {
  const _Ring({required this.layers});

  final List<Win95Style?> layers;

  @override
  Widget build(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    final ink = Win95StyleOf(layers, const {}).foregroundColor ?? c.error;
    return Win95Paint(
      painter: (canvas) {
        for (var i = 0; i < 2; i++) {
          canvas.outline(
            i,
            i,
            canvas.width - 2 * i,
            canvas.height - 2 * i,
            ink,
          );
        }
      },
      child: const SizedBox.expand(),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.step,
    required this.details,
    required this.layers,
  });

  final Win95TourStep step;
  final RawTourDetails details;
  final List<Win95Style?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final look = Win95StyleOf(layers, const {});
    final ink = look.foregroundColor ?? c.onTooltip;
    final text = look.text(theme.textTheme.body);
    return Win95Paint(
      // A note in yellow, as the tip over a button.
      painter: (canvas) => canvas
        ..rect(
          0,
          0,
          canvas.width,
          canvas.height,
          look.backgroundColor ?? c.tooltip,
        )
        ..outline(0, 0, canvas.width, canvas.height, c.onTooltip),
      child: win95Padding(
        context,
        RawScrollingBody(
          key: ValueKey(details.step),
          minChildHeight: grid.size(40),
          bottom: win95Padding(
            context,
            Row(
              children: [
                Expanded(
                  child: win95Label(
                    context,
                    Text(details.stepLabel),
                    style: theme.textTheme.caption,
                    color: ink,
                    maxLines: null,
                  ),
                ),
                if (details.back case final back?) ...[
                  Win95Button(
                    onPressed: back,
                    child: Text(words.backButtonTooltip),
                  ),
                  SizedBox(width: grid.size(6)),
                ],
                Win95Button(
                  isDefault: true,
                  autofocus: true,
                  onPressed: details.next,
                  child: Text(
                    details.isLast
                        ? words.doneButtonLabel
                        : words.tourNextButtonLabel,
                  ),
                ),
              ],
            ),
            top: 10,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: grid.size(4),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: win95Label(
                        context,
                        step.title,
                        style: text.copyWith(fontWeight: FontWeight.w700),
                        color: ink,
                        maxLines: null,
                      ),
                    ),
                  ),
                  SizedBox(width: grid.size(8)),
                  Win95TitleButton.close(onPressed: details.skip),
                ],
              ),
              if (step.body case final body?)
                win95Label(
                  context,
                  body,
                  style: text,
                  color: ink,
                  maxLines: null,
                ),
            ],
          ),
        ),
        start: 8,
        top: 6,
        end: 8,
        bottom: 8,
      ),
    );
  }
}
