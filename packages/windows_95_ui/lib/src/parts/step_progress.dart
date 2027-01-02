import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The steps of a longer task: the name of the current one, its number and a bar
/// for each.
///
/// ```dart
/// const Win95StepProgress(
///   steps: ['Name', 'Who works on it?', 'Dates', 'Budget'],
///   currentStep: 1,
/// )
/// ```
///
/// {@category Status}
class Win95StepProgress extends StatelessWidget {
  /// The [steps], of which [currentStep] is the current one.
  const Win95StepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  }) : assert(currentStep >= 0);

  /// The names of the steps.
  final List<String> steps;

  /// The current step, from 0. The number of steps means that all are done.
  final int currentStep;

  /// Its style, over [Win95ThemeData.progressStyle].
  ///
  /// Uses only `backgroundColor` and `foregroundColor` for the bars, and
  /// `textStyle` for the name.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final count = steps.length;
    final look = Win95StyleOf([style, theme.progressStyle], const {});
    final number = RawWidgetsLocalizations.of(context)
        .tourStepLabel(math.min(currentStep + 1, count), count);
    final (wide, high) = Win95Theme.isTouched(context) ? (58, 10) : (38, 8);
    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: win95Label(
              context,
              Text(steps[math.min(currentStep, count - 1)]),
              style: look.text(theme.textTheme.heading),
              color: c.text,
              maxLines: null,
            ),
          ),
          win95Padding(
            context,
            win95Label(
              context,
              Text(number),
              style: theme.textTheme.caption,
              color: c.secondaryText,
            ),
            top: 3,
            bottom: 5,
          ),
          Win95Paint(
            minSize: (0, high),
            painter: (canvas) {
              final room = (canvas.width - 4 * (count - 1)) ~/ count;
              final w = math.min(wide, room);
              if (w < 5) return;
              for (var i = 0; i < count; i++) {
                final area = (x: i * (w + 4), y: 0, w: w, h: high);
                canvas.rect(
                  area.x,
                  0,
                  w,
                  high,
                  look.backgroundColor ?? c.field,
                );
                canvas.edge(Win95Edge.status, c, area: area);
                if (i > currentStep) continue;
                canvas.rect(
                  area.x + 2,
                  2,
                  w - 4,
                  high - 4,
                  look.foregroundColor ?? c.progress,
                );
              }
            },
            child: const SizedBox(width: double.infinity),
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
