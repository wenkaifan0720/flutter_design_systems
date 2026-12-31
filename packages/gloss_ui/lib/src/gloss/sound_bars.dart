import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'surface.dart';
import 'theme.dart';

/// Sound as bars: a voice message to play, or one being recorded with
/// [GlossSoundBars.recording]. It doesn't play or record: give it the [levels]
/// and the [position], and put a play button beside it.
///
/// With [onSeek], pressing, dragging or the arrow keys move through it.
///
/// ```dart
/// GlossSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class GlossSoundBars extends StatelessWidget {
  /// Sound with [levels], played as far as [position].
  const GlossSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// Sound being recorded, at [level], 0 to 1. A bar is added ten times a
  /// second.
  const GlossSoundBars.recording(
    double this.level, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// How loud it is over its length, each 0 to 1.
  final List<double> levels;

  /// How far it has played.
  final Duration position;

  /// How long the whole message is.
  final Duration duration;

  /// Called with the place to play from; null doesn't allow moving through it.
  final ValueChanged<Duration>? onSeek;

  /// How loud it is now, while recording.
  final double? level;

  /// The name for a screen reader; "Voice message" or "Recording" in the app's
  /// language when null.
  final String? semanticLabel;

  /// Its style, over [GlossThemeData.soundBarsStyle]: `fill` is the background,
  /// `foreground` the played bars, `edge` the ones to come and `iconColor` the
  /// newest one while recording.
  ///
  /// Doesn't use `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `textStyle`, `iconSize`, `mouseCursor` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.soundBarsStyle], const {});
    final direction = Directionality.of(context);
    final well = glossStyledDecoration(
      GlossSurfaceDecoration.well(
        c,
        radius: theme.shapeScheme.corners.radius(RawCorner.medium),
      ),
      theme,
      layered,
      direction,
      step: RawCorner.medium,
    );
    final level = this.level;
    final heard = layered.foregroundColor;
    final newest = layered.iconColor;
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        GlossSurface(
          decoration: well.copyWith(
            focus: glossFocusOf(
              c,
              focused: details.states.contains(WidgetState.focused),
            ),
          ),
          child: CustomPaint(
            size: Size.infinite,
            painter: _RodsPainter(
              details,
              heard: heard == null
                  ? [c.jadeTop, c.jade, c.jadeBottom]
                  : [heard, heard, heard],
              ahead: layered.sideColor ?? c.textDisabled.withValues(alpha: .6),
              newest: level == null
                  ? null
                  : newest == null
                  ? [c.dangerTop, c.dangerFill, c.dangerBottom]
                  : [newest, newest, newest],
              shine: c.onJade,
              theme: theme,
              movable: onSeek != null,
              textDirection: direction,
            ),
          ),
        );
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: _pitch,
            height: _height,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: _pitch,
            height: _height,
            builder: paint,
          );
  }

  static const double _pitch = 6;
  static const double _height = 44;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('levels', levels.length))
      ..add(DiagnosticsProperty<Duration>('position', position))
      ..add(DiagnosticsProperty<Duration>('duration', duration))
      ..add(ObjectFlagProperty<ValueChanged<Duration>?>.has('onSeek', onSeek))
      ..add(DoubleProperty('level', level, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}

class _RodsPainter extends CustomPainter {
  const _RodsPainter(
    this.details, {
    required this.heard,
    required this.ahead,
    required this.newest,
    required this.shine,
    required this.theme,
    required this.movable,
    required this.textDirection,
  });

  final RawSoundBarsDetails details;
  final List<Color> heard;
  final Color ahead;

  /// The newest bar of a recording; null when playing.
  final List<Color>? newest;
  final Color shine;
  final GlossThemeData theme;

  /// Whether there is a thumb to move.
  final bool movable;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final count = details.bars.length;
    if (count == 0) return;
    // The bars keep clear of the well's ends.
    const end = GlossSpacing.small;
    final long = math.max(0.0, size.width - 2 * end);
    final each = long / count;
    final wide = each * .6;
    final middle = size.height / 2;
    final tall = middle - GlossSpacing.small;
    double x(double along) => textDirection == TextDirection.rtl
        ? size.width - end - along
        : end + along;
    final lit = Path(), dull = Path(), last = Path(), light = Path();
    for (final (i, level) in details.bars.indexed) {
      final along = (i - details.shift + .5) * each;
      final rod = Rect.fromCenter(
        center: Offset(x(along), middle),
        width: wide,
        height: math.max(wide, 2 * tall * level),
      );
      final isLast = newest != null && i == count - 1;
      final isLit = newest != null || (i + .5) / count <= details.played;
      (isLast
              ? last
              : isLit
              ? lit
              : dull)
          .addRRect(RRect.fromRectAndRadius(rod, Radius.circular(wide / 2)));
      if (isLit && rod.height > wide * 2) {
        light.addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              rod.left + wide * .28,
              rod.top + wide * .35,
              wide * .44,
              rod.height * .4,
            ),
            Radius.circular(wide * .22),
          ),
        );
      }
    }
    Paint gel(List<Color> colors) => Paint()
      ..shader = RawGradient.linear(
        Offset(0, middle - tall),
        Offset(0, middle + tall),
        colors,
        const [0, .5, 1],
      );
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(end / 2, 0, size.width - end / 2, size.height))
      ..drawPath(dull, Paint()..color = ahead)
      ..drawPath(lit, gel(heard));
    if (newest case final newest?) canvas.drawPath(last, gel(newest));
    // The light that runs down the crown of each.
    canvas
      ..drawPath(light, Paint()..color = shine.withValues(alpha: .34))
      ..restore();
    if (newest != null || !movable) return;
    const bead = 16.0;
    final at = x(long * details.played);
    paintGlossSurface(
      canvas,
      Rect.fromCenter(
        center: Offset(
          at.clamp(bead * .7, math.max(bead * .7, size.width - bead * .7)),
          middle,
        ),
        width: bead,
        height: bead,
      ),
      GlossSurfaceDecoration.pearl(theme.colors),
      brightness: theme.colors.brightness,
      glaze: theme.glaze,
    );
  }

  @override
  bool shouldRepaint(_RodsPainter old) => true;
}
