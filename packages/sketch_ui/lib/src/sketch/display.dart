/// Sketch's display parts: a timeline, avatars, a badge, a framed image,
/// a status view (empty, wrong, offline, done, loading), a description
/// list, a skeleton, a meter, a banner and a spinner.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'feedback.dart' show SketchTone;
import 'icons.dart';
import 'parts/styled.dart';
import 'parts/words.dart';
import 'pencil.dart';
import 'theme.dart';

/// A spinner: a pencil circle being drawn round and round while something
/// loads; with [value] it is drawn up to that share instead. A screen
/// reader hears the app's "Loading" (and the share). With the platform's
/// animations off it stands still.
///
/// ```dart
/// const SketchSpinner()
/// ```
///
/// {@category Feedback}
class SketchSpinner extends StatefulWidget {
  /// A spinner; [value] 0 to 1 draws a share, null turns.
  const SketchSpinner({
    super.key,
    this.value,
    this.size,
    this.color,
    this.semanticLabel,
    this.style,
  });

  /// The share done, 0 to 1; null while it is not known.
  final double? value;

  /// Its side; null: the style's size, else 28.
  final double? size;

  /// Its colour; null: [RawStyle.foregroundColor], else the theme's accent.
  final Color? color;

  /// What a screen reader hears; null: the app's "Loading".
  final String? semanticLabel;

  /// Overrides, over [SketchThemeData.spinnerStyle]: its colour
  /// ([RawStyle.foregroundColor]), its track ([RawStyle.side], else
  /// [RawStyle.sideColor]; the side's width the pen's) and its side (its size).
  /// `fill`, `shape`, `borderRadius`, `corners`, `depth` and `shadows`
  /// don't apply: a spinner is a ring and no surface.
  ///
  /// Reads only `foreground`, `edge`, `side`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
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
    final still =
        widget.value != null ||
        MediaQuery.maybeDisableAnimationsOf(context) == true;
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
    return Semantics(
      label: widget.semanticLabel ?? words.loadingLabel,
      value: v == null ? null : words.formatPercent(v.clamp(0.0, 1.0)),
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
  /// An entry titled [title].
  const SketchTimelineEntry({
    required this.title,
    this.time,
    this.body,
    this.done = true,
  });

  /// What happened.
  final String title;

  /// When, as the app writes it.
  final String? time;

  /// More text under it.
  final String? body;

  /// Whether it has happened: an inked dot; to come, a pencil ring.
  final bool done;
}

/// A timeline: entries down a pencil line, an inked dot by each one that
/// has happened and a pencil ring by each one to come; the time over the
/// title in the pencil's grey.
///
/// ```dart
/// SketchTimeline(entries: const [SketchTimelineEntry(title: 'Started Middlemarch', time: 'Nov 2, 2026')])
/// ```
///
/// {@category Lists and data}
class SketchTimeline extends StatelessWidget {
  /// A timeline of [entries], oldest first.
  const SketchTimeline({super.key, required this.entries, this.style});

  /// Its entries.
  final List<SketchTimelineEntry> entries;

