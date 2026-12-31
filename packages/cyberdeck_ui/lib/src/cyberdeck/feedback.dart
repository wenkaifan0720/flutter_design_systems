/// Messages and loading: [CyberdeckBanner], [CyberdeckEmptyState],
/// [CyberdeckSpinner], [CyberdeckSkeleton] and [CyberdeckStatusView].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cut.dart';
import 'label.dart';
import 'lists.dart' show CyberdeckTagTone;
import 'theme.dart';

/// What a [CyberdeckStatusView] says.
enum CyberdeckStatusKind {
  /// Something is loading.
  loading,

  /// Something has failed.
  error,

  /// Something is done.
  success,

  /// There is nothing to show yet.
  empty,
}

/// A message in the page, with an optional button and a button that closes it.
///
/// ```dart
/// const CyberdeckBanner(title: Text('Offline'), message: Text('Showing cached books.'), tone: CyberdeckTagTone.warning)
/// ```
class CyberdeckBanner extends StatelessWidget {
  /// A banner with [message].
  const CyberdeckBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = CyberdeckTagTone.info,
    this.action,
    this.onDismiss,
    this.style,
  });

  /// A short title above the message. A [Text] is written in capitals.
  final Widget? title;

  /// The message.
  final Widget message;

  /// What it means; it decides the colour.
  final CyberdeckTagTone tone;

  /// A button in the message.
  final Widget? action;

  /// Called when the close button is pressed; null shows none.
  final VoidCallback? onDismiss;

  /// Its style, over [CyberdeckThemeData.bannerStyle] and
  /// [CyberdeckThemeData.cardStyle]. Also uses `iconSize`.
  final CyberdeckStyle? style;

  Color _toneInk(CyberdeckColors c) => switch (tone) {
    CyberdeckTagTone.neutral => c.edge,
    CyberdeckTagTone.info => c.info,
    CyberdeckTagTone.success => c.success,
    CyberdeckTagTone.warning => c.warning,
    CyberdeckTagTone.danger => c.danger,
    CyberdeckTagTone.fill => c.fillEdge,
  };

  RawGlyph _toneGlyph() => switch (tone) {
    CyberdeckTagTone.neutral => RawGlyph.info,
    CyberdeckTagTone.info => RawGlyph.info,
    CyberdeckTagTone.success => RawGlyph.success,
    CyberdeckTagTone.warning => RawGlyph.warning,
    CyberdeckTagTone.danger => RawGlyph.error,
    CyberdeckTagTone.fill => CyberdeckGlyph.signal,
  };

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([
      style,
      theme.bannerStyle,
      theme.cardStyle,
    ], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final accent = _toneInk(c);
    final own = layered.textStyle;
    final words = RawWidgetsLocalizations.of(context);
    return cyberdeckSized(
      layered,
      Semantics(
        liveRegion:
            tone == CyberdeckTagTone.danger || tone == CyberdeckTagTone.warning,
        container: true,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: layered.backgroundColor ?? c.surface,
            shape: cyberdeckEdged(
              border,
              layered.side,
              color: layered.sideColor ?? accent,
              width: theme.stroke,
            ),
          ),
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: border, textDirection: dir),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ColoredBox(
                    color: accent,
                    child: const SizedBox(width: CyberdeckMetrics.toastBar),
                  ),
                  Expanded(
                    child: Padding(
                      padding:
                          layered.padding(dir) ??
                          const EdgeInsets.all(CyberdeckSpacing.regular),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          cyberdeckGlyph(
                            context,
                            _toneGlyph(),
                            size: layered.iconSize ?? 18,
                            color: accent,
                          ),
                          const SizedBox(width: CyberdeckSpacing.medium),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (title != null)
                                  cyberdeckText(
                                    context,
                                    title!,
                                    caps: true,
                                    inherit: false,
                                    style: cyberdeckTextOf(
                                      cyberdeckLabelStyle(
                                        context,
                                        theme.textTheme.label.copyWith(
                                          color: c.text,
                                        ),
                                      ),
                                      own,
                                    ),
                                  ),
                                cyberdeckText(
                                  context,
                                  message,
                                  style: cyberdeckTextOf(
                                    theme.textTheme.body.copyWith(
                                      color:
                                          layered.foregroundColor ??
                                          c.textMuted,
                                    ),
                                    own,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (action != null) ...[
                            const SizedBox(width: CyberdeckSpacing.small),
                            action!,
                          ],
                          if (onDismiss != null) ...[
                            const SizedBox(width: CyberdeckSpacing.tight),
                            CyberdeckIconButton(
                              icon: cyberdeckGlyph(context, RawGlyph.close),
                              semanticLabel: words.closeButtonLabel,
                              onPressed: onDismiss,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('message', message))
      ..add(EnumProperty<CyberdeckTagTone>('tone', tone));
  }
}

/// What a page or a list shows while it has nothing, with an optional button.
///
/// ```dart
/// const CyberdeckEmptyState(title: Text('No books match'), message: Text('Clear the filter to see your shelf.'))
/// ```
class CyberdeckEmptyState extends StatelessWidget {
  /// An empty state with [title].
  const CyberdeckEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.action,
    this.style,
  });

  /// What is missing. A [Text] is written in capitals.
  final Widget title;

  /// What somebody can do about it.
  final Widget? message;

  /// The icon above the title.
  final Widget? icon;

  /// A button, such as "Add".
  final Widget? action;

  /// Its style, over [CyberdeckThemeData.emptyStateStyle] and
  /// [CyberdeckThemeData.cardStyle]. Also uses `iconColor` and `iconSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([
      style,
      theme.emptyStateStyle,
      theme.cardStyle,
    ], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.large,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final own = layered.textStyle;
    final side = layered.side;
    return cyberdeckSized(
      layered,
      DecoratedBox(
        decoration: ShapeDecoration(
          color: layered.backgroundColor ?? c.surface,
          shape: border,
        ),
        child: CustomPaint(
          foregroundPainter: _DashedBorderPainter(
            border: border,
            color: side?.color ?? layered.sideColor ?? c.edge,
            strokeWidth: side?.width ?? theme.stroke * 1.5,
            direction: dir,
          ),
          child: Padding(
            padding:
                layered.padding(dir) ??
                const EdgeInsets.all(CyberdeckSpacing.extraLarge),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                IconTheme.merge(
                  data: IconThemeData(
                    size: layered.iconSize ?? 28,
                    color:
                        layered.iconColor ??
                        layered.foregroundColor ??
                        cyberdeckRailColor(c),
                  ),
                  child: icon ?? cyberdeckGlyph(context, CyberdeckGlyph.empty),
                ),
                const SizedBox(height: CyberdeckSpacing.medium),
                Semantics(
                  header: true,
                  child: cyberdeckText(
                    context,
                    title,
                    caps: true,
                    inherit: false,
                    textAlign: TextAlign.center,
                    style: cyberdeckTextOf(
                      cyberdeckLabelStyle(context, theme.textTheme.heading),
                      own,
                    ),
                  ),
                ),
                if (message != null) ...[
                  const SizedBox(height: CyberdeckSpacing.small),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: cyberdeckText(
                      context,
                      message!,
                      textAlign: TextAlign.center,
                      style: cyberdeckTextOf(theme.textTheme.secondary, own),
                    ),
                  ),
                ],
                if (action != null) ...[
                  const SizedBox(height: CyberdeckSpacing.regular),
                  action!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('title', title));
  }
}

/// A spinner, for something that is loading. It stands still when the system
/// asks for reduced motion.
///
/// ```dart
/// const CyberdeckSpinner()
/// ```
class CyberdeckSpinner extends StatelessWidget {
  /// A spinner with the width [size].
  const CyberdeckSpinner({
    super.key,
    this.size = 28,
    this.color,
    this.semanticLabel,
    this.style,
  }) : assert(size > 0);

  /// Its width.
  final double size;

  /// Its colour; null takes [CyberdeckColors.fill] in dark mode and
  /// [CyberdeckColors.fillEdge] in light mode.
  final Color? color;

  /// The name for a screen reader; null says that it is loading, in the app's
  /// language.
  final String? semanticLabel;

  /// Its style, over [CyberdeckThemeData.spinnerStyle] and
  /// [CyberdeckThemeData.progressStyle]. The width of `side` is how thick it
  /// is. Uses only `foregroundColor`, `sideColor`, `side`, `minimumSize`,
  /// `maximumSize` and `fixedSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.spinnerStyle,
      theme.progressStyle,
    ], const {});
    final ink =
        color ??
        layered.foregroundColor ??
        (c.brightness == Brightness.dark ? c.fill : c.fillEdge);
    final label =
        semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel;
    return cyberdeckSized(
      layered,
      Semantics(
        label: label,
        child: SizedBox.square(
          dimension: size,
          child: RawLoopBuilder(
            time: const Duration(milliseconds: 960),
            running: !rawReduceMotionOf(context),
            steps: 8,
            builder: (context, turn, _) => CustomPaint(
              painter: _OctagonSpinnerPainter(
                step: (turn * 8).round(),
                activeColor: ink,
                trackColor: layered.sideColor ?? c.rule,
                strokeWidth: layered.side?.width,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('size', size, defaultValue: 28));
  }
}

class _OctagonSpinnerPainter extends CustomPainter {
  const _OctagonSpinnerPainter({
    required this.step,
    required this.activeColor,
    required this.trackColor,
    this.strokeWidth,
  });

  final int step;
  final Color activeColor;
  final Color trackColor;
  final double? strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outer = math.min(size.width, size.height) / 2 - 1;
    final inner = outer * 0.56;
    // By default 22% of the radius, kept between 2 and 4 px; a side's width
    // as given.
    final stroke = strokeWidth ?? (outer * 0.22).clamp(2.0, 4.0);
    for (var i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4) - math.pi / 2;
      final dist = (step - i + 8) % 8;
      final alpha = dist == 0
          ? 1.0
          : dist == 1
          ? 0.72
          : dist == 2
          ? 0.44
          : 0.0;
      final paint = Paint()
        ..color = alpha > 0
            ? Color.alphaBlend(activeColor.withValues(alpha: alpha), trackColor)
            : trackColor
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawLine(
        Offset(
          center.dx + math.cos(angle) * inner,
          center.dy + math.sin(angle) * inner,
        ),
        Offset(
          center.dx + math.cos(angle) * outer,
          center.dy + math.sin(angle) * outer,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_OctagonSpinnerPainter old) =>
      old.step != step ||
      old.activeColor != activeColor ||
      old.trackColor != trackColor;
}

/// A grey block in the place of something that is still loading.
///
/// ```dart
/// const CyberdeckSkeleton(width: 180, height: 18)
/// ```
class CyberdeckSkeleton extends StatelessWidget {
  /// A block of [width] by [height].
  const CyberdeckSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.style,
  });

  /// Its width; null fills the space, or is 160 in a [Row].
  final double? width;

  /// Its height.
  final double height;

  /// Its style, over [CyberdeckThemeData.skeletonStyle] and
  /// [CyberdeckThemeData.cardStyle]. Doesn't use `foregroundColor`,
  /// `sideColor`, `padding` and `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final still = rawReduceMotionOf(context);
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.skeletonStyle,
      theme.cardStyle,
    ], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.extraSmall,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    return cyberdeckSized(
      layered,
      ExcludeSemantics(
        child: RawLoopBuilder(
          time: const Duration(milliseconds: 1200),
          running: !still,
          reverse: true,
          builder: (context, pulse, _) {
            final color =
                layered.backgroundColor ??
                Color.lerp(
                  c.well,
                  c.rule,
                  0.35 + (still ? 0.5 : pulse) * 0.45,
                )!;
            return LimitedBox(
              maxWidth: width ?? 160,
              child: SizedBox(
                width: width ?? double.infinity,
                height: height,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: color,
                    shape: layered.side == null
                        ? border
                        : border.copyWith(side: layered.side),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: 16));
  }
}

/// A card that says that something is loading, has failed, is done or is empty.
///
/// ```dart
/// const CyberdeckStatusView(kind: CyberdeckStatusKind.success, title: Text('Sync complete'), message: Text('All 6 books are up to date.'))
/// ```
class CyberdeckStatusView extends StatelessWidget {
  /// A card for [kind] with [title].
  const CyberdeckStatusView({
    super.key,
    required this.kind,
    required this.title,
    this.message,
    this.action,
    this.style,
  });

  /// What it says; it decides the icon and the colour.
  final CyberdeckStatusKind kind;

  /// The title. A [Text] is written in capitals.
  final Widget title;

  /// More text below the title.
  final Widget? message;

  /// A button, such as "Try again".
  final Widget? action;

  /// Its style, over [CyberdeckThemeData.statusViewStyle] and
  /// [CyberdeckThemeData.cardStyle]. Also uses `iconSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.statusViewStyle,
      theme.cardStyle,
    ], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.large,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final own = layered.textStyle;
    final glyph = layered.iconSize ?? 32;
    final accent = switch (kind) {
      CyberdeckStatusKind.loading => cyberdeckRailColor(c),
      CyberdeckStatusKind.error => c.danger,
      CyberdeckStatusKind.success => c.success,
      CyberdeckStatusKind.empty => c.edge,
    };
    final visual = switch (kind) {
      CyberdeckStatusKind.loading => CyberdeckSpinner(size: glyph),
      CyberdeckStatusKind.error => cyberdeckGlyph(
        context,
        RawGlyph.error,
        size: glyph,
        color: layered.foregroundColor ?? c.danger,
      ),
      CyberdeckStatusKind.success => cyberdeckGlyph(
        context,
        RawGlyph.success,
        size: glyph,
        color: layered.foregroundColor ?? c.success,
      ),
      CyberdeckStatusKind.empty => cyberdeckGlyph(
        context,
        CyberdeckGlyph.empty,
        size: glyph,
        color: layered.foregroundColor ?? c.textMuted,
      ),
    };
    return cyberdeckSized(
      layered,
      DecoratedBox(
        decoration: ShapeDecoration(
          color: layered.backgroundColor ?? c.surface,
          shape: cyberdeckEdged(
            border,
            layered.side,
            color: layered.sideColor ?? accent,
            width: theme.stroke,
          ),
        ),
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.all(CyberdeckSpacing.large),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              visual,
              const SizedBox(height: CyberdeckSpacing.medium),
              Semantics(
                header: true,
                child: cyberdeckText(
                  context,
                  title,
                  caps: true,
                  inherit: false,
                  textAlign: TextAlign.center,
                  style: cyberdeckTextOf(
                    cyberdeckLabelStyle(context, theme.textTheme.heading),
                    own,
                  ),
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: CyberdeckSpacing.small),
                cyberdeckText(
                  context,
                  message!,
                  textAlign: TextAlign.center,
                  style: cyberdeckTextOf(theme.textTheme.secondary, own),
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: CyberdeckSpacing.regular),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<CyberdeckStatusKind>('kind', kind))
      ..add(DiagnosticsProperty<Widget>('title', title));
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.border,
    required this.color,
    required this.strokeWidth,
    required this.direction,
  });

  final OutlinedBorder border;
  final Color color;
  final double strokeWidth;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final path = border.getOuterPath(
      Offset.zero & size,
      textDirection: direction,
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    const dash = 8.0;
    const gap = 5.0;
    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final end = math.min(dist + dash, metric.length);
        canvas.drawPath(metric.extractPath(dist, end), paint);
        dist += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.border != border ||
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.direction != direction;
}
