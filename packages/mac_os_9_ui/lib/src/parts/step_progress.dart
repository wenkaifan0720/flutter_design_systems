import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Where the user is in a longer task, such as a form in several pages: the
/// number of the step over a small square for each.
///
/// It is small enough to stand between the buttons to the step before and the
/// next one.
///
/// ```dart
/// const MacOs9StepProgress(
///   steps: ['Name', 'Who works on it?', 'Dates', 'Budget'],
///   currentStep: 1,
/// )
/// ```
///
/// {@category Status}
class MacOs9StepProgress extends StatelessWidget {
  /// The [steps], of which [currentStep] is the current one.
  const MacOs9StepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  }) : assert(currentStep >= 0);

  /// The names of the steps. They aren't drawn: a screen reader reads that of the
  /// current one.
  final List<String> steps;

  /// The current step, from 0. The number of steps means that all are done.
  final int currentStep;

  /// Its style, over [MacOs9ThemeData.progressStyle].
  ///
  /// Uses only `backgroundColor` and `foregroundColor` for the squares, and
  /// `textStyle`.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final count = steps.length;
    final look = MacOs9StyleOf([style, theme.progressStyle], const {});
    final current = math.min(currentStep, count - 1);
    return RawValueSemantics(
      container: true,
      value: steps[current],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          macOs9Label(
            Text(
              RawWidgetsLocalizations.of(context)
                  .tourStepLabel(current + 1, count),
            ),
            style: look.text(theme.textTheme.body),
            color: c.text,
            alignment: Alignment.center,
          ),
          macOs9Padding(
            context,
            MacOs9Align(
              child: MacOs9StepSquares(
                count: count,
                current: currentStep,
                look: look,
              ),
            ),
            top: 2,
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('steps', steps))
      ..add(IntProperty('currentStep', currentStep))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

/// A little square for each of [count] steps, filled up to the [current] one.
class MacOs9StepSquares extends StatelessWidget {
  /// The squares, in the colours of [look].
  const MacOs9StepSquares({
    super.key,
    required this.count,
    required this.current,
    required this.look,
  });

  /// The number of steps.
  final int count;

  /// The current step, from 0.
  final int current;

  /// Its style.
  final MacOs9StyleOf look;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final (size, gap) = MacOs9Theme.isTouched(context) ? (8, 4) : (7, 3);
    return MacOs9Paint(
      size: (count * (size + gap) - gap, size),
      painter: (canvas) {
        for (var i = 0; i < count; i++) {
          final x = i * (size + gap);
          final done = i <= current;
          canvas
            ..rect(x, 0, size, size, macOs9BoxLine(c))
            ..rect(
              x + 1,
              1,
              size - 2,
              size - 2,
              done
                  ? look.foregroundColor ?? c.accent.base
                  : look.backgroundColor ?? c.shades[11],
            );
          if (done) canvas.rect(x + 1, 1, size - 2, 1, c.accent.light);
        }
      },
    );
  }
}
