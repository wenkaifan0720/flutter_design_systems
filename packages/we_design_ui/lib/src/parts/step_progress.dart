import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The steps of a task, and which one is current.
///
/// When the names don't fit beside each other, the steps are below each other.
///
/// ```dart
/// const WeStepProgress(
///   steps: ['Account', 'Workspace', 'People'],
///   currentStep: 1,
/// )
/// ```
///
/// {@category Navigation}
class WeStepProgress extends StatelessWidget {
  /// The progress of [steps].
  const WeStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  });

  /// The names of the steps, in order.
  final List<String> steps;

  /// The index of the current step; the number of steps when all are done.
  final int currentStep;

  /// Its style, over [WeThemeData.stepProgressStyle].
  ///
  /// Uses only `backgroundColor`, for the steps that are done and the current
  /// one, `foregroundColor` and `textStyle`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).stepProgressStyle];
    final words = RawWidgetsLocalizations.of(context);
    final n = steps.length;
    final part = WePart(context, layers, const {});
    final c = part.colors;
    final on = part.look.backgroundColor ?? c.accent;
    final title = part.text(part.type.title, part.ink(c.ink));
    final line =
        MediaQuery.textScalerOf(context).scale(title.fontSize!) * title.height!;
    Widget step(int i, Widget child) => RawValueSemantics(
      container: true,
      label: steps[i],
      value: i < currentStep ? words.doneButtonLabel : null,
      selected: i == currentStep,
      hint: words.positionLabel(i + 1, n),
      excludeSemantics: true,
      child: child,
    );
    Widget dot(int i) => SizedBox.square(
      dimension: 8,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: i <= currentStep ? on : c.line,
        ),
      ),
    );
    Widget rule(int from) => WeHairline(color: from < currentStep ? on : null);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (!_fits(context, constraints.maxWidth / n - 8, title)) {
          // Under each other, each beside its name.
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < n; i++)
                step(
                  i,
                  Stack(
                    children: [
                      if (i < n - 1)
                        PositionedDirectional(
                          start: 4 - weLine / 2,
                          top: line / 2 + 8.5,
                          bottom: 8.5 - line / 2,
                          child: WeHairline(
                            direction: Axis.vertical,
                            color: i < currentStep ? on : null,
                          ),
                        ),
                      PositionedDirectional(
                        start: 0,
                        top: line / 2 - 4,
                        child: dot(i),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: 40,
                          bottom: i < n - 1 ? 32 : 0,
                        ),
                        child: Text(steps[i], style: title),
                      ),
                    ],
                  ),
                ),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < n; i++)
              Expanded(
                child: step(
                  i,
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: i > 0 ? rule(i - 1) : const SizedBox(),
                          ),
                          const SizedBox(width: 4),
                          dot(i),
                          const SizedBox(width: 4),
                          Expanded(
                            child: i < n - 1 ? rule(i) : const SizedBox(),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 32, 4, 0),
                        child: Text(
                          steps[i],
                          textAlign: TextAlign.center,
                          style: title,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  // Whether every word of the names has room in [width].
  bool _fits(BuildContext context, double width, TextStyle style) {
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    );
    try {
      return steps.every((name) {
        painter
          ..text = TextSpan(text: name, style: style)
          ..layout();
        return painter.minIntrinsicWidth <= width;
      });
    } finally {
      painter.dispose();
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('steps', steps))
      ..add(IntProperty('currentStep', currentStep))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
