/// How far through a form a person is, in Ledger's hand.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../format.dart';
import '../../parts/face.dart';
import '../../parts/position_words.dart';
import '../../theme.dart';
import '../../parts/content.dart';

import 'package:ui_core/ui_core.dart';

import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// How far through a run of steps a person is (Payee, Amount, Review): each
/// step a numbered mark on one rule, a step done a disc of the text colour with its
/// tick, the step at hand ringed in the text colour round its figure, the steps to
/// come ringed in the light rule round theirs; the rule darkened up to the
/// step at hand. Each step's name in the mono capitals under its mark (the
/// one at hand in the text colour). A screen reader hears it as one line: "Step 2
/// of 3, Amount". The marks move in Ledger's one motion as [currentStep]
/// changes. On a phone with more steps than fit, the names under the marks
/// give way to the step at hand's name alone.
///
/// ```dart
/// LedgerStepProgress(steps: const [Text('Payee'), Text('Amount'), Text('Review')], currentStep: 1)
/// ```
class LedgerStepProgress extends StatelessWidget {
  /// [steps], [currentStep] the one at hand (from 0).
  const LedgerStepProgress({
    required this.steps,
    required this.currentStep,
    this.style,
    super.key,
  }) : assert(currentStep >= 0);

  /// The steps' names.
  final List<Widget> steps;

  /// The step at hand, from 0.
  final int currentStep;

  /// Its look, over `components.progress`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Widget>('steps', steps))
      ..add(IntProperty('currentStep', currentStep));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(steps.length > 1 && currentStep < steps.length);
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.progress], const {});
    final tall = so
        .sized(const BoxConstraints.tightFor(height: _mark))
        .minHeight;
    return Semantics(
      container: true,
      label:
          '${ledgerPosition(context, 'Step', currentStep + 1, steps.length)}, '
          '${ledgerTextOf(steps[currentStep]) ?? ''}',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final each = box.maxWidth / steps.length;
          final named = each >= MediaQuery.textScalerOf(context).scale(_named);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: LedgerSpacing.s8,
            children: [
              SizedBox(
                height: tall,
                child: Stack(
                  children: [
                    // The rule from the first mark's middle to the last's,
                    // inked to the step at hand.
                    Positioned(
                      left: each / 2,
                      right: each / 2,
                      top: tall / 2 - .5,
                      height: 1,
                      child: ColoredBox(color: so.sideColor ?? t.border),
                    ),
                    PositionedDirectional(
                      start: each / 2,
                      top: tall / 2 - 1,
                      height: 2,
                      width: (box.maxWidth - each),
                      child: LedgerEase(
                        value: currentStep / (steps.length - 1),
                        builder: (context, at, _) => FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: at.clamp(0.0, 1.0),
                          child: ColoredBox(
                            color: so.foregroundColor ?? t.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < steps.length; i++)
                          Expanded(
                            child: Center(
                              child: _Mark(
                                n: i + 1,
                                at: i - currentStep,
                                side: tall,
                                style: style,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (named)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < steps.length; i++)
                      Expanded(
                        child: ledgerText(
                          steps[i],
                          upper: true,
                          textAlign: TextAlign.center,
                          style: so.textStyleOver(
                            (i == currentStep ? t.meta.medium : t.meta).colored(
                              i == currentStep
                                  ? t.textPrimary
                                  : i < currentStep
                                  ? t.textSecondary
                                  : t.textTertiary,
                            ),
                          ),
                        ),
                      ),
                  ],
                )
              else
                Text(
                  upperCaseFor(
                    '${LedgerFormat.isolated('${currentStep + 1} / ${steps.length}')} · ${ledgerTextOf(steps[currentStep]) ?? ''}',
                    Localizations.maybeLocaleOf(context),
                  ),
                  semanticsLabel:
                      '${LedgerFormat.isolated('${currentStep + 1} / ${steps.length}')} · ${ledgerTextOf(steps[currentStep]) ?? ''}',
                  textAlign: TextAlign.center,
                  style: so.textStyleOver(t.meta.medium.colored(t.textPrimary)),
                ),
            ],
          );
        },
      ),
    );
  }

  static const double _mark = 28;
  static const double _named = 72;
}

/// One step's mark: done (at < 0), at hand (0) or to come (at > 0).
class _Mark extends StatelessWidget {
  const _Mark({
    required this.n,
    required this.at,
    required this.side,
    this.style,
  });

  final int n;
  final int at;
  final double side;

  // The strip's style, over `components.progress`: each mark's face.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final done = at < 0;
    final so = LedgerStyleOf(
      [style, t.components.progress],
      {if (done) WidgetState.selected},
    );
    return LedgerSurface(
      style: so.dress(
        LedgerSurfaceStyle(
          foregroundColor: done
              ? t.surface
              : at == 0
              ? t.textPrimary
              : t.textTertiary,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? t.textPrimary : t.surface,
            border: Border.all(
              color: at <= 0 ? t.textPrimary : t.border,
              width: at == 0 ? 1.5 : 1,
            ),
          ),
        ),
      ),
      builder: (context, s, _) => Container(
        width: side,
        height: side,
        alignment: Alignment.center,
        decoration: s.decoration,
        child: done
            ? LedgerRoleGlyph(
                RawGlyph.check,
                LucideIcons.check,
                size: so.iconSize ?? 14,
                color: s.foregroundColor,
              )
            : Text(
                '$n',
                textScaler: TextScaler.noScaling,
                style: so.textStyleIn(t.meta.medium, s.foregroundColor),
              ),
      ),
    );
  }
}
