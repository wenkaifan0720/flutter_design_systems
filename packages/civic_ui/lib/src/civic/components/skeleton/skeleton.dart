import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// Grey shapes in the place of content that is loading.
///
/// Build [child] from [CivicSkeletonBlock] and [CivicSkeletonText], in the
/// layout of the content. For a whole page, use a [CivicLoadingState].
///
/// ```dart
/// const CivicSkeleton(
///   child: Row(
///     spacing: 16,
///     children: [
///       CivicSkeletonBlock(width: 48, height: 48, circle: true),
///       Expanded(child: CivicSkeletonText(lines: 2)),
///     ],
///   ),
/// )
/// ```
class CivicSkeleton extends StatelessWidget {
  /// Shapes for content that is loading.
  const CivicSkeleton({
    super.key,
    required this.child,
    this.semanticLabel,
    this.style,
  });

  /// The shapes, in the layout of the content.
  final Widget child;

  /// The name for a screen reader; "Loading" in the app's language when null.
  final String? semanticLabel;

  /// Its style, over [CivicThemeData.skeletonStyle].
  ///
  /// Uses only `fill`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final still = RawMotionPolicy.of(context).reduceMotion;
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.skeletonStyle], const {});
    return Semantics(
      container: true,
      role: SemanticsRole.loadingSpinner,
      label: semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
      excludeSemantics: true,
      child: _SkeletonFill(
        color: so.backgroundColor ?? _wash(t),
        child: RawLoopBuilder(
          time: const Duration(milliseconds: 1400),
          running: !still,
          reverse: true,
          builder: (context, fade, child) => Opacity(
            opacity: still ? 1 : 1 - 0.45 * Curves.easeInOut.transform(fade),
            child: child,
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _SkeletonFill extends InheritedWidget {
  const _SkeletonFill({required this.color, required super.child});

  final Color color;

  @override
  bool updateShouldNotify(_SkeletonFill old) => old.color != color;
}

Color _wash(CivicThemeData t) =>
    t.textPrimary.withValues(alpha: t.isDark ? 0.16 : 0.12);

Color _fillOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_SkeletonFill>()?.color ??
    _wash(context.civicTheme);

/// A grey shape in a [CivicSkeleton], for a picture or a button.
///
/// ```dart
/// const CivicSkeletonBlock(height: 120)
/// ```
class CivicSkeletonBlock extends StatelessWidget {
  /// A grey shape.
  const CivicSkeletonBlock({
    super.key,
    this.width,
    required this.height,
    this.circle = false,
  });

  /// The width; null fills the space, or is 160 in a [Row].
  final double? width;

  /// The height.
  final double height;

  /// Whether it is a circle.
  final bool circle;

  @override
  Widget build(BuildContext context) => LimitedBox(
    maxWidth: width ?? 160,
    child: SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _fillOf(context),
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle
              ? null
              : BorderRadius.circular(
                  context.civicTheme.shapeScheme.corners.small,
                ),
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('height', height))
      ..add(FlagProperty('circle', value: circle, ifTrue: 'circle'));
  }
}

/// Grey lines in a [CivicSkeleton], for a text.
///
/// ```dart
/// const CivicSkeletonText(lines: 3)
/// ```
class CivicSkeletonText extends StatelessWidget {
  /// Grey lines for a text.
  const CivicSkeletonText({super.key, this.lines = 3}) : assert(lines > 0);

  /// The number of lines.
  final int lines;

  @override
  Widget build(BuildContext context) {
    final body = context.civicText.body;
    final scaler = MediaQuery.textScalerOf(context);
    final size = scaler.scale(body.fontSize ?? 18);
    final line = size * (body.height ?? 1.3);
    return LimitedBox(
      maxWidth: 160,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < lines; i++)
            Padding(
              padding: EdgeInsets.symmetric(vertical: (line - size * 0.7) / 2),
              child: FractionallySizedBox(
                widthFactor: i == lines - 1 && lines > 1 ? 0.6 : 1,
                child: CivicSkeletonBlock(height: size * 0.7),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('lines', lines, defaultValue: 3));
  }
}
