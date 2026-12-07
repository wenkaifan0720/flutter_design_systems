/// Cyberdeck's feedback parts: [CyberdeckBanner], [CyberdeckEmptyState],
/// [CyberdeckSpinner], [CyberdeckSkeleton], and [CyberdeckStatusView].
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

/// The kind of state a [CyberdeckStatusView] presents.
enum CyberdeckStatusKind {
  /// Work in progress, showing a [CyberdeckSpinner].
  loading,

  /// Something failed, in the danger text colour with an optional retry action.
  error,

  /// Action succeeded, in the success text colour.
  success,

  /// Nothing to display yet, in neutral text colours.
  empty,
}

/// An inline alert banner: a cut panel with a solid tone bar at its reading
/// start, an icon, [title]/[message], an optional [action], and an optional
/// dismiss button. Reads [CyberdeckThemeData.cardStyle].
///
/// ```dart
/// const CyberdeckBanner(title: Text('Offline'), message: Text('Showing cached books.'), tone: CyberdeckTagTone.warning)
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

  /// Short heading above [message]: a [Text] is set in the label's
  /// capitals; any other widget is laid out as given.
  final Widget? title;

  /// Body text explaining the status.
  final Widget message;

  /// Semantic status tone.
  final CyberdeckTagTone tone;

  /// Optional inline action control.
  final Widget? action;

  /// Called when the close button is pressed; null omits the button.
  final VoidCallback? onDismiss;

  /// Overrides, over [CyberdeckThemeData.bannerStyle] and
  /// [CyberdeckThemeData.cardStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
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

/// An empty state panel drawn as a dashed chamfered schematic frame with a
/// glyph, condensed [title], supporting [message], and optional [action].
///
/// ```dart
/// const CyberdeckEmptyState(title: Text('No books match'), message: Text('Clear the filter to see your shelf.'))
/// ```
class CyberdeckEmptyState extends StatelessWidget {
  /// An empty state reading [title].
  const CyberdeckEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.action,
    this.style,
  });

  /// Short heading: a [Text] is set in the heading's capitals; any other
  /// widget is laid out as given.
  final Widget title;

  /// Supporting explanation.
  final Widget? message;

  /// The schematic icon above the title: any widget, sized and coloured by
  /// the state's `IconTheme`.
  final Widget? icon;

  /// Optional call-to-action button.
  final Widget? action;

  /// Overrides, over [CyberdeckThemeData.emptyStateStyle] and
  /// [CyberdeckThemeData.cardStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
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

  /// Segment text colour; defaults to [CyberdeckColors.fill] in night or
  /// [CyberdeckColors.fillEdge] in light mode.
  final Color? color;

  /// Screen-reader label; defaults to localized loading text.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.spinnerStyle] and
  /// [CyberdeckThemeData.progressStyle]: `side`'s width is the stroke's.
  ///
  /// Reads only `foreground`, `edge`, `side`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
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
    final layered = RawStyleOf([
      widget.style,
      theme.spinnerStyle,
      theme.progressStyle,
    ], const {});
    final ink =
        widget.color ??
        layered.foregroundColor ??
        (c.brightness == Brightness.dark ? c.fill : c.fillEdge);
    final label =
        widget.semanticLabel ??
        RawWidgetsLocalizations.of(context).loadingLabel;
    return cyberdeckSized(
      layered,
      Semantics(
        label: label,
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(
              painter: _OctagonSpinnerPainter(
                step: (_controller.value * 8).floor() % 8,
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

  /// Overrides, over [CyberdeckThemeData.skeletonStyle] and
  /// [CyberdeckThemeData.cardStyle].
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize` and `fixedSize`.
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
    final layered = RawStyleOf([
      widget.style,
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
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, _) {
            final color =
                layered.backgroundColor ??
                Color.lerp(c.well, c.rule, 0.35 + _pulse.value * 0.45)!;
            return SizedBox(
              width: widget.width ?? double.infinity,
              height: widget.height,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: color,
                  shape: layered.side == null
                      ? border
                      : border.copyWith(side: layered.side),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A framed status card for loading, error, success, or empty states.
///
/// ```dart
/// const CyberdeckStatusView(kind: CyberdeckStatusKind.success, title: Text('Sync complete'), message: Text('All 6 books are up to date.'))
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

  /// Status variant controlling icon/spinner and accent text colour.
  final CyberdeckStatusKind kind;

  /// Headline summarizing the state: a [Text] is set in the heading's
  /// capitals; any other widget is laid out as given.
  final Widget title;

  /// Optional detail line.
  final Widget? message;

  /// Optional recovery or next-step action.
  final Widget? action;

  /// Overrides, over [CyberdeckThemeData.statusViewStyle] and
  /// [CyberdeckThemeData.cardStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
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
