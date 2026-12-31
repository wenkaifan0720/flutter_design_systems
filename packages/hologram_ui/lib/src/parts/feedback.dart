import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

RawGlyph _toneGlyph(HologramTone tone) => switch (tone) {
  HologramTone.info => RawGlyph.info,
  HologramTone.success => RawGlyph.success,
  HologramTone.warning => RawGlyph.warning,
  HologramTone.danger => RawGlyph.error,
};

/// A message at the top of a page or a section, which stays until it is closed.
///
/// It has the colour and the icon of its [tone]. A screen reader says it when
/// it appears.
///
/// ```dart
/// HologramBanner(
///   tone: HologramTone.warning,
///   title: const Text('Offline'),
///   message: const Text('Changes are kept here until you are back.'),
///   onDismiss: hide,
/// )
/// ```
///
/// {@category Feedback}
class HologramBanner extends StatelessWidget {
  /// A banner with a [message].
  const HologramBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = HologramTone.info,
    this.icon,
    this.actions = const [],
    this.onDismiss,
    this.style,
  });

  /// The text.
  final Widget message;

  /// A title above the text.
  final Widget? title;

  /// The status, which gives it its colour and its icon.
  final HologramTone tone;

  /// The icon; null uses that of [tone].
  final Widget? icon;

  /// Buttons at the end, or below the text when the banner is narrow.
  final List<Widget> actions;

  /// Called by the button to close it; without it there is no such button.
  final VoidCallback? onDismiss;

  /// Its style, over [HologramThemeData.bannerStyle].
  ///
  /// Uses `sideColor` for the surface and the icon, and `padding`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.bannerStyle], const {});
    final heading = title;
    final dismiss = onDismiss;
    final glyph = IconTheme.merge(
      data: IconThemeData(
        color: look.sideColor ?? c.toneLight(tone),
        size: hologramGlyphSize(context, 20),
      ),
      child: icon ?? HologramTheme.glyph(context, _toneGlyph(tone)),
    );
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (heading != null)
          DefaultTextStyle(
            style: theme.textTheme.bodyStrong.copyWith(color: c.ink),
            child: heading,
          ),
        DefaultTextStyle(
          style: theme.textTheme.body.copyWith(
            color: heading == null ? c.ink : c.inkMuted,
          ),
          child: message,
        ),
      ],
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: HologramSurface(
        kind: HologramSurfaceKind.plane,
        tone: tone,
        color: look.sideColor,
        effects: look.effects,
        radius: theme.controlRadius,
        child: Padding(
          padding:
              look.padding(Directionality.of(context)) ??
              const EdgeInsetsDirectional.fromSTEB(14, 12, 8, 12),
          child: LayoutBuilder(
            builder: (context, box) {
              final em = theme.textTheme.body.fontSize ?? 15;
              final narrow = actions.isNotEmpty && box.maxWidth < 30 * em;
              final keys = Wrap(spacing: 8, runSpacing: 8, children: actions);
              final row = Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(padding: const EdgeInsets.only(top: 1), child: glyph),
                  const SizedBox(width: 12),
                  Expanded(child: words),
                  if (!narrow && actions.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    keys,
                  ],
                  if (dismiss != null) ...[
                    const SizedBox(width: 4),
                    HologramIconButton(
                      icon: HologramTheme.glyph(context, RawGlyph.close),
                      semanticLabel: RawWidgetsLocalizations.of(context)
                          .closeButtonLabel,
                      onPressed: dismiss,
                    ),
                  ] else
                    const SizedBox(width: 6),
                ],
              );
              if (!narrow) return row;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  row,
                  const SizedBox(height: 10),
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: hologramGlyphSize(context, 20) + 12,
                    ),
                    child: keys,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<HologramTone>('tone', tone));
  }
}

