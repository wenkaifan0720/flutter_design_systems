/// Cyberdeck's feedback parts: [CyberdeckBanner], [CyberdeckEmptyState],
/// [CyberdeckSpinner], [CyberdeckSkeleton], and [CyberdeckStatusView].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'button.dart';
import 'cut.dart';
import 'label.dart';
import 'lists.dart' show CyberdeckTagTone;
import 'theme.dart';

/// The kind of state a [CyberdeckStatusView] presents.
enum CyberdeckStatusKind {
  /// Work in progress, showing a [CyberdeckSpinner].
  loading,

  /// Something failed, in the danger ink with an optional retry action.
  error,

  /// Action succeeded, in the success ink.
  success,

  /// Nothing to display yet, in neutral inks.
  empty,
}

/// An inline alert banner: a cut panel with a solid tone bar at its reading
/// start, an icon, [title]/[message], an optional [action], and an optional
/// dismiss button. Reads [CyberdeckThemeData.cardStyle].
///
/// ```dart
/// const CyberdeckBanner(title: 'Offline', message: 'Showing cached books.', tone: CyberdeckTagTone.warning)
/// ```
class CyberdeckBanner extends StatelessWidget {
  /// A banner showing [message] and optional [title].
  const CyberdeckBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = CyberdeckTagTone.info,
    this.action,
    this.onDismiss,
    this.style,
  });

  /// Short heading above [message].
  final String? title;

  /// Body text explaining the status.
  final String message;

  /// Semantic status tone.
  final CyberdeckTagTone tone;

  /// Optional inline action control.
  final Widget? action;

  /// Called when the close button is pressed; null omits the button.
  final VoidCallback? onDismiss;

  /// Overrides, over [CyberdeckThemeData.cardStyle].
  final CyberdeckStyle? style;

  Color _toneInk(CyberdeckColors c) => switch (tone) {
    CyberdeckTagTone.neutral => c.edge,
    CyberdeckTagTone.info => c.info,
    CyberdeckTagTone.success => c.success,
    CyberdeckTagTone.warning => c.warning,
    CyberdeckTagTone.danger => c.danger,
    CyberdeckTagTone.fill => c.fillEdge,
  };

  IconData _toneIcon() => switch (tone) {
    CyberdeckTagTone.neutral => LucideIcons.info,
    CyberdeckTagTone.info => LucideIcons.info,
    CyberdeckTagTone.success => LucideIcons.circleCheck,
    CyberdeckTagTone.warning => LucideIcons.triangleAlert,
    CyberdeckTagTone.danger => LucideIcons.circleAlert,
    CyberdeckTagTone.fill => LucideIcons.zap,
  };

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([style, theme.cardStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
    );
    final accent = _toneInk(c);
    final words = RawWidgetsLocalizations.of(context);
    return Semantics(
      liveRegion:
          tone == CyberdeckTagTone.danger || tone == CyberdeckTagTone.warning,
      container: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: layered.fill ?? c.surface,
          shape: border.copyWith(
            side: BorderSide(
              color: layered.edge ?? accent,
              width: theme.stroke,
            ),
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
                    padding: const EdgeInsets.all(CyberdeckSpacing.regular),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(_toneIcon(), size: 18, color: accent),
                        const SizedBox(width: CyberdeckSpacing.medium),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (title != null)
                                DefaultTextStyle(
                                  style: cyberdeckLabelStyle(
                                    context,
                                    theme.textTheme.label.copyWith(
                                      color: c.ink,
                                    ),
                                  ),
                                  child: cyberdeckCaps(context, Text(title!)),
                                ),
                              Text(
                                message,
                                style: theme.textTheme.body.copyWith(
                                  color: layered.foreground ?? c.inkMuted,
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
                            icon: const Icon(LucideIcons.x),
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
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(StringProperty('message', message))
      ..add(EnumProperty<CyberdeckTagTone>('tone', tone));
  }
}

/// An empty state panel drawn as a dashed chamfered schematic frame with a
/// glyph, condensed [title], supporting [message], and optional [action].
///
/// ```dart
/// const CyberdeckEmptyState(title: 'No books match', message: 'Clear the filter to see your shelf.')
/// ```
class CyberdeckEmptyState extends StatelessWidget {
  /// An empty state reading [title].
  const CyberdeckEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = const Icon(LucideIcons.inbox),
    this.action,
    this.style,
  });

  /// Short heading.
  final String title;

  /// Supporting explanation.
  final String? message;

  /// The schematic icon above the title: any widget, sized and inked by
  /// the state's `IconTheme`.
  final Widget icon;

  /// Optional call-to-action button.
  final Widget? action;

  /// Overrides, over [CyberdeckThemeData.cardStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([style, theme.cardStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.large,
      corners: layered.corners,
      shape: layered.shape,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: layered.fill ?? c.surface,
        shape: border,
      ),
      child: CustomPaint(
        foregroundPainter: _DashedBorderPainter(
          border: border,
          color: layered.edge ?? c.edge,
          strokeWidth: theme.stroke * 1.5,
          direction: dir,
        ),
        child: Padding(
          padding: const EdgeInsets.all(CyberdeckSpacing.extraLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              IconTheme.merge(
                data: IconThemeData(size: 28, color: cyberdeckRailColor(c)),
                child: icon,
              ),
              const SizedBox(height: CyberdeckSpacing.medium),
              DefaultTextStyle(
                style: cyberdeckLabelStyle(context, theme.textTheme.heading),
                textAlign: TextAlign.center,
                child: Semantics(
                  header: true,
                  child: cyberdeckCaps(context, Text(title)),
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: CyberdeckSpacing.small),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.secondary,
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
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('title', title));
  }
}

/// A stepped 8-segment octagonal telemetry spinner. Stops rotating under
/// Reduce Motion while remaining readable. Reads
/// [CyberdeckThemeData.progressStyle].
///
/// ```dart
/// const CyberdeckSpinner()
/// ```
class CyberdeckSpinner extends StatefulWidget {
  /// A spinner of diameter [size].
  const CyberdeckSpinner({
    super.key,
    this.size = 28,
    this.color,
    this.semanticLabel,
    this.style,
  }) : assert(size > 0);

  /// Outer square side in logical pixels.
  final double size;

  /// Segment ink; defaults to [CyberdeckColors.fill] in night or
  /// [CyberdeckColors.fillEdge] by day.
  final Color? color;

  /// Screen-reader label; defaults to localized loading text.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.progressStyle].
  final CyberdeckStyle? style;

  @override
  State<CyberdeckSpinner> createState() => _CyberdeckSpinnerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('size', size, defaultValue: 28));
  }
}

