/// Sketch's spinners, timelines, avatars, badges, pictures, status views, description lists, skeletons, meters and
/// banners.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'feedback.dart' show SketchTone;
import 'hatch.dart' show SketchHatchPattern;
import 'icons.dart';
import 'parts/chart_inks.dart';
import 'parts/ink_layers.dart';
import 'parts/series_fill.dart';
import 'parts/styled.dart';
import 'parts/words.dart';
import 'pencil.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// A circle that turns while something loads. With a [value] it shows how much is done instead. With Reduce Motion it
/// doesn't turn.
///
/// ```dart
/// const SketchSpinner()
/// ```
///
/// {@category Feedback}
class SketchSpinner extends StatefulWidget {
  /// A spinner with a width of [size].
  const SketchSpinner({
    super.key,
    this.value,
    this.size,
    this.color,
    this.semanticLabel,
    this.style,
  });

  /// How much is done, from 0 to 1; null if that isn't known.
  final double? value;

  /// The width and height; null uses the style's, or else 28.
  final double? size;

  /// The colour; null uses the style's `foregroundColor`, or else the accent colour.
  final Color? color;

  /// The name for a screen reader; null says "Loading" in the user's language.
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.spinnerStyle]. `side` is for the circle behind the turning line.
  ///
  /// Uses only `foregroundColor`, `sideColor`, `side`, `minimumSize`, `maximumSize` and `fixedSize`.
  final SketchStyle? style;

  @override
  State<SketchSpinner> createState() => _SketchSpinnerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('value', value, defaultValue: null));
  }
}

class _SketchSpinnerState extends State<SketchSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(SketchSpinner old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final still = widget.value != null || rawReduceMotionOf(context);
    if (still) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([widget.style, theme.spinnerStyle], const {});
    final ink = widget.color ?? layered.foregroundColor ?? theme.colors.accent;
    final v = widget.value;
    final box = widget.size == null
        ? sketchControlSize(layered, const Size.square(28))
        : Size.square(widget.size!);
    final track = layered.side;
    return RawProgressSemantics(
      semanticLabel: widget.semanticLabel ?? words.loadingLabel,
      value: v,
      child: SizedBox.fromSize(
        size: box,
        child: AnimatedBuilder(
          animation: _turn,
          builder: (context, _) => CustomPaint(
            painter: _SpinPainter(
              color: ink,
              track: track?.style == BorderStyle.none
                  ? const Color(0x00000000)
                  : track?.color ?? layered.sideColor ?? theme.colors.hairline,
              share: v?.clamp(0.0, 1.0) ?? 0.7,
              turn: v == null ? _turn.value : 0,
              stroke: track?.width ?? math.max(2, box.shortestSide / 10),
              roughness: theme.effects.line,
            ),
          ),
        ),
      ),
    );
  }
}

class _SpinPainter extends CustomPainter {
  const _SpinPainter({
    required this.color,
    required this.track,
    required this.share,
    required this.turn,
    required this.stroke,
    required this.roughness,
  });

  final Color color;
  final Color track;
  final double share;
  final double turn;
  final double stroke;
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke);
    // A ring drawn by hand from the top, its share inked over it.
    final loop = SketchPencil.circle(
      0x7370,
      rect,
      wobble: math.min(1.4, 0.06 * rect.width) * roughness,
      overlap: 0,
      start: -math.pi / 2,
    );
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawPath(loop, pen..color = track);
    // The ink runs along the drawn ring itself (never a turned copy beside
    // it): its share, from where the turn has come to.
    final ring = loop.computeMetrics().first;
    final length = ring.length;
    final from = turn * length;
    final to = from + share * length;
    final inked = ring.extractPath(from, math.min(to, length));
    if (to > length) {
      inked.addPath(ring.extractPath(0, to - length), Offset.zero);
    }
    canvas.drawPath(inked, pen..color = color);
  }

  @override
  bool shouldRepaint(_SpinPainter old) =>
      old.color != color ||
      old.track != track ||
      old.share != share ||
      old.turn != turn ||
      old.stroke != stroke ||
      old.roughness != roughness;
}

/// One entry of a [SketchTimeline].
///
/// {@category Lists and data}
@immutable
class SketchTimelineEntry {
  /// An entry with [title].
  const SketchTimelineEntry({
    required this.title,
    this.time,
    this.body,
    this.done = true,
    this.mark,
  });

  /// What happened.
  final String title;

  /// The time, as text.
  final String? time;

  /// A second text below the title.
  final String? body;

  /// Whether it has happened. Its dot is then filled.
  final bool done;

  /// A small widget in place of the dot, such as a `SketchWorkMark`, 20 wide at the normal text size. [done] isn't
  /// shown then.
  final Widget? mark;
}

/// Events in order along a line, each with a dot, which is filled if it has happened.
///
/// ```dart
/// SketchTimeline(entries: const [SketchTimelineEntry(title: 'Started Middlemarch', time: 'Nov 2, 2026')])
/// ```
///
/// {@category Lists and data}
class SketchTimeline extends StatelessWidget {
  /// A timeline with [entries], the first at the top.
  const SketchTimeline({super.key, required this.entries, this.style});

  /// The entries, in order.
  final List<SketchTimelineEntry> entries;