/// A placeholder while something loads, with a line that moves across it. With
/// Reduce Motion it stays still.
///
/// Give one of several a [semanticLabel], such as "Loading tasks"; a screen
/// reader skips the others.
///
/// ```dart
/// const HologramSkeleton(width: 160, height: 14, semanticLabel: 'Loading')
/// ```
///
/// {@category Feedback}
class HologramSkeleton extends StatelessWidget {
  /// A placeholder of [width] and [height]; without a [width] it is as wide as
  /// possible.
  const HologramSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius,
    this.semanticLabel,
    this.style,
  }) : circle = false;

  /// A placeholder for a line of text.
  const HologramSkeleton.text({
    super.key,
    this.width,
    this.semanticLabel,
    this.style,
  }) : height = null,
       radius = 4,
       circle = false;

  /// A round placeholder, [size] wide, as for an avatar.
  const HologramSkeleton.circle({
    super.key,
    double size = 40,
    this.semanticLabel,
    this.style,
  }) : width = size,
       height = size,
       radius = null,
       circle = true;

  /// The width; null makes it as wide as possible, or 160 in a [Row].
  final double? width;

  /// The height; null is that of a line of text.
  final double? height;

  /// The corner radius; null uses [HologramThemeData.controlRadius].
  final double? radius;

  /// Whether it is round.
  final bool circle;

  /// What a screen reader says for it; null says nothing.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.skeletonStyle].
  ///
  /// Uses `backgroundColor` for the surface and `foregroundColor` for the line
  /// that moves.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final moves = RawMotionScope.of(context) == RawMotionMode.full;
    final theme = HologramTheme.of(context);
    final own = hologramOwnEffects(theme, [style, theme.skeletonStyle], build);
    if (own != null) return own;
    final c = theme.colors;
    final look = RawStyleOf([style, theme.skeletonStyle], const {});
    final body = theme.textTheme.body;
    final height =
        this.height ??
        MediaQuery.textScalerOf(context).scale(body.fontSize ?? 15) * 0.8;
    final block = RawLoopBuilder(
      time: const Duration(milliseconds: 1800),
      running: moves,
      builder: (context, scan, _) => CustomPaint(
        painter: _ScanPainter(
          scan: moves ? scan : 0,
          running: moves,
          plane:
              look.backgroundColor ??
              c.light.withValues(alpha: c.isDark ? 0.09 : 0.12),
          line: look.foregroundColor ?? c.light,
          radius: circle ? height / 2 : (radius ?? theme.controlRadius),
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
        child: LimitedBox(
          maxWidth: width ?? 160,
          child: SizedBox(width: width ?? double.infinity, height: height),
        ),
      ),
    );
    final said = semanticLabel;
    return said == null
        ? ExcludeSemantics(child: block)
        : Semantics(label: said, container: true, child: block);
  }
}

class _ScanPainter extends CustomPainter {
  _ScanPainter({
    required this.scan,
    required this.running,
    required this.plane,
    required this.line,
    required this.radius,
    required this.rtl,
  });

  final double scan;
  final bool running;
  final Color plane;
  final Color line;
  final double radius;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(math.min(radius, size.shortestSide / 2)),
    );
    canvas.drawRRect(shape, Paint()..color = plane);
    if (!running) return;
    // A band of light behind the line, crossing in a pass and a rest.
    final t = Curves.easeInOut.transform((scan * 1.4).clamp(0.0, 1.0));
    final band = math.max(24.0, size.width * 0.3);
    final at = -band + t * (size.width + band);
    final x = rtl ? size.width - at - band : at;
    canvas
      ..save()
      ..clipRRect(shape)
      ..drawRect(
        Rect.fromLTWH(x, 0, band, size.height),
        Paint()..color = line.withValues(alpha: 0.08),
      )
      ..drawRect(
        Rect.fromLTWH(rtl ? x : x + band - 1.5, 0, 1.5, size.height),
        Paint()..color = line.withValues(alpha: 0.35),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ScanPainter old) =>
      old.scan != scan ||
      old.running != running ||
      old.plane != plane ||
      old.line != line ||
      old.radius != radius ||
      old.rtl != rtl;
}

/// A page or an area that has nothing to show, because it is empty, offline or
/// failed.
///
/// It has an icon in a ring, a title, a text and buttons. A screen reader says
/// that the title is a heading.
///
/// ```dart
/// HologramStatusView(
///   icon: const Icon(LucideIcons.listTodo),
///   title: const Text('No tasks yet'),
///   message: const Text('Add one to start your day.'),
///   actions: [HologramButton.primary(onPressed: add, child: const Text('Add a task'))],
/// )
/// ```
///
/// {@category Feedback}
class HologramStatusView extends StatelessWidget {
  /// A status with a [title].
  const HologramStatusView({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.tone,
    this.actions = const [],
    this.compact = false,
    this.style,
  });

  /// What happened, as a short title.
  final Widget title;

  /// What the user can do.
  final Widget? message;

  /// The icon; null uses that of [tone], or none without one.
  final Widget? icon;

  /// The status whose colour the ring and the icon have; null uses the accent
  /// colour.
  final HologramTone? tone;

  /// Buttons below the text.
  final List<Widget> actions;

  /// Whether it is smaller, for a card or a list.
  final bool compact;

