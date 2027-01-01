import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'popover.dart' show HyperFloating;
import 'select.dart' show hyperOpeningMotion;

/// A step of a [HyperTour]: something on the page and a text about it.
///
/// {@category Overlays}
@immutable
class HyperTourStep {
  /// A step for [target].
  const HyperTourStep({
    this.target,
    required this.title,
    this.body,
    this.semanticLabel,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget it explains; null shows the card in the middle.
  final GlobalKey? target;

  /// The title of the card.
  final Widget title;

  /// The text of the card.
  final Widget? body;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The side of the widget the card is at, if it fits there.
  final RawPopoverSide side;

  /// Whether the widget can be used during this step.
  final bool targetInteractive;
}

/// A tour of a page: it dims all but one widget and explains that on a card,
/// with buttons to go on, to go back and to skip the rest.
///
/// ```dart
/// HyperTour(
///   steps: [
///     HyperTourStep(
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
class HyperTour extends StatelessWidget {
  /// A tour with [steps] over [child].
  const HyperTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    this.onFinish,
    this.onSkip,
    this.style,
    required this.child,
  });

  /// The steps in their order.
  final List<HyperTourStep> steps;

  /// The number of the current step; null while there is no tour.
  final int? step;

  /// Called with the next step, or with null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when the last step is finished.
  final VoidCallback? onFinish;

  /// Called when the tour is skipped.
  final VoidCallback? onSkip;

  /// Its style, over [HyperThemeData.popoverStyle]: the background, the text,
  /// the corners and the space inside of the card.
  final HyperStyle? style;

  /// The page.
  final Widget child;

  static const double _room = 6;
  static const double _corner = 18;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    return RawTour(
      steps: [
        for (final step in steps)
          RawTourStep(
            target: step.target,
            semanticLabel: step.semanticLabel,
            placement: RawPopoverPlacement(
              side: step.side,
              align: RawPopoverAlign.start,
              gap: 12,
              margin: 12,
              matchAnchorWidth: false,
              maxWidth: 340,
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
      motion: hyperOpeningMotion,
      barrierBuilder: (context, hole, radius) => HyperTheme(
        data: theme,
        child: _Dim(hole: hole, radius: radius, style: style),
      ),
      cardBuilder: (context, details) => HyperTheme(
        data: theme,
        child: _Card(step: steps[details.step], details: details, style: style),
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

// The dim page, and the line round the part that is not.
class _Dim extends StatelessWidget {
  const _Dim({required this.hole, required this.radius, required this.style});

  final Rect? hole;
  final double radius;
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      hyperItemStyle(style),
      hyperItemStyle(HyperTheme.of(context).popoverStyle),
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
                HyperFace(
                  fill: part.colors.card.withValues(alpha: 0),
                  radius: radius,
                  edge: const Color(0xFFFFFFFF),
                  edgeWidth: 1.5,
                ),
                washes: false,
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

  final HyperTourStep step;
  final RawTourDetails details;
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final type = theme.textTheme;
    final words = RawWidgetsLocalizations.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: HyperFloating(
        animation: details.animation,
        side: details.side,
        style: style,
        child: RawScrollingBody(
          minChildHeight: hyperFieldRoom(context),
          top: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(details.stepLabel, style: type.caption),
              const SizedBox(height: 4),
              Semantics(
                header: true,
                child: DefaultTextStyle(style: type.title, child: step.title),
              ),
            ],
          ),
          bottom: hyperFoot([
            if (!details.isLast)
              HyperButton.text(
                onPressed: details.skip,
                child: Text(words.tourSkipButtonLabel),
              ),
            if (details.back case final back?)
              HyperButton(
                key: const ValueKey('back'),
                onPressed: back,
                child: Text(words.backButtonTooltip),
              ),
            HyperButton.primary(
              // Keyed, so that it keeps the focus as Back comes before it.
              key: const ValueKey('next'),
              autofocus: true,
              onPressed: details.next,
              child: Text(
                details.isLast
                    ? words.doneButtonLabel
                    : words.tourNextButtonLabel,
              ),
            ),
          ], gap: 16),
          child: step.body == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: DefaultTextStyle(
                    style: type.secondary.copyWith(
                      color: theme.colors.inkMuted,
                    ),
                    child: step.body!,
                  ),
                ),
        ),
      ),
    );
  }
}
