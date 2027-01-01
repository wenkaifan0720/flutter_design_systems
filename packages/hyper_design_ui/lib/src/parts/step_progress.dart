import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The steps of a task, with those that are done and the current one.
///
/// ```dart
/// const HyperStepProgress(
///   steps: ['Account', 'Workspace', 'People'],
///   currentStep: 1,
/// )
/// ```
///
/// {@category Navigation}
class HyperStepProgress extends StatelessWidget {
  /// The [steps], of which [currentStep] is the current one.
  const HyperStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  });

  /// The names of the steps.
  final List<String> steps;

  /// The current step, from 0. The number of steps means that all are done.
  final int currentStep;

  /// Its style, over [HyperThemeData.stepProgressStyle]: the background, the icon and the text.
  final HyperStyle? style;

  static const double _size = 28;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).stepProgressStyle];
    final words = RawWidgetsLocalizations.of(context);
    final n = steps.length;
    final rest = HyperPart(context, layers, const {});
    final c = rest.colors;
    final quiet = rest.theme.textTheme.secondary;
    Widget step(int i, Widget child) => RawValueSemantics(
      container: true,
      label: steps[i],
      value: i < currentStep ? words.doneButtonLabel : null,
      selected: i == currentStep,
      hint: words.positionLabel(i + 1, n),
      excludeSemantics: true,
      child: child,
    );
    HyperPart at(int i) => HyperPart(context, layers, {
      if (i == currentStep) WidgetState.selected,
    });
    Widget mark(int i) => _mark(at(i), i, words.formatDecimal(i + 1));
    Widget name(int i, TextAlign align) {
      final part = at(i);
      return Text(
        steps[i],
        textAlign: align,
        style: part.text(
          quiet,
          part.ink(i == currentStep ? c.ink : c.inkMuted),
        ),
      );
    }

    Widget line({required bool done}) => DecoratedBox(
      decoration: BoxDecoration(
        color: done ? rest.accent : c.off,
        borderRadius: BorderRadius.circular(1),
      ),
    );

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
                      height: 14,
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
        // The marks and their lines, each mark over the middle of its name.
        final marks = Padding(
          padding: EdgeInsets.symmetric(
            horizontal: (constraints.maxWidth / n - _size) / 2,
          ),
          child: Row(
            children: [
              for (var i = 0; i < n; i++) ...[
                if (i > 0)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: SizedBox(
                        height: 2,
                        child: line(done: i <= currentStep),
                      ),
                    ),
                  ),
                mark(i),
              ],
            ],
          ),
        );
        return Stack(
          children: [
            ExcludeSemantics(child: marks),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < n; i++)
                  Expanded(
                    child: step(
                      i,
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, _size + 7, 4, 0),
                        child: name(i, TextAlign.center),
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

  Widget _mark(HyperPart part, int index, String number) {
    final c = part.colors;
    final here = index == currentStep;
    final done = index < currentStep;
    return part.surface(
      HyperFace(
        fill: here || done ? part.accent : part.ground.fillColor(c),
        radius: _size / 2,
      ),
      washes: false,
      foreground: here ? part.onAccent : c.inkMuted,
      builder: (context, ink) => SizedBox.square(
        dimension: _size,
        child: Center(
          child: done
              ? HyperIcon(
                  HyperIcons.check,
                  size: 15,
                  weight: 2.4,
                  applyTextScaling: false,
                  color: part.look.iconColor ?? part.onAccent,
                )
              : Text(
                  number,
                  textScaler: TextScaler.noScaling,
                  style: part.theme.textTheme.caption.copyWith(
                    color: ink,
                    fontVariations: const [FontVariation.weight(560)],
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
