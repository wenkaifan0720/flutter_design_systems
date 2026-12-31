import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/motion.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// A text that is still being written, such as live captions or an answer. Give
/// it the whole text so far each time; new words appear letter by letter.
///
/// Use one for every paragraph, so that a long text stays fast. A screen reader
/// isn't told about new words; announce the start and the end yourself.
///
/// ```dart
/// PixelArrivingText('The first train leaves at ', done: false)
/// ```
class PixelArrivingText extends StatelessWidget {
  /// The [text] so far.
  PixelArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// The [span] so far, with styles and links.
  const PixelArrivingText.rich(
    this.span, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  });

  /// The whole text so far.
  final InlineSpan span;

  /// Whether the text is complete.
  final bool done;

  /// Whether the first words are animated too, for a paragraph that follows
  /// another.
  final bool isNew;

  /// The text style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [PixelThemeData.arrivingTextStyle].
  ///
  /// Uses only `motion`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final layered = RawStyleOf([style, theme.arrivingTextStyle], const {});
    return PixelDeviceBox(
      style: textStyle,
      child: _Blinking(
        running: !done,
        motion: theme.motion,
        builder: (context, shown) => RawArrivingText(
          span,
          done: done,
          isNew: isNew,
          style: textStyle,
          motion:
              layered.motion ??
              RawMotion.timed(duration: theme.motion.frames(3)),
          painter: _Typing(
            PixelGrid.of(context).unit,
            shown ? theme.colors.text : null,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<InlineSpan>('span', span))
      ..add(FlagProperty('done', value: done, ifFalse: 'arriving'))
      ..add(FlagProperty('isNew', value: isNew, ifTrue: 'new'))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>('style', style, defaultValue: null),
      );
  }
}

// Whether the triangle shows: four frames on, four off, and always under Reduce Motion.
class _Blinking extends StatelessWidget {
  const _Blinking({
    required this.running,
    required this.motion,
    required this.builder,
  });

  final bool running;
  final PixelMotion motion;
  final Widget Function(BuildContext context, bool shown) builder;

  @override
  Widget build(BuildContext context) {
    final blinks = running && !PixelMotion.reducedIn(context);
    return RawLoopBuilder(
      time: motion.frames(8),
      steps: 2,
      running: blinks,
      builder: (context, beat, _) =>
          builder(context, running && (!blinks || beat < .5)),
    );
  }
}

// Words written letter by letter, and the triangle after them in [mark].
class _Typing extends RawArrivalPainter {
  const _Typing(this.unit, this.mark);

  /// An art pixel, in the unit of the text.
  final double unit;
  final Color? mark;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final box = arrival.box.inflate(3 * unit);
    final wide =
        (box.width * arrival.presence.clamp(0.0, 1.0) / unit).ceil() * unit;
    canvas
      ..save()
      ..clipRect(
        arrival.textDirection == TextDirection.rtl
            ? Rect.fromLTRB(box.right - wide, box.top, box.right, box.bottom)
            : Rect.fromLTRB(box.left, box.top, box.left + wide, box.bottom),
        doAntiAlias: false,
      );
    arrival.paint();
    canvas.restore();
  }

  @override
  void paintEnd(Canvas canvas, Rect after, TextDirection textDirection) {
    final color = mark;
    if (color == null) return;
    // As many pixels to a dot of it as the letters have to one of theirs.
    final dot =
        math.max(1, (after.height / unit / PixelFace.ten.line).floor()) * unit;
    final x = textDirection == TextDirection.rtl
        ? after.right - 7 * dot
        : after.left + 2 * dot;
    final left = (x / unit).round() * unit;
    final top = ((after.center.dy + dot) / unit).round() * unit;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    for (var row = 0; row < 3; row++) {
      canvas.drawRect(
        Rect.fromLTWH(
          left + row * dot,
          top + row * dot,
          (5 - 2 * row) * dot,
          dot,
        ),
        paint,
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      other is _Typing && other.unit == unit && other.mark == mark;

  @override
  int get hashCode => Object.hash(unit, mark);
}