  /// The style; it overrides [SketchThemeData.timelineStyle]. `backgroundColor` is for the filled dots, and `side` for
  /// the line and the empty dots. `shape`, `borderRadius`, `corners` and `shadows` do nothing.
  ///
  /// Doesn't use `iconColor`, `overlayColor`, `iconSize`, `mouseCursor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.timelineStyle], const {});
    final side = layered.side;
    final pencil = side?.style == BorderStyle.none
        ? const Color(0x00000000)
        : side?.color ?? layered.sideColor;
    final mark = MediaQuery.textScalerOf(context).scale(20);
    final wide = entries.any((e) => e.mark != null)
        ? math.max(28.0, mark + 8)
        : 28.0;
    final timeline = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, e) in entries.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: wide,
                  child: CustomPaint(
                    painter: _TimelinePainter(
                      mark: e.mark == null ? null : mark,
                      done: e.done,
                      first: i == 0,
                      last: i == entries.length - 1,
                      ink: layered.backgroundColor ?? c.accent,
                      pencil: pencil ?? c.pencil,
                      line: pencil ?? c.hairline,
                      width: side?.width,
                      seed: i,
                      roughness: theme.effects.line,
                    ),
                    child: e.mark == null
                        ? null
                        : Align(alignment: Alignment.topCenter, child: e.mark),
                  ),
                ),
                const SizedBox(width: SketchSpacing.small),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i == entries.length - 1 ? 0 : SketchSpacing.large,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (e.time != null)
                          Text(
                            e.time!,
                            style: theme.textTheme.bodySmall.copyWith(
                              color: c.textMuted,
                            ),
                          ),
                        Text(
                          e.title,
                          style: theme.textTheme.strong
                              .merge(layered.textStyle)
                              .copyWith(
                                color: layered.foregroundColor ?? c.text,
                              ),
                        ),
                        if (e.body != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            e.body!,
                            style: theme.textTheme.bodySmall.copyWith(
                              color: c.textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    final padding = layered.padding(Directionality.of(context));
    return sketchSized(
      layered,
      padding == null ? timeline : Padding(padding: padding, child: timeline),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

class _TimelinePainter extends CustomPainter {
  const _TimelinePainter({
    required this.mark,
    required this.done,
    required this.first,
    required this.last,
    required this.ink,
    required this.pencil,
    required this.line,
    required this.width,
    required this.seed,
    required this.roughness,
  });

  /// The height of the widget in place of the dot; null for none.
  final double? mark;
  final bool done;
  final bool first;
  final bool last;
  final Color ink;
  final Color pencil;
  final Color line;
  final double? width;
  final int seed;
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final mark = this.mark;
    final top = mark == null ? 10.0 : mark / 2;
    final r = mark == null ? 6.0 : mark / 2;
    final x = size.width / 2;
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width ?? 1.3
      ..color = line;
    final rand = SketchRandom(seed + 0x746c);
    final p = Path();
    if (!first) {
      SketchPencil.stroke(
        p,
        rand,
        Offset(x, 0),
        Offset(x, top - r - 2),
        0.5 * roughness,
        0,
      );
    }
    if (!last) {
      SketchPencil.stroke(
        p,
        rand,
        Offset(x, top + r + 2),
        Offset(x, size.height),
        1.4 * roughness,
        0,
      );
    }
    canvas.drawPath(p, pen);
    if (mark != null) return;
    final dot = Rect.fromCircle(center: Offset(x, top), radius: r);
    final wobble = 0.9 * roughness;
    final ring = SketchPencil.circle(seed + 0x646f, dot, wobble: wobble);
    if (done) {
      canvas.drawPath(
        SketchPencil.disc(seed + 0x646f, dot, wobble: wobble),
        Paint()..color = ink,
      );
    }
    canvas.drawPath(
      ring,
      pen
        ..color = done ? ink : pencil
        ..strokeWidth = width ?? 1.5,
    );
  }

  @override
  bool shouldRepaint(_TimelinePainter old) =>
      old.width != width ||
      old.mark != mark ||
      old.done != done ||
      old.first != first ||
      old.last != last ||
      old.ink != ink ||
      old.pencil != pencil ||
      old.line != line ||
      old.roughness != roughness;
}

// An avatar's picture cut to a hand-drawn circle.
class _DiscClipper extends CustomClipper<Path> {
  const _DiscClipper(this.seed, this.roughness);

  final int seed;
  final double roughness;

  @override
  Path getClip(Size size) => SketchPencil.disc(
    seed,
    Offset.zero & size,
    wobble: math.min(1.2, 0.045 * size.shortestSide) * roughness,
  );

  @override
  bool shouldReclip(_DiscClipper old) =>
      old.seed != seed || old.roughness != roughness;
}

String _initials(String name, Locale? locale) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  if (parts.isEmpty) return '';
  final first = parts.first.characters.first;
  final last = parts.length > 1 ? parts.last.characters.first : '';
  return upperCaseFor(first, locale) + upperCaseFor(last, locale);
}

/// An avatar: the picture of a person in a circle, or their initials if there is none.
///
/// ```dart
/// const SketchAvatar(name: 'Mary Ann Evans')
/// ```
///
/// {@category Lists and data}
class SketchAvatar extends StatelessWidget {
  /// An avatar for [name].
  const SketchAvatar({
    super.key,
    required this.name,
    this.image,
    this.size,
    this.style,
  });

  /// The person's name, for the initials and for a screen reader.
  final String name;

  /// The picture; null shows the initials.
  final ImageProvider? image;

  /// The width and height; null uses the style's, or else 40.
  final double? size;

  /// The style; it overrides [SketchThemeData.avatarStyle]. It is a circle unless the style has a shape.
  ///
  /// Doesn't use `iconColor`, `overlayColor`, `iconSize`, `mouseCursor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.avatarStyle], const {});
    final picture = image;
    final box = size == null
        ? sketchControlSize(layered, const Size.square(40))
        : Size.square(size!);
    final ink = sketchDecoration(
      theme,
      layered,
      SketchDecoration(
        round: true,
        fill: SketchColors.mix(c.accent, 0.14, c.surface),
        edge: c.pencil,
        stroke: theme.stroke,
      ),
      corners: const RawCorners.all(RawCorner.full),
      size: box,
    );
    final direction = Directionality.of(context);
    return Semantics(
      label: name,
      image: picture != null,
      excludeSemantics: true,
      child: SizedBox.fromSize(
        size: box,
        child: SketchFrame(
          seed: sketchSeed(name),
          decoration: ink,
          child: picture != null
              ? Padding(
                  padding: sketchPadding(
                    layered,
                    context,
                    const EdgeInsets.all(2),
                  ),
                  child: ClipPath(
                    clipper: ink.round && ink.shape == null
                        ? _DiscClipper(sketchSeed(name), theme.effects.line)
                        : SketchDecorationClipper(ink, direction),
                    child: Image(image: picture, fit: BoxFit.cover),
                  ),
                )
              : Center(
                  child: Text(
                    _initials(name, Localizations.maybeLocaleOf(context)),
                    maxLines: 1,
                    textScaler: TextScaler.noScaling,
                    style: theme.textTheme.label
                        .copyWith(
                          color: c.text,
                          fontSize: box.shortestSide * 0.4,
                          height: 1,
                        )
                        .merge(layered.textStyle)
                        .copyWith(color: layered.foregroundColor),
                  ),
                ),
        ),
      ),
    );
  }
}

