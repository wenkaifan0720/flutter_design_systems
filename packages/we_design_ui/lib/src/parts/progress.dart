import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/sight.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'ground.dart';
import 'ring.dart';

/// A bar that shows how far some work is.
///
/// When [value] is null, it moves without an end.
///
/// {@category Feedback}
class WeProgressBar extends StatelessWidget {
  /// A bar with [value].
  const WeProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.style,
  });

  /// How much is done, from 0 to 1; null when that isn't known.
  final double? value;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WeThemeData.progressStyle]. `backgroundColor` is for the
  /// filled part, and the height of `minimumSize` is the thickness.
  ///
  /// Uses only these.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: value,
    semanticLabel: semanticLabel,
    builder: (context, details) {
      final part = WePart(context, [
        style,
        WeTheme.of(context).progressStyle,
      ], const {});
      final height = part.look.minimumSize?.height ?? 3;
      return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: part.look.minimumSize?.width ?? 40,
          minHeight: height,
          maxHeight: height,
        ),
        child: _bar(context, part, height, details.fraction),
      );
    },
  );

  Widget _bar(
    BuildContext context,
    WePart part,
    double height,
    double? fraction,
  ) {
    final c = part.colors;
    Widget from(double start, double end) => CustomPaint(
      size: Size(double.infinity, height),
      painter: _LinePainter(
        start,
        end,
        on: part.look.backgroundColor ?? c.accent,
        off: WeGround.isCard(context) ? c.page : c.line,
        fromRight: part.direction == TextDirection.rtl,
      ),
    );
    final still = rawReduceMotionOf(context);
    if (fraction != null) {
      return TweenAnimationBuilder<double>(
        tween: Tween(end: fraction),
        duration: still ? Duration.zero : weSlow,
        curve: weEase,
        builder: (context, value, _) => from(0, value),
      );
    }
    if (still) return from(0.3, 0.7);
    return RawLoopBuilder(
      time: const Duration(milliseconds: 1500),
      running: WeSight.of(context),
      builder: (context, run, _) {
        final head = Curves.easeInOut.transform(run) * 1.4;
        return from((head - 0.4).clamp(0.0, 1.0), head.clamp(0.0, 1.0));
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, ifNull: 'unknown'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

// A line with square ends, filled from [start] to [end].
class _LinePainter extends CustomPainter {
  const _LinePainter(
    this.start,
    this.end, {
    required this.on,
    required this.off,
    required this.fromRight,
  });

  final double start, end;
  final Color on, off;
  final bool fromRight;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    canvas.drawRect(Offset.zero & size, paint..color = off);
    final from = (fromRight ? 1 - end : start) * size.width;
    canvas.drawRect(
      Rect.fromLTWH(from, 0, (end - start) * size.width, size.height),
      paint..color = on,
    );
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.start != start ||
      old.end != end ||
      old.on != on ||
      old.off != off ||
      old.fromRight != fromRight;
}

/// A turning ring for work that takes an unknown time.
///
/// {@category Feedback}
class WeSpinner extends StatelessWidget {
  /// A ring.
  const WeSpinner({super.key, this.size = 20, this.semanticLabel, this.style});

  /// The width.
  final double size;

  /// The name for a screen reader; "Loading" in the app's language when null.
  final String? semanticLabel;

  /// Its style, over [WeThemeData.progressStyle].
  ///
  /// Uses only `iconColor`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: null,
    semanticLabel:
        semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
    builder: (context, _) {
      final part = WePart(context, [
        style,
        WeTheme.of(context).progressStyle,
      ], const {});
      return WeRing(size: size, color: part.iconInk(part.colors.inkMuted));
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('size', size, defaultValue: 20.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
