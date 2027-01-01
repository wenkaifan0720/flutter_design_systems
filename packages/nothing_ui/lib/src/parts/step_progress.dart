import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The steps of a task, with those that are done and the current one.
///
/// ```dart
/// const NothingStepProgress(
///   steps: ['Account', 'Workspace', 'People'],
///   currentStep: 1,
/// )
/// ```
///
/// {@category Navigation}
class NothingStepProgress extends StatelessWidget {
  /// The [steps], of which [currentStep] is the current one.
  const NothingStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  });

  /// The names of the steps.
  final List<String> steps;

  /// The current step, from 0. The number of steps means that all are done.
  final int currentStep;

  /// Its style, over [NothingThemeData.stepProgressStyle]: the background, the icon and the text.
  final NothingStyle? style;

  static const double _size = 28;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).stepProgressStyle];
    final words = RawWidgetsLocalizations.of(context);
    final n = steps.length;
    final rest = NothingPart(context, layers, const {});
    final c = rest.colors;
    final quiet = rest.type.secondary;
    Widget step(int i, Widget child) => RawValueSemantics(
      container: true,
      label: steps[i],
      value: i < currentStep ? words.doneButtonLabel : null,
      selected: i == currentStep,
      hint: words.positionLabel(i + 1, n),
      excludeSemantics: true,
      child: child,
    );
    NothingPart at(int i) => NothingPart(context, layers, {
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

    Widget line({required bool done}) =>
        ColoredBox(color: done ? c.inkFaint : c.line);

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
                      horizontal: _size / 2 - 0.5,
                      vertical: 5,
                    ),
                    child: SizedBox(
                      width: 1,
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
        Widget beside({required bool shown, required bool done}) => Expanded(
          child: shown
              ? SizedBox(height: 1, child: line(done: done))
              : const SizedBox.shrink(),
        );
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < n; i++)
              Expanded(
                child: step(
                  i,
                  Column(
                    children: [
                      Row(
                        children: [
                          beside(shown: i > 0, done: i <= currentStep),
                          const SizedBox(width: 6),
                          mark(i),
                          const SizedBox(width: 6),
                          beside(shown: i < n - 1, done: i < currentStep),
                        ],
                      ),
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

  Widget _mark(NothingPart part, int index, String number) {
    final c = part.colors;
    final here = index == currentStep;
    final done = index < currentStep;
    return part.surface(
      NothingFace(
        fill: here
            ? c.ink
            : done
            ? c.disc
            : c.card,
        radius: _size / 2,
      ),
      child: SizedBox.square(
        dimension: _size,
        child: NothingTurn(
          part: part,
          on: here,
          builder: (context, part, here) => Center(
            child: done
                ? NothingIcon(
                    NothingIcons.check,
                    size: 14,
                    weight: 2,
                    applyTextScaling: false,
                    color: part.iconInk(c.ink),
                  )
                : Text(
                    number,
                    textScaler: TextScaler.noScaling,
                    style: part.type.caption.copyWith(
                      color: here ? c.onMain : part.quietInk,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