/// The avatars of several people, one partly over the other, with the number of those that aren't shown.
///
/// ```dart
/// const SketchAvatarGroup(avatars: [SketchAvatar(name: 'Ada'), SketchAvatar(name: 'Grace')])
/// ```
///
/// {@category Lists and data}
class SketchAvatarGroup extends StatelessWidget {
  /// A group of [avatars].
  const SketchAvatarGroup({
    super.key,
    required this.avatars,
    this.max = 4,
    this.size,
    this.style,
  }) : assert(max > 0, 'shows at least one');

  /// The avatars.
  final List<SketchAvatar> avatars;

  /// How many avatars show at most.
  final int max;

  /// The width and height of an avatar; null uses the style's, or else 36.
  final double? size;

  /// The style; it overrides [SketchThemeData.avatarStyle]. It is for the number at the end and for each avatar without
  /// a style of its own.
  ///
  /// Doesn't use `iconColor`, `overlayColor`, `iconSize`, `mouseCursor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([style, theme.avatarStyle], const {});
    final size =
        this.size ??
        sketchControlSize(layered, const Size.square(36)).shortestSide;
    final shown = avatars.take(max).toList();
    final rest = avatars.length - shown.length;
    final count = shown.length + (rest > 0 ? 1 : 0);
    // Each face but the last is covered from its end by the next one's
    // ring. They overlap by 30%, less where a face's initials would run
    // under the next ring: both letters stay whole.
    final wobble = math.min(1.4, 0.045 * size) * theme.effects.line;
    var step = size * 0.7;
    for (final (i, a) in shown.indexed) {
      if (a.image != null || i == count - 1) continue;
      final own = RawStyleOf([a.style ?? style, theme.avatarStyle], const {});
      final painter = TextPainter(
        text: TextSpan(
          text: _initials(a.name, Localizations.maybeLocaleOf(context)),
          style: theme.textTheme.label
              .copyWith(fontSize: size * 0.4, height: 1)
              .merge(own.textStyle),
        ),
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      // The face starts 2 into its ringed box; the initials end half their
      // width past its middle, then the ring's wobble and a pixel clear.
      step = math.max(step, 2 + (size + painter.width) / 2 + wobble + 1);
      painter.dispose();
    }
    // Each face's ring in the paper follows its own drawn circle, two
    // pixels out, so it parts it from the face under it along the hand's
    // line (never a ruled curve, never a sliver beside it).
    Widget ringed(Widget child, int seed) => CustomPaint(
      painter: _PileRingPainter(
        seed: seed,
        side: size,
        stroke: theme.stroke,
        color: c.paper,
        roughness: theme.effects.line,
      ),
      child: Padding(padding: const EdgeInsets.all(2), child: child),
    );
    return Semantics(
      label: [for (final a in avatars) a.name].join(', '),
      excludeSemantics: true,
      child: SizedBox(
        width: step * (count - 1) + size + 4,
        height: size + 4,
        child: Stack(
          children: [
            for (final (i, a) in shown.indexed)
              PositionedDirectional(
                start: step * i,
                child: ringed(
                  SketchAvatar(
                    name: a.name,
                    image: a.image,
                    size: size,
                    style: a.style ?? style,
                  ),
                  sketchSeed(a.name),
                ),
              ),
            if (rest > 0)
              PositionedDirectional(
                start: step * shown.length,
                child: ringed(
                  SizedBox.square(
                    dimension: size,
                    child: SketchFrame(
                      seed: 0x7273,
                      decoration: sketchDecoration(
                        theme,
                        layered,
                        SketchDecoration(
                          round: true,
                          fill: c.sunk,
                          edge: c.pencil,
                          stroke: theme.stroke,
                        ),
                        corners: const RawCorners.all(RawCorner.full),
                        size: Size.square(size),
                      ),
                      child: Padding(
                        padding: sketchPadding(
                          layered,
                          context,
                          EdgeInsets.zero,
                        ),
                        child: Center(
                          child: Text(
                            '+${words.formatDecimal(rest)}',
                            // "+2" in either direction.
                            textDirection: TextDirection.ltr,
                            textScaler: TextScaler.noScaling,
                            style: theme.textTheme.labelSmall
                                .copyWith(color: c.text, fontSize: size * 0.34)
                                .merge(layered.textStyle)
                                .copyWith(color: layered.foregroundColor),
                          ),
                        ),
                      ),
                    ),
                  ),
                  0x7273,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// A face's ring in a pile: its drawn circle (the same seed, size and
// wobble SketchDecorationPainter draws it with) stroked wide in the paper.
class _PileRingPainter extends CustomPainter {
  const _PileRingPainter({
    required this.seed,
    required this.side,
    required this.stroke,
    required this.color,
    required this.roughness,
  });

  final int seed;
  final double side;
  final double stroke;
  final Color color;
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final face = Rect.fromLTWH(2, 2, side, side);
    final ring = SketchPencil.circle(
      seed,
      face.deflate(stroke / 2),
      wobble: math.min(1.4, 0.045 * side) * roughness,
      overlap: 0.1,
    );
    canvas.drawPath(
      ring,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke + 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_PileRingPainter old) =>
      old.seed != seed ||
      old.side != side ||
      old.stroke != stroke ||
      old.color != color ||
      old.roughness != roughness;
}

/// A badge: a small number in a filled circle at the top corner of [child]. Above [maxCount] it shows "99+", and at 0
/// it isn't shown.
///
/// ```dart
/// SketchBadge(count: 3, semanticLabel: '3 new notes', child: SketchIcon(SketchIcons.bell))
/// ```
///
/// {@category Feedback}
class SketchBadge extends StatelessWidget {
  /// A badge with [count] on [child], or on its own.
  const SketchBadge({
    super.key,
    required this.count,
    this.child,
    this.maxCount = 99,
    this.semanticLabel,
    this.style,
  });

  /// The number.
  final int count;

  /// What it marks; null shows the badge on its own.
  final Widget? child;

  /// The largest number shown. Above it, a plus sign follows, such as "99+".
  final int maxCount;

  /// What a screen reader reads for it, such as "3 new"; null reads what the badge shows.
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.badgeStyle]. By default it is round, and at least 20 by 20.
  ///
  /// Doesn't use `iconColor`, `overlayColor`, `iconSize`, `mouseCursor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([style, theme.badgeStyle], const {});
    final text = count > maxCount
        ? '${words.formatDecimal(maxCount)}+'
        : words.formatDecimal(count);
    final figure = theme.textTheme.labelSmall
        .copyWith(color: c.onDanger, fontSize: 15, height: 1.1)
        .merge(layered.textStyle)
        .copyWith(color: layered.foregroundColor);
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4);
    final figureSize = scaler.scale(figure.fontSize ?? 15);
    final badge = Semantics(
      label: semanticLabel ?? text,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: sketchConstraints(layered, minWidth: 20, minHeight: 20),
        child: SketchFrame(
          seed: 0x6264,
          decoration: sketchDecoration(
            theme,
            layered,
            SketchDecoration(
              round: true,
              fill: c.danger,
              edge: c.danger,
              stroke: theme.stroke,
            ),
            corners: const RawCorners.all(RawCorner.full),
            size: const Size(28, 20),
          ),
          child: Padding(
            padding: sketchPadding(
              layered,
              context,
              const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            ),
            // The figure at a size the hand's small figures read at, its
            // capitals on the disc's middle. The hand's figures lean: their
            // ink stands an eighth of their size past their advance's
            // middle, so they are set back by that much.
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: RawCapCenter(
                capHeightFactor: theme.textTheme.handCapHeightFactor,
                child: Transform.translate(
                  offset: Offset(-figureSize / 8, 0),
                  child: Text(text, textScaler: scaler, style: figure),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final marked = child;
    if (marked == null) return count <= 0 ? const SizedBox.shrink() : badge;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        marked,
        if (count > 0) PositionedDirectional(top: -6, end: -8, child: badge),
      ],
    );
  }
}

/// A picture with an outline. Without an [image], or if that can't be loaded, it shows an icon.
///
/// ```dart
/// SketchMedia(image: const AssetImage('cover.png'), semanticLabel: 'The cover of Middlemarch')
/// ```
///
/// {@category Lists and data}
class SketchMedia extends StatelessWidget {
  /// The picture [image].
  const SketchMedia({
    super.key,
    required this.image,
    required this.semanticLabel,
    this.aspectRatio = 4 / 3,
    this.fit = BoxFit.cover,
    this.style,
  });

  /// The picture; null shows an icon.
  final ImageProvider? image;

  /// What the picture shows, for a screen reader.
  final String semanticLabel;

  /// The width divided by the height.
  final double aspectRatio;

  /// How the picture fills the frame.
  final BoxFit fit;

  /// The style; it overrides [SketchThemeData.mediaStyle]. `iconColor` and `iconSize` are for the icon that is shown
  /// without a picture.
  ///
  /// Doesn't use `foregroundColor`, `overlayColor`, `textStyle`, `mouseCursor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.mediaStyle], const {});
    final direction = Directionality.of(context);
    final ink = sketchDecoration(
      theme,
      layered,
      SketchDecoration(fill: c.sunk, edge: c.pencil, stroke: theme.stroke),
      corners: const RawCorners.all(RawCorner.none),
      size: const Size(320, 240),
    );
    final room = sketchPadding(layered, context, const EdgeInsets.all(3));
    final inset = room.resolve(direction);
    final glyph = layered.iconColor ?? c.textMuted;
    return sketchSized(
      layered,
      AspectRatio(
        aspectRatio: aspectRatio,
        child: SketchFrame(
          seed: sketchSeed(semanticLabel),
          decoration: ink,
          child: Padding(
            padding: room,
            child: ClipPath(
              clipBehavior: sketchShaped(layered)
                  ? Clip.antiAlias
                  : Clip.hardEdge,
              clipper: SketchDecorationClipper(
                sketchNested(
                  ink,
                  math.min(
                    math.min(inset.left, inset.right),
                    math.min(inset.top, inset.bottom),
                  ),
                  direction,
                ),
                direction,
              ),
              child: switch (image) {
                final picture? => Image(
                  image: picture,
                  fit: fit,
                  semanticLabel: semanticLabel,
                  errorBuilder: (context, error, stack) => Center(
                    child: sketchGlyph(
                      context,
                      SketchGlyph.brokenImage,
                      size: layered.iconSize,
                      color: glyph,
                    ),
                  ),
                ),
                null => Semantics(
                  image: true,
                  label: semanticLabel,
                  child: Center(
                    child: sketchGlyph(
                      context,
                      SketchGlyph.image,
                      size: layered.iconSize,
                      color: glyph,
                    ),
                  ),
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// What a [SketchStatusView] shows.
///
/// {@category Lists and data}
enum SketchStatus {
  /// There is nothing here yet.
  empty,

  /// Something went wrong.
  error,

  /// There is no connection.
  offline,

  /// Something worked.
  success,

  /// Something is loading.
  loading,
}

/// A message in place of content, such as that there is nothing yet, that something failed or that it is loading. It
/// has an icon, a [title], a [message] and [actions].
///
/// ```dart
/// SketchStatusView(status: SketchStatus.empty, title: const Text('No books yet'), message: const Text('Add the first to start a shelf.'), actions: [addBook])
/// ```
///
/// {@category Feedback}
class SketchStatusView extends StatelessWidget {
  /// A status view with [title].
  const SketchStatusView({
    super.key,
    required this.status,
    required this.title,
    this.message,
    this.icon,
    this.actions = const [],
    this.style,
  });

  /// What it shows.
  final SketchStatus status;

  /// The title, usually a [Text].
  final Widget title;

  /// A text below the title, such as the reason or what to do.
  final Widget? message;

  /// The icon; null uses the one of [status].
  final Widget? icon;

  /// Buttons below the text.
  final List<Widget> actions;

  /// The style; it overrides [SketchThemeData.statusViewStyle]. The background, the outline, `shadows` and the size are
  /// for the circle round the icon.
  ///
  /// Doesn't use `overlayColor`, `mouseCursor`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.statusViewStyle], const {});
    final ink = switch (status) {
      SketchStatus.error => c.danger,
      SketchStatus.success => c.success,
      SketchStatus.offline => c.textMuted,
      SketchStatus.empty || SketchStatus.loading => c.accent,
    };
    final glyph = layered.iconColor ?? ink;
    final glyphSize = layered.iconSize ?? 28;
    final face = sketchControlSize(layered, const Size.square(64));
    final role = switch (status) {
      SketchStatus.empty => SketchGlyph.empty,
      SketchStatus.error => RawGlyph.error,
      SketchStatus.offline => SketchGlyph.offline,
      SketchStatus.success => RawGlyph.success,
      SketchStatus.loading => RawGlyph.busy,
    };
    return Semantics(
      container: true,
      liveRegion:
          status == SketchStatus.error || status == SketchStatus.offline,
      child: Padding(
        padding: sketchPadding(
          layered,
          context,
          const EdgeInsets.symmetric(
            horizontal: SketchSpacing.regular,
            vertical: SketchSpacing.large,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.fromSize(
              size: face,
              child: status == SketchStatus.loading
                  ? const Center(child: SketchSpinner(size: 40))
                  : SketchFrame(
                      seed: sketchSeed('status${sketchStringOf(title)}'),
                      decoration: sketchDecoration(
                        theme,
                        layered,
                        SketchDecoration(
                          round: true,
                          fill: SketchColors.mix(ink, 0.1, c.surface),
                          edge: ink,
                          stroke: theme.stroke,
                        ),
                        corners: const RawCorners.all(RawCorner.full),
                        size: face,
                      ),
                      child: Center(
                        child: icon == null
                            ? sketchGlyph(
                                context,
                                role,
                                size: glyphSize,
                                color: glyph,
                              )
                            : sketchIconAt(
                                icon!,
                                size: glyphSize,
                                color: glyph,
                              ),
                      ),
                    ),
            ),
            const SizedBox(height: SketchSpacing.regular),
            Semantics(
              header: true,
              child: sketchSlotText(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.title
                    .merge(layered.textStyle)
                    .copyWith(color: layered.foregroundColor ?? c.text),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: SketchSpacing.small),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: sketchSlotText(
                  message!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.body.copyWith(color: c.textMuted),
                ),
              ),
            ],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: SketchSpacing.large),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: SketchSpacing.small,
                runSpacing: SketchSpacing.small,
                children: actions,
              ),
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
      ..add(EnumProperty<SketchStatus>('status', status))
      ..add(StringProperty('title', sketchStringOf(title)));
  }
}

/// A term with its value in a [SketchDescriptionList].
///
/// {@category Lists and data}
@immutable
class SketchDescription {
  /// [term] with its [description].
  const SketchDescription(this.term, this.description);

  /// The term.
  final String term;

  /// What it is.
  final String description;
}

/// A list of terms with their values beside them, or below them when there is too little space.
///
/// ```dart
/// SketchDescriptionList(entries: const [SketchDescription('Author', 'George Eliot')])
/// ```
///
/// {@category Lists and data}
class SketchDescriptionList extends StatelessWidget {
  /// A list of [entries].
  const SketchDescriptionList({super.key, required this.entries, this.style});

  /// The terms and values, in order.
  final List<SketchDescription> entries;

  /// The style; it overrides [SketchThemeData.descriptionListStyle]. `foregroundColor` and `textStyle` are for the
  /// values, and `side` for the lines. `backgroundColor`, `shape`, `borderRadius`, `corners` and `shadows` do nothing.
  ///
  /// Doesn't use `iconColor`, `overlayColor`, `iconSize`, `mouseCursor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.descriptionListStyle], const {});
    final term = theme.textTheme.bodySmall.copyWith(color: c.textMuted);
    final value = theme.textTheme.body
        .merge(layered.textStyle)
        .copyWith(color: layered.foregroundColor ?? c.text);
    final rule = layered.side;
    final room = sketchPadding(
      layered,
      context,
      const EdgeInsets.symmetric(vertical: SketchSpacing.small),
    );
    final list = LayoutBuilder(
      builder: (context, box) {
        final side = box.maxWidth >= 420;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, e) in entries.indexed) ...[
              if (i > 0)
                SketchRule(
                  color: rule?.style == BorderStyle.none
                      ? const Color(0x00000000)
                      : rule?.color ?? layered.sideColor ?? c.hairline,
                  width: rule?.width ?? 1.2,
                  seed: i,
                  child: const SizedBox(height: 1),
                ),
              Padding(
                padding: room,
                child: MergeSemantics(
                  child: side
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            SizedBox(
                              width: math.min(180, box.maxWidth * 0.36),
                              child: Text(e.term, style: term),
                            ),
                            Expanded(child: Text(e.description, style: value)),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.term, style: term),
                            const SizedBox(height: 2),
                            Text(e.description, style: value),
                          ],
                        ),
                ),
              ),
            ],
          ],
        );
      },
    );
    return sketchSized(layered, list);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// A placeholder in the shape of content that is still loading. It slowly gets lighter and darker, but not with Reduce
/// Motion.
///
/// ```dart
/// const SketchSkeleton(width: 160)
/// ```
///
/// {@category Feedback}
class SketchSkeleton extends StatefulWidget {
  /// A placeholder of [width] by [height], such as for a line of text or a picture.
  const SketchSkeleton({
    super.key,
    this.width,
    this.height,
    this.round = false,
    this.semanticLabel,
    this.style,
  });

  /// The width; null uses the style's, or else fills the width, or is 160 in a [Row], which sets no limit.
  final double? width;

  /// The height; null uses the style's, or else 16.
  final double? height;

  /// Whether it is a circle, such as for an avatar. [height] is then its size.
  final bool round;

  /// What is loading, for a screen reader. If null, a screen reader skips it.
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.skeletonStyle]. `side` is for the lines inside it.
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `shape`, `borderRadius`, `corners`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `shadows`.
  final SketchStyle? style;

  @override
  State<SketchSkeleton> createState() => _SketchSkeletonState();
}

class _SketchSkeletonState extends State<SketchSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (rawReduceMotionOf(context)) {
      _breath.stop();
    } else if (!_breath.isAnimating) {
      _breath.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([widget.style, theme.skeletonStyle], const {});
    final given = layered.fixedSize;
    final height =
        widget.height ?? sketchControlSize(layered, const Size(0, 16)).height;
    final width = widget.round
        ? height
        : widget.width ??
              (given != null && given.width.isFinite ? given.width : null);
    final paper = layered.backgroundColor ?? c.disabledLine;
    final side = layered.side;
    final hatch = side?.style == BorderStyle.none
        ? const Color(0x00000000)
        : side?.color ?? layered.sideColor;
    final outline = sketchShaped(layered)
        ? sketchDecoration(
            theme,
            layered,
            SketchDecoration(round: widget.round),
            corners: const RawCorners.all(RawCorner.small),
            size: Size(width ?? 160, height),
          )
        : null;
    final direction = Directionality.of(context);
    final block = AnimatedBuilder(
      animation: _breath,
      builder: (context, _) => LimitedBox(
        maxWidth: width ?? 160,
        child: SizedBox(
          width: width ?? double.infinity,
          height: height,
          child: CustomPaint(
            painter: _SkeletonPainter(
              fill: SketchColors.mix(
                paper,
                0.18 + 0.1 * _breath.value,
                c.surface,
              ),
              hatch: hatch ?? SketchColors.mix(c.disabledLine, 0.35, c.surface),
              round: widget.round,
              roughness: theme.effects.line,
              outline: outline,
              direction: direction,
            ),
          ),
        ),
      ),
    );
    final label = widget.semanticLabel;
    final sized = sketchSized(layered, block);
    return label == null
        ? ExcludeSemantics(child: sized)
        : Semantics(label: label, child: sized);
  }
}

class _SkeletonPainter extends CustomPainter {
  const _SkeletonPainter({
    required this.fill,
    required this.hatch,
    required this.round,
    required this.roughness,
    this.outline,
    this.direction = TextDirection.ltr,
  });

  final Color fill;
  final Color hatch;
  final bool round;
  final double roughness;
  final SketchDecoration? outline;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // A block laid by hand: a disc or a box drawn by the pencil.
    final Path shape;
    final drawn = outline;
    if (drawn != null) {
      shape = Path();
      SketchPencil.trace(
        0x736b,
        sketchDecorationOutline(drawn, rect.deflate(0.5), direction),
        wobble: SketchMetrics.wobbleShare * size.shortestSide * roughness,
        over: 0,
        fill: shape,
      );
    } else if (round) {
      shape = SketchPencil.disc(
        0x736b,
        rect,
        wobble: math.min(2.0, 0.07 * size.shortestSide) * roughness,
      );
    } else {
      shape = Path();
      SketchPencil.box(
        0x736b,
        rect.deflate(0.5),
        wobble: SketchMetrics.wobbleShare * size.shortestSide * roughness,
        overshoot: 0,
        fill: shape,
      );
    }
    canvas.save();
    // A line's block keeps its round ends, its long sides by hand.
    if (!round && drawn == null) {
      canvas.clipRRect(
        RRect.fromRectAndRadius(
          rect,
          Radius.circular(math.min(6, size.height / 2)),
        ),
      );
    }
    canvas
      ..clipPath(shape)
      ..drawRect(rect, Paint()..color = fill)
      ..drawPath(
        SketchPencil.hatch(0x736b, rect, gap: 6),
        Paint()
          ..color = hatch
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SkeletonPainter old) =>
      old.outline != outline ||
      old.direction != direction ||
      old.fill != fill ||
      old.hatch != hatch ||
      old.round != round ||
      old.roughness != roughness;
}

/// A meter: a bar that shows an amount, such as the used storage. From [high] on it is in the warning colour, with an
/// icon.
///
/// For the progress of a task, use `SketchProgressBar`.
///
/// ```dart
/// const SketchMeter(value: 0.62, label: Text('Shelf space'))
/// ```
///
/// {@category Feedback}
class SketchMeter extends StatelessWidget {
  /// A meter at [value] of [max].
  const SketchMeter({
    super.key,
    required this.value,
    required this.label,
    this.max = 1,
    this.high,
    this.valueText,
    this.semanticLabel,
    this.style,
  }) : parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = false,
       onActivePartChanged = null,
       assert(max > 0, 'max is above 0');

  /// A meter with several [parts] of a whole, each in its own colour, with a row below for the name and value of each.
  ///
  /// The pointer, a tap or the arrow keys pick one, and the others get paler.
  ///
  /// ```dart
  /// SketchMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], label: const Text('Storage'), total: 256, freeLabel: 'Free', formatValue: (value) => '$value GB')
  /// ```
  const SketchMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    required this.label,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.valueText,
    this.semanticLabel,
    this.style,
  }) : value = 0,
       max = 1,
       high = null;

  /// What the whole is made of, in order; null for a meter with one [value].
  final List<RawMeterPart>? parts;

  /// The whole that the [parts] belong to. If it is null or less than their sum, the sum is used.
  final double? total;

  /// The name of what is left of [total], such as "Free", which can then be picked too; null leaves it empty.
  final String? freeLabel;

  /// Writes the value of one of the [parts], such as "84.2 GB"; null writes the number in the user's language.
  final String Function(double value)? formatValue;

  /// Whether the rows with the names and values show below.
  final bool legend;

  /// Called with the index in [parts] of the one that is picked, with the length of [parts] for what is free, or with
  /// null for none.
  final ValueChanged<int?>? onActivePartChanged;

  /// The value.
  final double value;

  /// What it measures, above the bar; usually a [Text].
  final Widget label;

  /// The value of a full bar.
  final double max;

  /// Values from this on are high; null if none is.
  final double? high;

  /// A text for the value, at the end of the line of the [label]; null shows a percentage, or nothing for
  /// [SketchMeter.parts].
  final Widget? valueText;

  /// The name for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.meterStyle]. `foregroundColor` is for the bar below [high], `textStyle`
  /// for the label, and `iconColor` and `iconSize` for the warning icon. The [parts] have their own colours.
  ///
  /// Doesn't use `overlayColor`, `mouseCursor`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    if (parts != null) return _PartsMeter(this);
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([style, theme.meterStyle], const {});
    final share = (value / max).clamp(0.0, 1.0);
    final over = high != null && value >= high!;
    final percent = words.formatPercent(share);
    final said = sketchStringOf(valueText) ?? percent;
    final name = semanticLabel ?? sketchStringOf(label);
    final ink = over ? c.warning : layered.foregroundColor ?? c.accent;
    final track = sketchControlSize(layered, const Size(0, 12)).height;
    return Semantics(
      label: name,
      value: said,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // The figure stands at the end of the label's line, or under it
          // where the two don't fit beside each other.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: SketchSpacing.small,
            children: [
              sketchSlotText(
                label,
                style: theme.textTheme.body
                    .merge(layered.textStyle)
                    .copyWith(color: c.text),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (over) ...[
                    sketchGlyph(
                      context,
                      RawGlyph.warning,
                      size: layered.iconSize ?? 16,
                      color: layered.iconColor ?? c.text,
                    ),
                    const SizedBox(width: SketchSpacing.tight),
                  ],
                  Flexible(
                    child: sketchSlotText(
                      valueText ?? Text(percent),
                      style: theme.textTheme.figure.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: SketchSpacing.tight),
          SizedBox(
            height: track,
            child: SketchFrame(
              seed: sketchSeed('meter${sketchStringOf(label)}'),
              decoration: sketchDecoration(
                theme,
                layered,
                SketchDecoration(
                  fill: c.sunk,
                  edge: c.pencil,
                  stroke: theme.stroke,
                ),
                corners: const RawCorners.all(RawCorner.none),
                size: Size(240, track),
              ),
              child: Padding(
                padding: sketchPadding(
                  layered,
                  context,
                  const EdgeInsets.all(2),
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: share,
                    heightFactor: 1,
                    // The ink fills the track's inside, its value end a
                    // pencil stroke, as a progress bar's does: its band
                    // keeps one thickness along the track.
                    child: CustomPaint(
                      painter: _MeterInkPainter(
                        color: ink,
                        seed: sketchSeed('meter ink${sketchStringOf(label)}'),
                        rtl: Directionality.of(context) == TextDirection.rtl,
                        roughness: theme.effects.line,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(StringProperty('label', sketchStringOf(label)))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'));
  }
}

// A meter of several parts: its label and value, the parts hatched in their box,
// and a line for each.
class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final SketchMeter meter;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([meter.style, theme.meterStyle], const {});
    final name = sketchStringOf(meter.label);
    final track = sketchControlSize(layered, const Size(0, 24)).height;
    return RawPartsMeter(
      parts: meter.parts!,
      total: meter.total,
      freeLabel: meter.freeLabel,
      formatValue: meter.formatValue,
      onActivePartChanged: meter.onActivePartChanged,
      semanticLabel: meter.semanticLabel ?? name ?? '',
      motion: theme.motion.state,
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: SketchSpacing.small,
            children: [
              sketchSlotText(
                meter.label,
                style: theme.textTheme.body
                    .merge(layered.textStyle)
                    .copyWith(color: c.text),
              ),
              if (meter.valueText case final said?)
                sketchSlotText(
                  said,
                  style: theme.textTheme.figure.copyWith(color: c.textMuted),
                ),
            ],
          ),
          RawPartsMeterBar(
            child: Padding(
              // A little more to point at than the box itself.
              padding: const EdgeInsets.symmetric(
                vertical: SketchSpacing.tight,
              ),
              child: SizedBox(
                height: track,
                child: SketchFrame(
                  seed: sketchSeed('meter$name'),
                  decoration: sketchDecoration(
                    theme,
                    layered,
                    SketchDecoration(
                      fill: c.sunk,
                      edge: c.pencil,
                      stroke: theme.stroke,
                    ),
                    corners: const RawCorners.all(RawCorner.none),
                    size: Size(240, track),
                  ),
                  child: Padding(
                    padding: sketchPadding(
                      layered,
                      context,
                      const EdgeInsets.all(2),
                    ),
                    child: LayoutBuilder(
                      builder: (context, box) =>
                          _hatched(context, details, box.maxWidth),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (meter.legend) ...[
            const SizedBox(height: SketchSpacing.tight),
            _legend(context, details, layered),
          ],
        ],
      ),
    );
  }

  Color _inkOf(SketchColors c, RawPartsMeterDetails details, int i) =>
      details.parts[i].color ?? sketchSeriesColor(c, i);

  Widget _hatched(
    BuildContext context,
    RawPartsMeterDetails details,
    double width,
  ) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final pattern = theme.effects.hatch.pattern;
    final time = rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 160);
    final children = <Widget>[];
    var from = 0.0;
    for (final (i, part) in details.parts.indexed) {
      if (part.share <= 0) continue;
      final end = math.min(
        width,
        math.max(from + 6, (part.start + part.share) * width),
      );
      final ink = _inkOf(c, details, i);
      final picked = details.active == i;
      children
        ..add(
          PositionedDirectional(
            start: from,
            width: end - from,
            top: 0,
            bottom: 0,
            child: AnimatedOpacity(
              opacity: details.active == null || picked ? 1 : 0.4,
              duration: time,
              child: CustomPaint(
                painter: _PartInk(ink, i, pattern),
                child: AnimatedOpacity(
                  opacity: picked ? 1 : 0,
                  duration: time,
                  child: CustomPaint(
                    painter: _PartInk(ink, i, pattern, over: true),
                  ),
                ),
              ),
            ),
          ),
        )
        ..add(
          PositionedDirectional(
            start: end - 1,
            width: 2,
            top: -2,
            bottom: -2,
            child: SketchRule(
              color: c.pencil,
              side: AxisDirection.right,
              width: theme.stroke,
              seed: sketchSeed(part.label),
            ),
          ),
        );
      from = end;
    }
    return Stack(clipBehavior: Clip.none, children: children);
  }

  Widget _legend(
    BuildContext context,
    RawPartsMeterDetails details,
    RawStyleOf layered,
  ) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final scaler = MediaQuery.textScalerOf(context);
    final words = theme.textTheme.body
        .merge(layered.textStyle)
        .copyWith(color: c.text);
    final all = [...details.parts, ?details.free];
    final box = scaler.scale(14);
    Widget row(int i) {
      final free = i == details.parts.length;
      final picked = details.active == i;
      return RawPartsMeterItem(
        index: i,
        child: SketchHandHighlight(
          color: picked ? c.hoverOverlay : null,
          seed: sketchSeed(all[i].label),
          // The marks stand under the meter's own start.
          bleed: const EdgeInsets.symmetric(horizontal: SketchSpacing.small),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(
                36,
                RawTapTargets.of(context).sizeOn().height,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: SketchSpacing.tight,
              ),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: box,
                    // What is free is a box left empty, as in the meter.
                    child: free
                        ? Padding(
                            padding: const EdgeInsets.all(1),
                            child: SketchFrame(
                              seed: 0x66726565,
                              decoration: SketchDecoration(
                                edge: c.textMuted,
                                stroke: 1.2,
                              ),
                            ),
                          )
                        : CustomPaint(
                            painter: SketchSeriesMark(
                              _inkOf(c, details, i),
                              i,
                              theme.effects.hatch.pattern,
                              theme.effects.line,
                            ),
                          ),
                  ),
                  const SizedBox(width: SketchSpacing.small),
                  // The value goes under its name where both have no room.
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: SketchSpacing.small,
                      children: [
                        SketchScribble(
                          shown:
                              picked &&
                              details.states.contains(WidgetState.focused),
                          seed: sketchSeed(all[i].label),
                          child: Text(all[i].label, style: words),
                        ),
                        Text(
                          all[i].valueText,
                          style: theme.textTheme.figure
                              .merge(layered.textStyle)
                              .copyWith(color: c.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        const gap = SketchSpacing.large;
        final two = box.maxWidth >= scaler.scale(190) * 2 + gap;
        final across = two ? (box.maxWidth - gap) / 2 : box.maxWidth;
        return Wrap(
          spacing: gap,
          children: [
            for (var i = 0; i < all.length; i++)
              SizedBox(width: across, child: row(i)),
          ],
        );
      },
    );
  }
}

// A part's hatching on a light rub of the same pencil.
class _PartInk extends CustomPainter {
  const _PartInk(this.color, this.series, this.pattern, {this.over = false});

  final Color color;
  final int series;
  final SketchHatchPattern pattern;
  final bool over;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = color.withValues(alpha: 0.12));
    sketchSeriesFill(
      canvas,
      rect,
      series,
      Paint()
        ..color = color
        ..strokeWidth = 1.4,
      pattern: pattern,
      over: over,
    );
  }

  @override
  bool shouldRepaint(_PartInk old) =>
      old.color != color ||
      old.series != series ||
      old.pattern != pattern ||
      old.over != over;
}

// A meter's ink: its box's inside, cut at the value's end by a stroke
// drawn by hand.
class _MeterInkPainter extends CustomPainter {
  const _MeterInkPainter({
    required this.color,
    required this.seed,
    required this.rtl,
    required this.roughness,
  });

  final Color color;
  final int seed;
  final bool rtl;
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final edge = Path();
    SketchPencil.box(
      seed,
      rtl
          ? Rect.fromLTWH(0, -2, size.width + 2, size.height + 4)
          : Rect.fromLTWH(-2, -2, size.width + 2, size.height + 4),
      wobble: 0.8 * roughness,
      overshoot: 0,
      fill: edge,
    );
    canvas
      ..save()
      ..clipRect(rect)
      ..drawPath(edge, Paint()..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(_MeterInkPainter old) =>
      old.color != color ||
      old.seed != seed ||
      old.rtl != rtl ||
      old.roughness != roughness;
}

/// A message across the page, with an icon, a [title], a [message] and buttons. [tone] decides its colour and icon.
///
/// ```dart
/// const SketchBanner(title: Text('Sync is paused'), message: Text('Changes stay on this device.'), tone: SketchTone.warning)
/// ```
///
/// {@category Feedback}
class SketchBanner extends StatelessWidget {
  /// A banner titled [title].
  const SketchBanner({
    super.key,
    required this.title,
    this.message,
    this.tone = SketchTone.info,
    this.icon,
    this.actions = const [],
    this.live = false,
    this.style,
  });

  /// The title, usually a [Text].
  final Widget title;

  /// A text below the title.
  final Widget? message;

  /// What the message means, which decides its colour and icon.
  final SketchTone tone;

  /// The icon; null uses the one of [tone].
  final Widget? icon;

  /// Buttons below the text.
  final List<Widget> actions;

  /// Whether a screen reader reads it as soon as it appears.
  final bool live;

  /// The style; it overrides [SketchThemeData.bannerStyle]. By default the outline has the colour of [tone].
  ///
  /// Doesn't use `overlayColor`, `mouseCursor`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.bannerStyle], const {});
    final ink = switch (tone) {
      SketchTone.neutral => c.textMuted,
      SketchTone.info => c.info,
      SketchTone.success => c.success,
      SketchTone.warning => c.warning,
      SketchTone.danger => c.danger,
    };
    final glyph = layered.iconColor ?? ink;
    final glyphSize = layered.iconSize ?? 20;
    final role = switch (tone) {
      SketchTone.neutral => SketchGlyph.note,
      SketchTone.info => RawGlyph.info,
      SketchTone.success => RawGlyph.success,
      SketchTone.warning => RawGlyph.warning,
      SketchTone.danger => RawGlyph.error,
    };
    return Semantics(
      container: true,
      liveRegion: live,
      child: sketchSized(
        layered,
        SketchFrame(
          seed: sketchSeed('banner${sketchStringOf(title)}'),
          decoration: sketchDecoration(
            theme,
            layered,
            SketchDecoration(fill: c.surface, edge: ink, stroke: theme.stroke),
            corners: const RawCorners.all(RawCorner.none),
            size: const Size(360, 80),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 10,
                  child: CustomPaint(painter: _BandPainter(color: ink)),
                ),
                Expanded(
                  child: Padding(
                    padding: sketchPadding(
                      layered,
                      context,
                      const EdgeInsetsDirectional.fromSTEB(10, 12, 16, 12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: icon == null
                              ? sketchGlyph(
                                  context,
                                  role,
                                  size: glyphSize,
                                  color: glyph,
                                )
                              : sketchIconAt(
                                  icon!,
                                  size: glyphSize,
                                  color: glyph,
                                ),
                        ),
                        const SizedBox(width: SketchSpacing.medium),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              sketchSlotText(
                                title,
                                style: theme.textTheme.strong
                                    .merge(layered.textStyle)
                                    .copyWith(
                                      color: layered.foregroundColor ?? c.text,
                                    ),
                              ),
                              if (message != null) ...[
                                const SizedBox(height: 2),
                                sketchSlotText(
                                  message!,
                                  style: theme.textTheme.bodySmall.copyWith(
                                    color: c.textMuted,
                                  ),
                                ),
                              ],
                              if (actions.isNotEmpty) ...[
                                const SizedBox(height: SketchSpacing.small),
                                Wrap(
                                  spacing: SketchSpacing.small,
                                  runSpacing: SketchSpacing.tight,
                                  children: actions,
                                ),
                              ],
                            ],
                          ),
                        ),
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
      ..add(StringProperty('title', sketchStringOf(title)))
      ..add(EnumProperty<SketchTone>('tone', tone));
  }
}

class _BandPainter extends CustomPainter {
  const _BandPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(2);
    canvas
      ..save()
      ..clipRect(rect)
      ..drawPath(
        SketchPencil.hatch(0x626e, rect, gap: 3.2),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_BandPainter old) => old.color != color;
}