  /// Overrides, over [SketchThemeData.timelineStyle]: the inked dots
  /// ([RawStyle.backgroundColor]), the line and the rings of what is to come
  /// ([RawStyle.side], else [RawStyle.sideColor]; the side's width the pen's),
  /// each title's text ([RawStyle.foregroundColor], [RawStyle.textStyle]), the
  /// space round it and its size. `shape`, `borderRadius`, `corners`,
  /// `depth` and `shadows` don't apply: a timeline has no surface.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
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
                  width: 28,
                  child: CustomPaint(
                    painter: _TimelinePainter(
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
    const top = 10.0;
    const r = 6.0;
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

/// An avatar: a person's picture in a pencil circle, or their initials in
/// the hand on a light overlay when there is none. A screen reader hears the
/// name.
///
/// ```dart
/// const SketchAvatar(name: 'Mary Ann Evans')
/// ```
///
/// {@category Lists and data}
class SketchAvatar extends StatelessWidget {
  /// [name]'s avatar.
  const SketchAvatar({
    super.key,
    required this.name,
    this.image,
    this.size,
    this.style,
  });

  /// Whose it is.
  final String name;

  /// Their picture; null shows their initials.
  final ImageProvider? image;

  /// Its side; null: the style's size, else 40.
  final double? size;

  /// Overrides, over [SketchThemeData.avatarStyle]: its paper
  /// ([RawStyle.backgroundColor]), its line ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline (a circle unless [RawStyle.shape], [RawStyle.borderRadius]
  /// or [RawStyle.corners] give another; the picture is cut to it),
  /// [RawStyle.shadows], the initials' text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), the space round the picture ([RawStyle.padding])
  /// and its size.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `shadows`.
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

/// Avatars overlapping in a row, each ringed in paper; past [max] the
/// rest are counted in a last circle ("+3"). A screen reader hears the
/// names.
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

  /// How many show before the rest are counted.
  final int max;

  /// Each one's side; null: the style's size, else 36.
  final double? size;

  /// Overrides, over [SketchThemeData.avatarStyle], for each avatar (one's
  /// own style wins) and the count at the end: their paper, line, outline,
  /// shadows, text, space and size, as [SketchAvatar.style] reads them; the
  /// count's space round its figure ([RawStyle.padding]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `shadows`.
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
// wobble SketchInkPainter draws it with) stroked wide in the paper.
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

/// A badge: a count in an inked circle at the top end of [child] (a
/// glyph, an avatar); past [maxCount] it reads "99+"; at 0 it hides.
///
/// ```dart
/// SketchBadge(count: 3, semanticLabel: '3 new notes', child: SketchIcon(SketchIcons.bell))
/// ```
///
/// {@category Feedback}
class SketchBadge extends StatelessWidget {
  /// A badge of [count].
  const SketchBadge({
    super.key,
    required this.count,
    this.child,
    this.maxCount = 99,
    this.semanticLabel,
    this.style,
  });

  /// The count.
  final int count;

  /// What it marks; null: the badge alone.
  final Widget? child;

  /// The most it writes before "+".
  final int maxCount;

  /// What a screen reader hears; null: the figure.
  final String? semanticLabel;

  /// Overrides, over [SketchThemeData.badgeStyle]: its paper
  /// ([RawStyle.backgroundColor]), its line ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline (a pill unless [RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners] give another), [RawStyle.shadows], the figure's
  /// text ([RawStyle.foregroundColor], [RawStyle.textStyle]), the space round it
  /// and its size (at least 20 by 20 of its own).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `shadows`.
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

/// A picture in a pencil frame at [aspectRatio], said to a screen reader
/// by [semanticLabel].
///
/// ```dart
/// SketchMedia(image: const AssetImage('cover.png'), semanticLabel: 'The cover of Middlemarch')
/// ```
///
/// {@category Lists and data}
class SketchMedia extends StatelessWidget {
  /// [image], framed; a drawn picture glyph while [image] is null.
  const SketchMedia({
    super.key,
    required this.image,
    required this.semanticLabel,
    this.aspectRatio = 4 / 3,
    this.fit = BoxFit.cover,
    this.style,
  });

  /// The picture; null (not chosen or not loaded yet) shows a picture
  /// glyph in the frame, named [semanticLabel] all the same.
  final ImageProvider? image;

  /// What it shows, for a screen reader.
  final String semanticLabel;

  /// Its width over its height.
  final double aspectRatio;

  /// How the picture fills the frame.
  final BoxFit fit;

  /// Overrides, over [SketchThemeData.mediaStyle]: its paper
  /// ([RawStyle.backgroundColor]), its frame's line ([RawStyle.side], else
  /// [RawStyle.sideColor]), its outline ([RawStyle.shape], [RawStyle.borderRadius]
  /// or [RawStyle.corners]; the picture is cut to it, its corners less the
  /// space between), [RawStyle.shadows], the space round the picture
  /// ([RawStyle.padding]), the glyph shown with no picture
  /// ([RawStyle.iconColor], [RawStyle.iconSize]) and its size.
  ///
  /// Reads only `fill`, `iconColor`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `iconSize` and `shadows`.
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

/// What a [SketchStatusView] says.
///
/// {@category Lists and data}
enum SketchStatus {
  /// Nothing here yet.
  empty,

  /// Something went wrong.
  error,

  /// No connection.
  offline,

  /// It worked.
  success,

  /// Still coming.
  loading,
}

/// A status view: a glyph drawn in a pencil circle (a spinner while
/// loading), a hand-lettered title, a line of text and the actions under
/// them, centred where something would be. Wrong and offline are said as
/// they arrive.
///
/// ```dart
/// SketchStatusView(status: SketchStatus.empty, title: const Text('No books yet'), message: const Text('Add the first to start a shelf.'), actions: [addBook])
/// ```
///
/// {@category Feedback}
class SketchStatusView extends StatelessWidget {
  /// A status view titled [title].
  const SketchStatusView({
    super.key,
    required this.status,
    required this.title,
    this.message,
    this.icon,
    this.actions = const [],
    this.style,
  });

  /// What it says.
  final SketchStatus status;

  /// Its title, in the hand (a [Text] takes the title style).
  final Widget title;

  /// More text under it.
  final Widget? message;

  /// Its glyph; null: the status's own (an [Icon] is redrawn in pencil).
  final Widget? icon;

  /// Buttons under it.
  final List<Widget> actions;

  /// Overrides, over [SketchThemeData.statusViewStyle]: the circle round
  /// its glyph (its paper [RawStyle.backgroundColor], its line [RawStyle.side] or
  /// [RawStyle.sideColor], its outline [RawStyle.shape], [RawStyle.borderRadius]
  /// or [RawStyle.corners], [RawStyle.shadows] and its size), the glyph
  /// ([RawStyle.iconColor], [RawStyle.iconSize]), the title's text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]) and the space round it
  /// all ([RawStyle.padding]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize` and `shadows`.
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

/// One term of a [SketchDescriptionList].
///
/// {@category Lists and data}
@immutable
class SketchDescription {
  /// [term] and what it is.
  const SketchDescription(this.term, this.description);

  /// The term.
  final String term;

  /// What it is.
  final String description;
}

/// A description list: each term in the pencil's grey and its value in
/// the accent, side by side where there is space and stacked where there is
/// not, a light pencil line between entries.
///
/// ```dart
/// SketchDescriptionList(entries: const [SketchDescription('Author', 'George Eliot')])
/// ```
///
/// {@category Lists and data}
class SketchDescriptionList extends StatelessWidget {
  /// A list of [entries].
  const SketchDescriptionList({super.key, required this.entries, this.style});

  /// The entries.
  final List<SketchDescription> entries;

  /// Overrides, over [SketchThemeData.descriptionListStyle]: each value's
  /// text ([RawStyle.foregroundColor], [RawStyle.textStyle]), the lines between
  /// entries ([RawStyle.side], else [RawStyle.sideColor]), each entry's space
  /// ([RawStyle.padding]) and its size. `fill`, `shape`, `borderRadius`,
  /// `corners`, `depth` and `shadows` don't apply: a list of terms has no
  /// surface.
  ///
  /// Reads only `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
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

/// A skeleton: a pale hatched block where text or a picture will be,
/// breathing slowly while it waits (still with the platform's animations
/// off). A screen reader skips it unless it has a [semanticLabel].
///
/// ```dart
/// const SketchSkeleton(width: 160)
/// ```
///
/// {@category Feedback}
class SketchSkeleton extends StatefulWidget {
  /// A block [width] by [height]; null width fills the row.
  const SketchSkeleton({
    super.key,
    this.width,
    this.height,
    this.round = false,
    this.semanticLabel,
    this.style,
  });

  /// Its width; null: the style's, else it fills the row.
  final double? width;

  /// Its height; null: the style's, else 16.
  final double? height;

  /// Whether it is a circle (an avatar's place).
  final bool round;

  /// What a screen reader hears; null: it is skipped.
  final String? semanticLabel;

  /// Overrides, over [SketchThemeData.skeletonStyle]: the block's paper,
  /// which breathes ([RawStyle.backgroundColor]), its hatching ([RawStyle.side], else
  /// [RawStyle.sideColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]) and its size.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `shadows`.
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
    if (MediaQuery.maybeDisableAnimationsOf(context) == true) {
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
      builder: (context, _) => SizedBox(
        width: width,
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

/// A meter: a measure (not a task's progress) as a pencil box inked up to
/// [value]; at or past [high] the colour turns to the warning's, and the
/// figure says so too. Its [label] and figure stand over it.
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
  }) : assert(max > 0, 'max is above 0');

  /// The measure.
  final double value;

  /// What it measures (a [Text] takes the body hand).
  final Widget label;

  /// The most it measures.
  final double max;

  /// From here the measure is high; null: never.
  final double? high;

  /// The measure as text; null: a percentage in the app's text.
  final Widget? valueText;

  /// What a screen reader hears it named; null: [label]'s text.
  final String? semanticLabel;

  /// Overrides, over [SketchThemeData.meterStyle]: the measure's colour below
  /// [high] ([RawStyle.foregroundColor]), the box it fills (its paper
  /// [RawStyle.backgroundColor], its line [RawStyle.side] or [RawStyle.sideColor], its
  /// outline [RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners], [RawStyle.shadows], its height and the space
  /// round the colour, [RawStyle.padding]), the label's text
  /// ([RawStyle.textStyle]) and the warning glyph ([RawStyle.iconColor],
  /// [RawStyle.iconSize]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize` and `shadows`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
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
      ..add(StringProperty('label', sketchStringOf(label)));
  }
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

/// A banner across the page: a pencil box with a hatched band down its
/// start in its tone's colour, the tone's glyph, a title and text, and text
/// buttons at its foot. With [live] a screen reader says it as it arrives.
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

  /// What it says first, in the strong hand (a [Text] takes it).
  final Widget title;

  /// More text under it.
  final Widget? message;

  /// Its tone.
  final SketchTone tone;

  /// Its glyph; null: the tone's own (an [Icon] is redrawn in pencil).
  final Widget? icon;

  /// Buttons at its foot.
  final List<Widget> actions;

  /// Whether a screen reader says it as it arrives.
  final bool live;

  /// Overrides, over [SketchThemeData.bannerStyle]: its paper
  /// ([RawStyle.backgroundColor]), its line ([RawStyle.side], else [RawStyle.sideColor];
  /// the tone's colour of its own), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]), [RawStyle.shadows], the
  /// title's text ([RawStyle.foregroundColor], [RawStyle.textStyle]), its glyph
  /// ([RawStyle.iconColor], [RawStyle.iconSize]), the space inside it and its
  /// size.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize` and `shadows`.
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
