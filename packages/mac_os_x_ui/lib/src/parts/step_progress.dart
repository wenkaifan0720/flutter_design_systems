import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gels.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The steps of a longer task: the name of the current one, its number and a bar
/// for each.
///
/// ```dart
/// const MacOsXStepProgress(
///   steps: ['Name', 'Who works on it?', 'Dates', 'Budget'],
///   currentStep: 1,
/// )
/// ```
///
/// {@category Status}
class MacOsXStepProgress extends StatelessWidget {
  /// The [steps], of which [currentStep] is the current one.
  const MacOsXStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  }) : assert(currentStep >= 0);

  /// The names of the steps.
  final List<String> steps;

  /// The current step, from 0. The number of steps means that all are done.
  final int currentStep;

  /// Its style, over [MacOsXThemeData.statusViewStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`, both for the name.
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final count = steps.length;
    final look = RawStyleOf([style, theme.statusViewStyle], const {});
    final number = RawWidgetsLocalizations.of(context)
        .tourStepLabel(math.min(currentStep + 1, count), count);
    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: macOsXLabel(
              Text(steps[math.min(currentStep, count - 1)]),
              style: theme.textTheme.title.merge(look.textStyle),
              color: look.foregroundColor ?? c.text,
              maxLines: null,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 7),
            child: macOsXLabel(
              Text(number),
              style: theme.textTheme.caption,
              color: c.secondaryText,
            ),
          ),
          MacOsXPaint(
            painter: (canvas) {
              final Size(:width, :height) = canvas.size;
              final wide = (width + 6) / count;
              if (wide < 9) return;
              for (var i = 0; i < count; i++) {
                final x = canvas.snap(i * wide);
                final w = canvas.snap((i + 1) * wide) - x - 6;
                canvas
                  ..shade(
                    x,
                    0,
                    w,
                    height - 2,
                    i <= currentStep
                        ? MacOsXGels.progress
                        : MacOsXGels.progressLeft,
                  )
                  ..rect(x, height - 2, w, 1, const Color(0x47000000))
                  ..rect(
                    x,
                    height - 1,
                    w,
                    1,
                    canvas.either(
                      const Color(0x17000000),
                      const Color(0x33FFFFFF),
                    ),
                  );
              }
            },
            child: const SizedBox(width: double.infinity, height: 11),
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
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}
