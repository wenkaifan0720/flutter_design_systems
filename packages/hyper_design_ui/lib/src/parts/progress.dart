import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart' show HyperTurning;
import 'common.dart';
import 'slider.dart';

/// A progress bar. Without a [value] it shows only that something is going on.
///
/// {@category Feedback}
class HyperProgressBar extends StatelessWidget {
  /// A bar with [value], from 0 to 1.
  const HyperProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.style,
  });

  /// How much is done, from 0 to 1; null if it isn't known.
  final double? value;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.progressStyle]: the bar
  /// ([HyperStyle.backgroundColor]), and the height of the bar as the smallest
  /// size.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: value,
    semanticLabel: semanticLabel,
    builder: (context, details) {
      final part = HyperPart(context, [
        style,
        HyperTheme.of(context).progressStyle,
      ], const {});
      final height = part.look.minimumSize?.height ?? 6;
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
    HyperPart part,
    double height,
    double? fraction,
  ) {
    Widget from(double start, double end) => HyperValueTrack(
      part: part,
      start: start,
      fraction: end,
      thickness: height,
    );
    final still = rawReduceMotionOf(context);
    if (fraction != null) {
      return HyperSprung(
        value: fraction,
        motion: HyperMotion.fold,
        builder: (context, value, _) => from(0, value.clamp(0.0, 1.0)),
      );
    }
    if (still) return from(0.3, 0.7);
    return RawLoopBuilder(
      time: const Duration(milliseconds: 1250),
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// A ring that shows that something is loading.
///
/// {@category Feedback}
class HyperSpinner extends StatelessWidget {
  /// A ring [size] wide.
  const HyperSpinner({
    super.key,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Its width.
  final double size;

  /// The name for a screen reader; null is "Loading" in the app's language.
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.progressStyle]: the colour of the ring
  /// ([HyperStyle.foregroundColor]).
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: null,
    semanticLabel:
        semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
    builder: (context, _) {
      final part = HyperPart(context, [
        style,
        HyperTheme.of(context).progressStyle,
      ], const {});
      return HyperTurning(
        size: size,
        color: part.look.foregroundColor ?? part.colors.inkMuted,
      );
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
