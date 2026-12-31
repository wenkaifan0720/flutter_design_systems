import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/drift.dart';
import '../surface/sight.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A sign that something is loading.
///
/// With a [child] it is shown over that, which can't be used meanwhile.
///
/// ```dart
/// AntSpin(spinning: loads, child: const Films())
/// ```
///
/// {@category Feedback}
class AntSpin extends StatelessWidget {
  /// A spinner, over [child] if there is one.
  const AntSpin({
    super.key,
    this.size = AntSize.middle,
    this.spinning = true,
    this.description,
    this.semanticLabel,
    this.style,
    this.child,
  });

  /// The size: 14, 20 or 32; on a phone 20, 32 or 48.
  final AntSize size;

  /// Whether it is shown. Without it, only the [child] is there.
  final bool spinning;

  /// A text below it.
  final Widget? description;

  /// The name for a screen reader; "Loading" in the app's language when null.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.spinStyle].
  ///
  /// Uses only `iconColor` for the spinner, `foregroundColor` for the text and,
  /// without an `iconColor`, the spinner, and `textStyle`.
  final AntStyle? style;

  /// What is loading.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).spinStyle,
    ], const {});
    final c = part.colors;
    final own = part.isMobile ? c.textTertiary : c.primary.base;
    final ink = part.ink(own), mark = part.iconInk(own);
    final words = description;
    Widget sign() => RawProgress(
      value: null,
      semanticLabel:
          semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
      builder: (context, _) {
        final dots = part.isMobile
            ? AntRing(
                size: switch (size) {
                  AntSize.small => 20,
                  AntSize.middle => 32,
                  AntSize.large => 48,
                },
                color: mark,
              )
            : _Dots(
                size: switch (size) {
                  AntSize.small => part.metrics.controlHeightLarge * 0.35,
                  AntSize.middle => part.metrics.controlHeightLarge / 2,
                  AntSize.large => part.metrics.controlHeight,
                },
                color: mark,
              );
        if (words == null) return dots;
        return Column(
          mainAxisSize: MainAxisSize.min,
          spacing: part.metrics.sm,
          children: [
            dots,
            DefaultTextStyle(
              style: part.text(part.type.base, ink),
              child: words,
            ),
          ],
        );
      },
    );
    final under = child;
    if (under == null) return spinning ? sign() : const SizedBox.shrink();
    return Stack(
      alignment: Alignment.center,
      children: [
        ExcludeFocus(
          excluding: spinning,
          child: IgnorePointer(
            ignoring: spinning,
            child: AnimatedOpacity(
              opacity: spinning ? 0.5 : 1,
              duration: rawReduceMotionOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 300),
              child: under,
            ),
          ),
        ),
        if (spinning) Positioned.fill(child: Center(child: sign())),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<AntSize>('size', size))
      ..add(FlagProperty('spinning', value: spinning, ifFalse: 'still'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// Builds with a value that goes from 0 to 1 again and again. It stops while it
/// isn't visible, and is 0 with reduced motion.
class AntTurning extends StatefulWidget {
  /// Calls [builder] with the value.
  const AntTurning({super.key, required this.duration, required this.builder});

  /// The time from 0 to 1.
  final Duration duration;

  /// Builds the content for a value.
  final Widget Function(BuildContext context, double turn) builder;

  @override
  State<AntTurning> createState() => _AntTurningState();
}

class _AntTurningState extends State<AntTurning>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..addListener(_ran);
  bool _runs = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final runs = !rawReduceMotionOf(context) && AntSight.of(context);
    if (runs == _runs) return;
    _runs = runs;
    if (runs) {
      AntDrift.add(_look);
      _run.repeat();
    } else {
      AntDrift.remove(_look);
      _run.stop();
    }
  }

  bool get _inView => switch (context.findRenderObject()) {
    final RenderBox box => antInView(box),
    _ => false,
  };

  // It rests while it is scrolled away, and goes on when it is back.
  void _ran() {
    if (!_inView) _run.stop();
  }

  void _look(double ms) {
    if (!_run.isAnimating && _inView) _run.repeat();
  }

  @override
  void dispose() {
    AntDrift.remove(_look);
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _run,
    builder: (context, _) => widget.builder(context, _run.value),
  );
}

