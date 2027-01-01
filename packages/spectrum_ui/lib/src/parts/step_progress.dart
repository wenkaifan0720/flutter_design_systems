import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The steps of a task, with the current one and those that are done.
///
/// ```dart
/// const SpectrumStepProgress(
///   steps: ['Account', 'Workspace', 'People'],
///   currentStep: 1,
/// )
/// ```
///
/// {@category Navigation}
class SpectrumStepProgress extends StatelessWidget {
  /// The steps [steps].
  const SpectrumStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  });

  /// The names of the steps, in order.
  final List<String> steps;

  /// The index of the current step; the number of steps when all are done.
  final int currentStep;

  /// Its style, over [SpectrumThemeData.stepProgressStyle].
  ///
  /// Uses only `textStyle`, for the names, and `backgroundColor`, `sideColor`,
  /// `side`, `borderRadius`, `shadows` and `iconColor`, for the circles.
  final SpectrumStyle? style;

  static const double _size = 24;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).stepProgressStyle];
    final words = RawWidgetsLocalizations.of(context);
    final n = steps.length;
    final rest = SpectrumPart(context, layers, const {});
    final c = rest.colors;
    final quiet = rest.type.ui.s;
    Widget step(int i, Widget child) => RawValueSemantics(
      container: true,
      label: steps[i],
      value: i < currentStep ? words.doneButtonLabel : null,
      selected: i == currentStep,
      hint: words.positionLabel(i + 1, n),
      excludeSemantics: true,
      child: child,
    );
    Widget mark(int i) => _mark(
      SpectrumPart(context, layers, {
        if (i == currentStep) WidgetState.selected,
      }),
      i,
      words.formatDecimal(i + 1),
    );
    Widget name(int i, TextAlign align) => Text(
      steps[i],
      textAlign: align,
      style: rest.text(
        i == currentStep ? spectrumWeight(quiet, 700) : quiet,
        i == currentStep ? c.heading : c.subdued,
      ),
    );
    Widget line({required bool done}) =>
        ColoredBox(color: done ? c.body : c.gray[300]);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (!_fits(context, constraints.maxWidth / n - 8, quiet)) {
          // Under each other, each beside its name.
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < n; i++) ...[
                if (i > 0)
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: _size / 2 - 1,
                      vertical: 5,
                    ),
                    child: SizedBox(
                      width: 2,
                      height: 12,
                      child: line(done: i <= currentStep),
                    ),
                  ),
                step(
                  i,
                  Row(
                    children: [
                      mark(i),
                      const SizedBox(width: 12),
                      Expanded(child: name(i, TextAlign.start)),
                    ],
                  ),
                ),
              ],
            ],
          );
        }
        final wide = constraints.maxWidth / n;
        return Stack(
          children: [
            for (var i = 0; i < n - 1; i++)
              PositionedDirectional(
                start: wide * (i + 0.5) + _size / 2 + 6,
                top: _size / 2 - 1,
                width: wide - _size - 12,
                height: 2,
                child: line(done: i < currentStep),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < n; i++)
                  Expanded(
                    child: step(
                      i,
                      Column(
                        children: [
                          mark(i),
                          const SizedBox(height: 7),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: name(i, TextAlign.center),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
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

  Widget _mark(SpectrumPart part, int index, String number) {
    final c = part.colors;
    final here = index == currentStep;
    final done = index < currentStep;
    return part.surface(
      SpectrumFace(
        fill: here
            ? c.fill(c.accent)
            : done
            ? c.body
            : c.base.withValues(alpha: 0),
        line: here || done ? null : c.gray[300],
        lineWidth: 2,
        radius: _size / 2,
      ),
      child: SizedBox.square(
        dimension: _size,
        child: Center(
          child: done
              ? SpectrumIcon(
                  SpectrumIcons.checkmark,
                  size: 14,
                  applyTextScaling: false,
                  color: part.iconInk(c.gray[25]),
                )
              : Text(
                  number,
                  textScaler: TextScaler.noScaling,
                  style: part.type.ui.xs.copyWith(
                    color: here ? const Color(0xFFFFFFFF) : c.subdued,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
        ),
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
