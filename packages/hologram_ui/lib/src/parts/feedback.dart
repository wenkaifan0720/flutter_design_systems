import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

RawGlyph _toneGlyph(HologramTone tone) => switch (tone) {
  HologramTone.info => RawGlyph.info,
  HologramTone.success => RawGlyph.success,
  HologramTone.warning => RawGlyph.warning,
  HologramTone.danger => RawGlyph.error,
};

/// A message across the top of a page or a section: a plane projected in
/// its tone's light, a glyph, a title, words, and actions at its end. It
/// stays until dismissed; a screen reader hears it when it shows.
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
  /// A banner reading [message].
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

  /// Its words.
  final Widget message;

  /// A line over the words.
  final Widget? title;

  /// What it is about: its light and its glyph.
  final HologramTone tone;

  /// Its glyph; the tone's when null.
  final Widget? icon;

  /// Buttons at its end, under the words when the banner is narrow.
  final List<Widget> actions;

  /// Shows a close key that calls this.
  final VoidCallback? onDismiss;

  /// Its style over [HologramThemeData.bannerStyle]: `sideColor` (its
  /// light), `padding`.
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

/// A stand-in for what is still loading: a faint plane the size of the
/// thing to come, a scan line crossing it in the reading direction as the
/// projector draws it (still under Reduce Motion). Give one of a group a
/// [semanticLabel] ("Loading tasks"); the rest say nothing.
///
/// ```dart
/// const HologramSkeleton(width: 160, height: 14, semanticLabel: 'Loading')
/// ```
///
/// {@category Feedback}
class HologramSkeleton extends StatefulWidget {
  /// A block [width] by [height]; a null [width] fills the room.
  const HologramSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius,
    this.semanticLabel,
    this.style,
  }) : circle = false;

  /// A line of text's stand-in: as tall as a line of body text's capitals.
  const HologramSkeleton.text({
    super.key,
    this.width,
    this.semanticLabel,
    this.style,
  }) : height = null,
       radius = 4,
       circle = false;

  /// A disc [size] across (an avatar's stand-in).
  const HologramSkeleton.circle({
    super.key,
    double size = 40,
    this.semanticLabel,
    this.style,
  }) : width = size,
       height = size,
       radius = null,
       circle = true;

  /// Its width; null fills the room.
  final double? width;

  /// Its height; null for a line of body text.
  final double? height;

  /// Its corners' radius; the theme's control radius when null.
  final double? radius;

  /// Whether it is a disc.
  final bool circle;

  /// What a screen reader says for it; null says nothing.
  final String? semanticLabel;

  /// Its style over [HologramThemeData.skeletonStyle]: `backgroundColor`
  /// (its plane), `foregroundColor` (the scan).
  final RawStyle? style;

  @override
  State<HologramSkeleton> createState() => _HologramSkeletonState();
}

class _HologramSkeletonState extends State<HologramSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scan = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (RawMotionScope.of(context) == RawMotionMode.full) {
      if (!_scan.isAnimating) _scan.repeat();
    } else {
      _scan
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _scan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([widget.style, theme.skeletonStyle], const {});
    final body = theme.textTheme.body;
    final height =
        widget.height ??
        MediaQuery.textScalerOf(context).scale(body.fontSize ?? 15) * 0.8;
    final block = CustomPaint(
      painter: _ScanPainter(
        scan: _scan,
        running: _scan.isAnimating,
        plane:
            look.backgroundColor ??
            c.light.withValues(alpha: c.isNight ? 0.09 : 0.12),
        line: look.foregroundColor ?? c.light,
        radius: widget.circle
            ? height / 2
            : (widget.radius ?? theme.controlRadius),
        rtl: Directionality.of(context) == TextDirection.rtl,
      ),
      child: SizedBox(width: widget.width ?? double.infinity, height: height),
    );
    final said = widget.semanticLabel;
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
  }) : super(repaint: scan);

  final Animation<double> scan;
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
    final t = Curves.easeInOut.transform((scan.value * 1.4).clamp(0.0, 1.0));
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
      old.running != running ||
      old.plane != plane ||
      old.line != line ||
      old.radius != radius ||
      old.rtl != rtl;
}

/// A whole area's state when it has nothing to show: empty, failed,
/// offline, done. A glyph in a ring of light, a title, words under it and
/// actions; a screen reader hears the title as a heading.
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
  /// A status reading [title].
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

  /// What happened, in a few words.
  final Widget title;

  /// What to do about it.
  final Widget? message;

  /// Its glyph; the [tone]'s when null, none when both are.
  final Widget? icon;

  /// Colours the ring and glyph (a failure in danger, a success in
  /// success); null keeps it in the palette's light.
  final HologramTone? tone;

  /// Buttons under the words.
  final List<Widget> actions;

  /// Whether it sits in a small place (a card, a list): a smaller ring
  /// and title.
  final bool compact;

  /// Its style over [HologramThemeData.statusViewStyle]: the title
  /// (`foregroundColor`, `textStyle`), the glyph (`iconColor`) and its
  /// room (`padding`).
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

/// A spinner: an arc of light running round a faint ring while something
/// of no known length goes on. Still, three quarters lit, under Reduce
/// Motion. With a [value] it is a ring filled to it.
///
/// ```dart
/// const HologramSpinner(semanticLabel: 'Saving')
/// ```
///
/// {@category Feedback}
class HologramSpinner extends StatefulWidget {
  /// A spinner [size] across.
  const HologramSpinner({
    super.key,
    this.value,
    this.size,
    this.tone,
    this.semanticLabel,
    this.style,
  });

  /// The amount done, 0 to 1; null while it is not known.
  final double? value;

  /// Its size; 20 grown with the text when null.
  final double? size;

  /// A status its light speaks in.
  final HologramTone? tone;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its style over [HologramThemeData.spinnerStyle]: `sideColor` (its
  /// light), `minimumSize` (its size).
  final RawStyle? style;

  @override
  State<HologramSpinner> createState() => _HologramSpinnerState();
}

class _HologramSpinnerState extends State<HologramSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  void _run() {
    final going =
        widget.value == null &&
        RawMotionScope.of(context) == RawMotionMode.full;
    if (going && !_turn.isAnimating) {
      _turn.repeat();
    } else if (!going && _turn.isAnimating) {
      _turn.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(HologramSpinner old) {
    super.didUpdateWidget(old);
    _run();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([widget.style, theme.spinnerStyle], const {});
    final side =
        widget.size ??
        look.minimumSize?.shortestSide ??
        hologramGlyphSize(context, 20);
    final light = look.sideColor ?? c.toneLight(widget.tone);
    return RawProgress(
      value: widget.value,
      semanticLabel: widget.semanticLabel,
      builder: (context, details) => SizedBox.square(
        dimension: side,
        child: CustomPaint(
          painter: _ArcPainter(
            turn: _turn,
            running: _turn.isAnimating,
            fraction: details.fraction,
            light: light,
            core: c.isNight ? c.toneCore(widget.tone) : light,
            track: light.withValues(alpha: c.isNight ? 0.16 : 0.22),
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
  }) : super(repaint: turn);

  final Animation<double> turn;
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
      final t = turn.value;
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
      old.running != running ||
      old.fraction != fraction ||
      old.light != light ||
      old.core != core ||
      old.track != track;
}