/// The spinner of a button that is loading.
class AntLoadingIcon extends StatelessWidget {
  /// A spinner in the size and the colour of the icons around it.
  const AntLoadingIcon({super.key});

  @override
  Widget build(BuildContext context) => AntTurning(
    duration: const Duration(seconds: 1),
    builder: (context, turn) => Transform.rotate(
      angle: turn * 2 * math.pi,
      child: const AntIcon(AntIcons.loadingOutlined),
    ),
  );
}

/// The three dots of a button that is loading on a phone.
class AntJumpingDots extends StatelessWidget {
  /// Dots in [color].
  const AntJumpingDots({super.key, required this.size, required this.color});

  /// The font size of the text they replace.
  final double size;

  /// The colour.
  final Color color;

  @override
  Widget build(BuildContext context) => AntTurning(
    duration: const Duration(seconds: 2),
    builder: (context, turn) => CustomPaint(
      size: Size(size * 2.5, size),
      painter: _Jumping(turn, color),
    ),
  );
}

class _Jumping extends CustomPainter {
  const _Jumping(this.turn, this.color);

  final double turn;
  final Color color;

  // Up, down past its place, and back, in the first four tenths of a turn.
  static double _place(double t) => switch (t) {
    < 0.1 => 16 - 10 * t / 0.1,
    < 0.3 => 6 + 20 * (t - 0.1) / 0.2,
    < 0.4 => 26 - 10 * (t - 0.3) / 0.1,
    _ => 16,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.height / 40;
    for (var i = 0; i < 3; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            (20 + i * 26) * k,
            _place((turn - i * 0.1) % 1) * k,
            8 * k,
            8 * k,
          ),
          Radius.circular(2 * k),
        ),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_Jumping old) => old.turn != turn || old.color != color;
}

// Four dots in a square that turns, each brighter in its time.
class _Dots extends StatelessWidget {
  const _Dots({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => AntTurning(
    // The square turns in 1.2 s, a dot takes 2 s to come and go: 6 s for both.
    duration: const Duration(seconds: 6),
    builder: (context, turn) => CustomPaint(
      size: Size.square(size),
      painter: _DotsPainter(turn * 6, color),
    ),
  );
}

class _DotsPainter extends CustomPainter {
  const _DotsPainter(this.seconds, this.color);

  final double seconds;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Each in a quarter of the square, less a gap of 2.
    final item = (size.width - 2) / 2;
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..rotate(math.pi / 4 + seconds / 1.2 * 2 * math.pi)
      ..translate(-size.width / 2, -size.height / 2);
    for (var i = 0; i < 4; i++) {
      final way = (seconds - i * 0.4) % 2;
      final lit = 0.3 + 0.7 * (way < 1 ? way : 2 - way);
      final right = i == 1 || i == 2, low = i >= 2;
      canvas.drawCircle(
        Offset(
          right ? size.width - item / 2 : item / 2,
          low ? size.height - item / 2 : item / 2,
        ),
        item / 2 * 0.75,
        Paint()..color = color.withValues(alpha: color.a * lit),
      );
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) =>
      old.seconds != seconds || old.color != color;
}

/// The spinner on a phone: an arc that turns, and grows and shrinks. With
/// reduced motion it stands still at its longest.
class AntRing extends StatelessWidget {
  /// A spinner in [color].
  const AntRing({super.key, required this.size, required this.color});

  /// The width and the height.
  final double size;

  /// The colour.
  final Color color;

  @override
  Widget build(BuildContext context) => AntTurning(
    duration: const Duration(milliseconds: 2400),
    builder: (context, turn) => CustomPaint(
      size: Size.square(size),
      painter: _RingPainter(rawReduceMotionOf(context) ? 0.5 : turn, color),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.turn, this.color);

  final double turn;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 32;
    // From 80 to 30 left open and back, of a way round of 94.
    final open = 80 - 50 * (turn < 0.5 ? turn * 2 : 2 - turn * 2);
    canvas.drawArc(
      (Offset.zero & size).deflate(k),
      turn * 3 * 2 * math.pi,
      (1 - open / (30 * math.pi)) * 2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * k
        ..strokeCap = StrokeCap.square
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.turn != turn || old.color != color;
}
