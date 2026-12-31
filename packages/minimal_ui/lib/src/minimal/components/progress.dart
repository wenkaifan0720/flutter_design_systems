/// A bar for progress.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/styled.dart';
import '../theme.dart';
import 'tag.dart';

/// A bar that shows how much of something is done, such as an upload. Without a
/// [value] it moves, to show that something is running.
///
/// ```dart
/// MinimalLinearProgressIndicator(value: 0.62, semanticLabel: 'Upload')
/// ```
class MinimalLinearProgressIndicator extends StatefulWidget {
  /// A bar that shows [value].
  const MinimalLinearProgressIndicator({
    super.key,
    this.value,
    required this.semanticLabel,
    this.tone = MinimalTone.primary,
    this.height,
    this.style,
  }) : assert(height == null || height > 0, 'a bar has a height');

  /// How much is done, from 0 to 1; null when that isn't known.
  final double? value;

  /// The name for a screen reader, such as "Upload".
  final String semanticLabel;

  /// What it means, which gives it its colour.
  final MinimalTone tone;

  /// Its height; null uses the style's size, or [thickness].
  final double? height;

  /// Its style, over [MinimalComponentThemes.progress]. `backgroundColor` is
  /// the whole bar, `foregroundColor` what is done of it.
  ///
  /// Doesn't use `padding`, `textStyle`, `iconSize`, `depth`, `shadows`,
  /// `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  /// Its height when none is given.
  static const double thickness = 4;

  /// How long it takes to move across once when there is no [value].
  static const Duration sweep = Duration(milliseconds: 1600);

  @override
  State<MinimalLinearProgressIndicator> createState() =>
      _MinimalLinearProgressIndicatorState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        EnumProperty<MinimalTone>(
          'tone',
          tone,
          defaultValue: MinimalTone.primary,
        ),
      )
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _MinimalLinearProgressIndicatorState
    extends State<MinimalLinearProgressIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: MinimalLinearProgressIndicator.sweep,
  );

  /// Moves only when there is no value and motion isn't reduced.
  void _run() {
    if (widget.value != null || context.minimalStill) {
      if (_sweep.isAnimating || _sweep.value != 0) {
        _sweep
          ..stop()
          ..value = 0;
      }
    } else if (!_sweep.isAnimating) {
      _sweep.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _run();
    final t = context.minimalTheme;
    final so = RawStyleOf([widget.style, t.components.progress], const {});
    final size = so.boxSize(
      Size(
        double.infinity,
        widget.height ?? MinimalLinearProgressIndicator.thickness,
      ),
    );
    final height = size.height;
    final fill = so.foregroundColor ?? t.tone(widget.tone).indicator;
    final track = so.backgroundColor ?? t.border;
    final shape = minimalTrackOutline(t, so);
    final ring = so.borderSide(null, t.hairline);
    Widget ringed(Widget bar) => ring == BorderSide.none
        ? bar
        : DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(shape: shape.copyWith(side: ring)),
            child: bar,
          );
    final value = widget.value;
    if (value == null) {
      final rtl = Directionality.of(context) == TextDirection.rtl;
      return Semantics(
        label: widget.semanticLabel,
        child: ringed(
          SizedBox(
            height: height,
            width: size.width,
            child: AnimatedBuilder(
              animation: _sweep,
              builder: (context, _) {
                final head = _sweep.value * 4 / 3;
                return CustomPaint(
                  painter: _SweepPainter(
                    from: head - 1 / 3,
                    to: head,
                    track: track,
                    fill: fill,
                    rtl: rtl,
                    shape: shape,
                  ),
                );
              },
            ),
          ),
        ),
      );
    }
    final v = value.clamp(0.0, 1.0);
    final duration = MinimalMotion.of(context).base;
    return RawProgressSemantics(
      semanticLabel: widget.semanticLabel,
      value: v,
      // A capsule by role, in the scale's own family; the fill clips to it.
      child: ringed(
        ClipPath(
          clipper: ShapeBorderClipper(
            shape: shape,
            textDirection: Directionality.of(context),
          ),
          child: Container(
            height: height,
            // The track states its width: under a loose width (a start-aligned
            // column) the fractional fill would otherwise shrink-wrap it.
            width: size.width,
            color: track,
            child: AnimatedFractionallySizedBox(
              duration: duration,
              curve: MinimalMotion.of(context).curve,
              alignment: AlignmentDirectional.centerStart,
              widthFactor: v,
              child: ColoredBox(color: fill),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws the bar, filled between [from] and [to] of its length.
class _SweepPainter extends CustomPainter {
  _SweepPainter({
    required this.from,
    required this.to,
    required this.track,
    required this.fill,
    required this.rtl,
    required this.shape,
  });

  final double from;
  final double to;
  final Color track;
  final Color fill;
  final bool rtl;
  final OutlinedBorder shape;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      shape.getOuterPath(Offset.zero & size),
      Paint()..color = track,
    );
    final start = from.clamp(0.0, 1.0) * size.width;
    final end = to.clamp(0.0, 1.0) * size.width;
    if (end <= start) return;
    final left = rtl ? size.width - end : start;
    canvas.drawPath(
      shape.getOuterPath(Rect.fromLTWH(left, 0, end - start, size.height)),
      Paint()..color = fill,
    );
  }

  @override
  bool shouldRepaint(_SweepPainter oldDelegate) =>
      oldDelegate.from != from ||
      oldDelegate.to != to ||
      oldDelegate.track != track ||
      oldDelegate.fill != fill ||
      oldDelegate.rtl != rtl ||
      oldDelegate.shape != shape;
}
