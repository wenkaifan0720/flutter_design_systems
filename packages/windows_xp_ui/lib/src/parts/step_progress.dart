import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'panel_looks.dart';

/// The steps of a longer task: the name of the current one, its number and a bar
/// for each.
///
/// ```dart
/// const WinXpStepProgress(
///   steps: ['Name', 'Who works on it?', 'Dates', 'Budget'],
///   currentStep: 1,
/// )
/// ```
///
/// {@category Status}
class WinXpStepProgress extends StatelessWidget {
  /// The [steps], of which [currentStep] is the current one.
  const WinXpStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  }) : assert(currentStep >= 0);

  /// The names of the steps.
  final List<String> steps;

  /// The current step, from 0. The number of steps means that all are done.
  final int currentStep;

  /// Its style, over [WinXpThemeData.progressStyle].
  ///
  /// Uses only `backgroundColor` and `foregroundColor` for the bars, and
  /// `textStyle` for the name.
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final count = steps.length;
    final look = WinXpStyleOf([style, theme.progressStyle], const {});
    final number = RawWidgetsLocalizations.of(context)
        .tourStepLabel(math.min(currentStep + 1, count), count);
    final touched = WinXpTheme.isTouched(context);
    final high = touched ? 10 : 9;
    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: winXpLabel(
              context,
              Text(steps[math.min(currentStep, count - 1)]),
              style: look.text(theme.textTheme.heading),
              color: c.text,
              maxLines: null,
            ),
          ),
          winXpPadding(
            context,
            winXpLabel(
              context,
              Text(number),
              style: theme.textTheme.caption,
              color: c.secondaryText,
            ),
            top: 3,
            bottom: 5,
          ),
          WinXpPaint(
            minSize: (0, high),
            painter: (canvas) {
              // They fill a phone's width.
              final room = (canvas.width - 5 * (count - 1)) ~/ count;
              final w = touched ? room : math.min(56, room);
              if (w < 5) return;
              for (var i = 0; i < count; i++) {
                canvas.surface(
                  winXpPlanLook(
                    c,
                    isDone: i <= currentStep,
                    surface: look.backgroundColor,
                    ink: look.foregroundColor,
                  ),
                  area: (x: i * (w + 5), y: 0, w: w, h: high),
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
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}