class _CyberdeckSpinnerState extends State<CyberdeckSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 960),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (rawReduceMotionOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([widget.style, theme.progressStyle], const {});
    final ink =
        widget.color ??
        layered.foreground ??
        (c.brightness == Brightness.dark ? c.fill : c.fillEdge);
    final label =
        widget.semanticLabel ??
        RawWidgetsLocalizations.of(context).loadingLabel;
    return Semantics(
      label: label,
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: _OctagonSpinnerPainter(
              step: (_controller.value * 8).floor() % 8,
              activeColor: ink,
              trackColor: c.rule,
            ),
          ),
        ),
      ),
    );
  }
}

class _OctagonSpinnerPainter extends CustomPainter {
  const _OctagonSpinnerPainter({
    required this.step,
    required this.activeColor,
    required this.trackColor,
  });

  final int step;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outer = math.min(size.width, size.height) / 2 - 1;
    final inner = outer * 0.56;
    final stroke = (outer * 0.22).clamp(2.0, 4.0);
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

/// A chamfered loading placeholder block with a subtle linear pulse that
/// holds still under Reduce Motion.
///
/// ```dart
/// const CyberdeckSkeleton(width: 180, height: 18)
/// ```
class CyberdeckSkeleton extends StatefulWidget {
  /// A skeleton block sized [width] by [height].
  const CyberdeckSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.style,
  });

  /// Block width; null fills available width.
  final double? width;

  /// Block height in logical pixels.
  final double height;

  /// Overrides, over [CyberdeckThemeData.cardStyle].
  final CyberdeckStyle? style;

  @override
  State<CyberdeckSkeleton> createState() => _CyberdeckSkeletonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: 16));
  }
}

class _CyberdeckSkeletonState extends State<CyberdeckSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (rawReduceMotionOf(context)) {
      _pulse.stop();
      _pulse.value = 0.5;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([widget.style, theme.cardStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.extraSmall,
      corners: layered.corners,
      shape: layered.shape,
    );
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) {
          final color =
              layered.fill ??
              Color.lerp(c.well, c.rule, 0.35 + _pulse.value * 0.45)!;
          return SizedBox(
            width: widget.width ?? double.infinity,
            height: widget.height,
            child: DecoratedBox(
              decoration: ShapeDecoration(color: color, shape: border),
            ),
          );
        },
      ),
    );
  }
}

/// A framed status card for loading, error, success, or empty states.
///
/// ```dart
/// const CyberdeckStatusView(kind: CyberdeckStatusKind.success, title: 'Sync complete', message: 'All 6 books are up to date.')
/// ```
class CyberdeckStatusView extends StatelessWidget {
  /// A status view of [kind] titled [title].
  const CyberdeckStatusView({
    super.key,
    required this.kind,
    required this.title,
    this.message,
    this.action,
    this.style,
  });

  /// Status variant controlling icon/spinner and accent ink.
  final CyberdeckStatusKind kind;

  /// Headline summarizing the state.
  final String title;

  /// Optional detail line.
  final String? message;

  /// Optional recovery or next-step action.
  final Widget? action;

  /// Overrides, over [CyberdeckThemeData.cardStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.cardStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.large,
      corners: layered.corners,
      shape: layered.shape,
    );
    final accent = switch (kind) {
      CyberdeckStatusKind.loading => cyberdeckRailColor(c),
      CyberdeckStatusKind.error => c.danger,
      CyberdeckStatusKind.success => c.success,
      CyberdeckStatusKind.empty => c.edge,
    };
    final visual = switch (kind) {
      CyberdeckStatusKind.loading => const CyberdeckSpinner(size: 32),
      CyberdeckStatusKind.error => Icon(
        LucideIcons.circleAlert,
        size: 32,
        color: c.danger,
      ),
      CyberdeckStatusKind.success => Icon(
        LucideIcons.circleCheck,
        size: 32,
        color: c.success,
      ),
      CyberdeckStatusKind.empty => Icon(
        LucideIcons.inbox,
        size: 32,
        color: c.inkMuted,
      ),
    };
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: layered.fill ?? c.surface,
        shape: border.copyWith(
          side: BorderSide(color: layered.edge ?? accent, width: theme.stroke),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(CyberdeckSpacing.large),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            visual,
            const SizedBox(height: CyberdeckSpacing.medium),
            DefaultTextStyle(
              style: cyberdeckLabelStyle(context, theme.textTheme.heading),
              textAlign: TextAlign.center,
              child: Semantics(
                header: true,
                child: cyberdeckCaps(context, Text(title)),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: CyberdeckSpacing.small),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: theme.textTheme.secondary,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: CyberdeckSpacing.regular),
              action!,
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<CyberdeckStatusKind>('kind', kind))
      ..add(StringProperty('title', title));
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.border,
    required this.color,
    required this.strokeWidth,
    required this.direction,
  });

  final RawCornerBorder border;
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
