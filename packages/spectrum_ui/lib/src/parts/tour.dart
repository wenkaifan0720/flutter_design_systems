import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'button.dart';
import 'common.dart';
import 'opening.dart';

/// A step of a [SpectrumTour], about one widget of the page.
///
/// {@category Overlays}
@immutable
class SpectrumTourStep {
  /// A step about [target].
  const SpectrumTourStep({
    this.target,
    required this.title,
    this.body,
    this.semanticLabel,
    this.placement = SpectrumPlacement.bottom,
    this.targetInteractive = false,
  });

  /// The key of the widget that the step is about; when null, the card is in
  /// the middle.
  final GlobalKey? target;

  /// The title.
  final Widget title;

  /// A text below the title.
  final Widget? body;

  /// What a screen reader says for the step; the texts when null.
  final String? semanticLabel;

  /// The side of the widget where the card is, when there is space.
  final SpectrumPlacement placement;

  /// Whether the user can use the widget during the step.
  final bool targetInteractive;
}

/// Shows the user around a page: one widget after another is highlighted, with
/// a card that explains it.
///
/// ```dart
/// SpectrumTour(
///   steps: [
///     SpectrumTourStep(
///       target: timer,
///       title: const Text('Start here'),
///       body: const Text('One timer runs at a time.'),
///     ),
///   ],
///   step: step,
///   onStepChanged: (next) => setState(() => step = next),
///   child: page,
/// )
/// ```
///
/// {@category Overlays}
class SpectrumTour extends StatelessWidget {
  /// A tour over [child].
  const SpectrumTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    this.onFinish,
    this.onSkip,
    this.style,
    required this.child,
  });

  /// The steps, in order.
  final List<SpectrumTourStep> steps;

  /// The index of the current step; null when the tour isn't running.
  final int? step;

  /// Called with the index of the next step, and with null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when the user finishes the last step.
  final VoidCallback? onFinish;

  /// Called when the user skips the rest.
  final VoidCallback? onSkip;

  /// The style of the card, over [SpectrumThemeData.popoverStyle].
  /// `foregroundColor` is for all its text, `textStyle` for the title.
  ///
  /// Uses only these, `backgroundColor`, the border, `borderRadius`, `shadows`
  /// and `padding`.
  final SpectrumStyle? style;

  /// The page.
  final Widget child;

  static const double _room = 6;
  static const double _corner = 10;

  @override
  Widget build(BuildContext context) {
    final theme = SpectrumTheme.of(context);
    return RawTour(
      steps: [
        for (final step in steps)
          RawTourStep(
            target: step.target,
            semanticLabel: step.semanticLabel,
            placement: RawPopoverPlacement(
              side: spectrumSideOf(step.placement),
              align: RawPopoverAlign.start,
              gap: 12,
              margin: 12,
              matchAnchorWidth: false,
              maxWidth: 336 * SpectrumTheme.of(context).textTheme.scale.factor,
            ),
            padding: const EdgeInsets.all(_room),
            radius: _corner,
            targetInteractive: step.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: spectrumOpeningMotion,
      barrierBuilder: (context, hole, radius) => SpectrumTheme(
        data: theme,
        child: _Dim(hole: hole, radius: radius, style: style),
      ),
      cardBuilder: (context, details) => SpectrumTheme(
        data: theme,
        child: Builder(
          builder: (context) => SpectrumOpening(
            animation: details.animation,
            from: spectrumOpensAt(
              details.side ?? RawPopoverSide.below,
              Directionality.of(context),
            ),
            child: _Card(
              step: steps[details.step],
              details: details,
              style: style,
            ),
          ),
        ),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('steps', steps.length))
      ..add(IntProperty('step', step, ifNull: 'not running'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// The dim page, but for the part.
class _Dim extends StatelessWidget {
  const _Dim({required this.hole, required this.radius, required this.style});

  final Rect? hole;
  final double radius;
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      spectrumItemStyle(style),
      spectrumItemStyle(SpectrumTheme.of(context).popoverStyle),
    ], const {});
    final hole = this.hole;
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(painter: _Scrim(part.colors.scrim, hole, radius)),
        if (hole != null)
          Positioned.fromRect(
            rect: hole,
            child: IgnorePointer(
              child: part.surface(
                SpectrumFace(
                  fill: part.colors.layer2.withValues(alpha: 0),
                  line: part.colors.fill(part.colors.accent),
                  lineWidth: 2,
                  radius: radius,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Scrim extends CustomPainter {
  const _Scrim(this.color, this.hole, this.radius);

  final Color color;
  final Rect? hole;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRect(Offset.zero & size);
    if (hole case final clear?) {
      path
        ..addRRect(RRect.fromRectAndRadius(clear, Radius.circular(radius)))
        ..fillType = PathFillType.evenOdd;
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Scrim old) =>
      old.color != color || old.hole != hole || old.radius != radius;
}

class _Card extends StatelessWidget {
  const _Card({required this.step, required this.details, required this.style});

  final SpectrumTourStep step;
  final RawTourDetails details;
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).popoverStyle];
    final part = SpectrumPart(context, layers, const {});
    final c = part.colors, type = part.type;
    final words = RawWidgetsLocalizations.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 336 * type.scale.factor),
      child: SpectrumFloating(
        layers: layers,
        padding: const EdgeInsets.all(24),
        child: RawScrollingBody(
          // Each step begins at its top.
          key: ValueKey(details.step),
          minChildHeight: MediaQuery.textScalerOf(context).scale(40),
          top: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                details.stepLabel,
                style: type.ui.s.copyWith(color: part.ink(c.detail)),
              ),
              const SizedBox(height: 4),
              Semantics(
                header: true,
                child: DefaultTextStyle(
                  style: part.text(
                    type.title.l,
                    part.ink(type.title.l.color ?? c.heading),
                  ),
                  child: step.title,
                ),
              ),
            ],
          ),
          bottom: Padding(
            padding: const EdgeInsets.only(top: 20),
            child: RawWrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!details.isLast)
                  SpectrumActionButton(
                    quiet: true,
                    onPressed: details.skip,
                    child: Text(words.tourSkipButtonLabel),
                  ),
                if (details.back case final back?)
                  SpectrumButton(
                    variant: SpectrumButtonVariant.secondary,
                    onPressed: back,
                    child: Text(words.backButtonTooltip),
                  ),
                SpectrumButton(
                  variant: SpectrumButtonVariant.accent,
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
          ),
          child: step.body == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: DefaultTextStyle(
                    style: type.body.s.copyWith(color: part.ink(c.subdued)),
                    child: step.body!,
                  ),
                ),
        ),
      ),
    );
  }
}