  /// Its style, over [HologramThemeData.statusViewStyle].
  ///
  /// Uses `foregroundColor` and `textStyle` for the title, `iconColor` for the
  /// ring and the icon, and `padding`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.statusViewStyle], const {});
    final kind = tone;
    final glyph =
        icon ??
        (kind == null ? null : HologramTheme.glyph(context, _toneGlyph(kind)));
    final more = message;
    final ring = hologramGlyphSize(context, compact ? 40 : 56);
    final titleStyle =
        (compact ? theme.textTheme.heading : theme.textTheme.title)
            .merge(look.textStyle)
            .copyWith(color: look.foregroundColor ?? c.ink);
    return Padding(
      padding:
          look.padding(Directionality.of(context)) ?? const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (glyph != null) ...[
            SizedBox.square(
              dimension: ring,
              child: HologramSurface(
                kind: HologramSurfaceKind.control,
                tone: kind,
                effects: look.effects,
                radius: ring / 2,
                child: Center(
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: look.iconColor ?? c.toneLight(kind),
                      size: ring * 0.45,
                    ),
                    child: glyph,
                  ),
                ),
              ),
            ),
            SizedBox(height: compact ? 10 : 16),
          ],
          Semantics(
            header: true,
            child: DefaultTextStyle(
              style: titleStyle,
              textAlign: TextAlign.center,
              child: title,
            ),
          ),
          if (more != null) ...[
            const SizedBox(height: 6),
            DefaultTextStyle(
              style: theme.textTheme.body.copyWith(color: c.inkMuted),
              textAlign: TextAlign.center,
              child: more,
            ),
          ],
          if (actions.isNotEmpty) ...[
            SizedBox(height: compact ? 12 : 18),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<HologramTone?>('tone', tone, defaultValue: null))
      ..add(FlagProperty('compact', value: compact, ifTrue: 'compact'));
  }
}

/// A ring that turns while something takes a time that isn't known.
///
/// With a [value] it is a ring that fills. With Reduce Motion it stays still,
/// three quarters full.
///
/// ```dart
/// const HologramSpinner(semanticLabel: 'Saving')
/// ```
///
/// {@category Feedback}
class HologramSpinner extends StatelessWidget {
  /// A ring, [size] wide.
  const HologramSpinner({
    super.key,
    this.value,
    this.size,
    this.tone,
    this.semanticLabel,
    this.style,
  });

  /// How much is done, 0 to 1; null while it isn't known.
  final double? value;

  /// The width; null uses 20, or more with a larger text size of the user.
  final double? size;

  /// The status whose colour it has.
  final HologramTone? tone;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.spinnerStyle].
  ///
  /// Uses `sideColor` for the ring and `minimumSize` for the width.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final turns =
        value == null && RawMotionScope.of(context) == RawMotionMode.full;
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.spinnerStyle], const {});
    final side =
        size ??
        look.minimumSize?.shortestSide ??
        hologramGlyphSize(context, 20);
    final light = look.sideColor ?? c.toneLight(tone);
    return RawProgress(
      value: value,
      semanticLabel: semanticLabel,
      builder: (context, details) => SizedBox.square(
        dimension: side,
        child: RawLoopBuilder(
          time: const Duration(milliseconds: 1100),
          across: side,
          running: turns,
          builder: (context, turn, _) => CustomPaint(
            painter: _ArcPainter(
              turn: turn,
              running: turns,
              fraction: details.fraction,
              light: light,
              core: c.isDark ? c.toneCore(tone) : light,
              track: light.withValues(alpha: c.isDark ? 0.16 : 0.22),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter({
    required this.turn,
    required this.running,
    required this.fraction,
    required this.light,
    required this.core,
    required this.track,
  });

  final double turn;
  final bool running;
  final double? fraction;
  final Color light;
  final Color core;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = math.max(2.0, size.shortestSide / 10);
    final box = (Offset.zero & size).deflate(stroke);
    canvas.drawCircle(
      box.center,
      box.width / 2,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    final done = fraction;
    double start, sweep;
    if (done != null) {
      start = -math.pi / 2;
      sweep = 2 * math.pi * done.clamp(0.0, 1.0);
    } else if (running) {
      final t = turn;
      // The arc grows and shrinks as it turns, as a projector's sweep.
      start = 2 * math.pi * t - math.pi / 2;
      sweep = math.pi * (0.35 + 0.9 * (0.5 - 0.5 * math.cos(2 * math.pi * t)));
    } else {
      start = -math.pi / 2;
      sweep = math.pi * 1.5;
    }
    if (sweep <= 0) return;
    Paint arc(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas
      // The bloom, then the light's core.
      ..drawArc(
        box,
        start,
        sweep,
        false,
        arc(light.withValues(alpha: 0.25), stroke * 2.2),
      )
      ..drawArc(box, start, sweep, false, arc(core, stroke));
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.turn != turn ||
      old.running != running ||
      old.fraction != fraction ||
      old.light != light ||
      old.core != core ||
      old.track != track;
}
