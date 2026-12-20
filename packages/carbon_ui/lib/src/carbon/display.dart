/// Carbon's display parts: a timeline, avatars, a badge, a framed image,
/// a status view (empty, wrong, offline, done, loading), a description
/// list, a skeleton, a meter, a banner and a spinner.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'feedback.dart' show CarbonTone;
import 'icons.dart';
import 'parts/styled.dart';
import 'parts/words.dart';
import 'layer.dart';
import 'parts/notification.dart';
import 'theme.dart';

/// A spinner: an arc running round a faint track while something loads;
/// with [value] the arc stands at that share instead. A screen
/// reader hears the app's "Loading" (and the share). With the platform's
/// animations off it stands still.
///
/// ```dart
/// const CarbonSpinner()
/// ```
///
/// {@category Feedback}
class CarbonSpinner extends StatefulWidget {
  /// A spinner; [value] 0 to 1 draws a share, null turns.
  const CarbonSpinner({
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

  /// Its text colour; null: [RawStyle.foregroundColor], else the theme's accent.
  final Color? color;

  /// What a screen reader hears; null: the app's "Loading".
  final String? semanticLabel;

  /// Overrides, over [CarbonThemeData.spinnerStyle]: its text colour
  /// ([RawStyle.foregroundColor]), its track ([RawStyle.side], else
  /// [RawStyle.sideColor]; the side's width the pen's) and its side (its size).
  /// `fill`, `shape`, `borderRadius`, `corners`, `depth` and `shadows`
  /// don't apply: a spinner is a ring and no surface.
  ///
  /// Reads only `foreground`, `edge`, `side`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final CarbonStyle? style;

  @override
  State<CarbonSpinner> createState() => _CarbonSpinnerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('value', value, defaultValue: null));
  }
}

class _CarbonSpinnerState extends State<CarbonSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    // Carbon's `rotate`: a turn in 690 ms, linear.
    duration: const Duration(milliseconds: 690),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(CarbonSpinner old) {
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
    final theme = CarbonTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([widget.style, theme.spinnerStyle], const {});
    final ink =
        widget.color ?? layered.foregroundColor ?? theme.colors.interactive;
    final v = widget.value;
    // Carbon's `Loading`: 88 (5.5rem), or 16 `small`.
    final box = widget.size == null
        ? carbonIndicatorSize(layered, const Size.square(88))
        : Size.square(widget.size!);
    final small = box.shortestSide < 32;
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
              // Carbon's stroke: 10 of 100 (16 small), `interactive` over
              // 81 % of the ring (48 % small, over a `layer-accent` ring).
              track: track?.style == BorderStyle.none
                  ? const Color(0x00000000)
                  : track?.color ??
                        layered.sideColor ??
                        (small || v != null
                            ? theme.colors.layerAccentAt(
                                CarbonLayer.levelOf(context) + 1,
                              )
                            : const Color(0x00000000)),
              share: v?.clamp(0.0, 1.0) ?? (small ? 0.48 : 0.81),
              turn: v == null ? _turn.value : 0,
              stroke: track?.width ?? box.shortestSide * (small ? 0.16 : 0.1),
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
  });

  final Color color;
  final Color track;
  final double share;
  final double turn;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    // A ring from the top, its share over it in the ink, square-ended.
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt
      ..strokeWidth = stroke;
    canvas
      ..drawOval(rect, pen..color = track)
      ..drawArc(
        rect,
        -math.pi / 2 + turn * 2 * math.pi,
        share * 2 * math.pi,
        false,
        pen..color = color,
      );
  }

  @override
  bool shouldRepaint(_SpinPainter old) =>
      old.color != color ||
      old.track != track ||
      old.share != share ||
      old.turn != turn ||
      old.stroke != stroke;
}

/// One entry of a [CarbonTimeline].
///
/// {@category Lists and data}
@immutable
class CarbonTimelineEntry {
  /// An entry titled [title].
  const CarbonTimelineEntry({
    required this.title,
    this.time,
    this.body,
    this.done = true,
  });

  /// What happened.
  final String title;

  /// When, as the app writes it.
  final String? time;

  /// More words under it.
  final String? body;

  /// Whether it has happened: a filled square; to come, a hollow one.
  final bool done;
}

/// A timeline: entries down a hairline, a filled square by each one that
/// has happened and a hollow square by each one to come; the time over the
/// title in the muted text colour.
///
/// ```dart
/// CarbonTimeline(entries: const [CarbonTimelineEntry(title: 'Started Middlemarch', time: 'Nov 2, 2026')])
/// ```
///
/// {@category Lists and data}
class CarbonTimeline extends StatelessWidget {
  /// A timeline of [entries], oldest first.
  const CarbonTimeline({super.key, required this.entries, this.style});

  /// Its entries.
  final List<CarbonTimelineEntry> entries;

  /// Overrides, over [CarbonThemeData.timelineStyle]: the coloured dots
  /// ([RawStyle.backgroundColor]), the line and the rings of what is to come
  /// ([RawStyle.side], else [RawStyle.sideColor]; the side's width the pen's),
  /// each title's words ([RawStyle.foregroundColor], [RawStyle.textStyle]), the
  /// space round it and its size. `shape`, `borderRadius`, `corners`,
  /// `depth` and `shadows` don't apply: a timeline has no surface.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.timelineStyle], const {});
    final side = layered.side;
    final mark = side?.style == BorderStyle.none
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
                      ink: layered.backgroundColor ?? c.interactive,
                      mark: mark ?? c.borderStrong01,
                      line: mark ?? c.borderSubtle01,
                      width: side?.width,
                    ),
                  ),
                ),
                const SizedBox(width: CarbonSpacing.spacing03),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i == entries.length - 1
                          ? 0
                          : CarbonSpacing.spacing06,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (e.time != null)
                          Text(
                            e.time!,
                            style: theme.textTheme.helperText01.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                        Text(
                          e.title,
                          style: theme.textTheme.headingCompact01
                              .merge(layered.textStyle)
                              .copyWith(
                                color: layered.foregroundColor ?? c.textPrimary,
                              ),
                        ),
                        if (e.body != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            e.body!,
                            style: theme.textTheme.helperText01.copyWith(
                              color: c.textSecondary,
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
    return carbonSized(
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
    required this.mark,
    required this.line,
    required this.width,
  });

  final bool done;
  final bool first;
  final bool last;
  final Color ink;
  final Color mark;
  final Color line;
  final double? width;

  @override
  void paint(Canvas canvas, Size size) {
    // A square marker on the first line's middle, a hairline down through
    // the entries, broken round it.
    const top = 10.0;
    const r = 5.0;
    final x = size.width / 2;
    final w = width ?? 1;
    final rule = Paint()..color = line;
    if (!first) {
      canvas.drawRect(
        Rect.fromLTRB(x - w / 2, 0, x + w / 2, top - r - 2),
        rule,
      );
    }
    if (!last) {
      canvas.drawRect(
        Rect.fromLTRB(x - w / 2, top + r + 2, x + w / 2, size.height),
        rule,
      );
    }
    final dot = Rect.fromCircle(center: Offset(x, top), radius: r);
    if (done) {
      canvas.drawRect(dot, Paint()..color = ink);
    } else {
      canvas.drawRect(
        dot.deflate(0.75),
        Paint()
          ..color = mark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(_TimelinePainter old) =>
      old.width != width ||
      old.done != done ||
      old.first != first ||
      old.last != last ||
      old.ink != ink ||
      old.mark != mark ||
      old.line != line;
}

String _initials(String name, Locale? locale) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  if (parts.isEmpty) return '';
  final first = parts.first.characters.first;
  final last = parts.length > 1 ? parts.last.characters.first : '';
  return upperCaseFor(first, locale) + upperCaseFor(last, locale);
}

/// An avatar: a person's picture in a square, or their initials on the
/// tonal plane when there is none. A screen reader hears the name.
///
/// ```dart
/// const CarbonAvatar(name: 'Mary Ann Evans')
/// ```
///
/// {@category Lists and data}
class CarbonAvatar extends StatelessWidget {
  /// [name]'s avatar.
  const CarbonAvatar({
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

  /// Its side; null: the style's size, else 32.
  final double? size;

  /// Overrides, over [CarbonThemeData.avatarStyle]: its plane
  /// ([RawStyle.backgroundColor]), a frame ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline (square unless [RawStyle.shape], [RawStyle.borderRadius]
  /// or [RawStyle.corners] give another; the picture is cut to it),
  /// [RawStyle.shadows], the initials' words ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), the space round the picture ([RawStyle.padding])
  /// and its size.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `shadows`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.avatarStyle], const {});
    final picture = image;
    final box = size == null
        ? carbonIndicatorSize(layered, const Size.square(32))
        : Size.square(size!);
    final ink = carbonStyledDecoration(
      theme,
      layered,
      CarbonDecoration(
        fill: c.layerAccent01,
        radii: theme.radiiFor(const RawCorners.all(RawCorner.extraSmall), box),
      ),
      corners: const RawCorners.all(RawCorner.extraSmall),
      size: box,
    );
    final direction = Directionality.of(context);
    return Semantics(
      label: name,
      image: picture != null,
      excludeSemantics: true,
      child: SizedBox.fromSize(
        size: box,
        child: CarbonFrame(
          decoration: ink,
          child: picture != null
              ? Padding(
                  padding: carbonPadding(layered, context, EdgeInsets.zero),
                  child: ClipPath(
                    clipper: CarbonDecorationClipper(ink, direction),
                    child: Image(image: picture, fit: BoxFit.cover),
                  ),
                )
              : Center(
                  child: Text(
                    _initials(name, Localizations.maybeLocaleOf(context)),
                    maxLines: 1,
                    textScaler: TextScaler.noScaling,
                    style: theme.textTheme.headingCompact01
                        .copyWith(
                          color: c.textPrimary,
                          fontSize: math.max(11, box.shortestSide * 0.375),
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

/// Avatars overlapping in a row, each ringed in the plane's colour; past [max] the
/// rest are counted in a last circle ("+3"). A screen reader hears the
/// names.
///
/// ```dart
/// const CarbonAvatarGroup(avatars: [CarbonAvatar(name: 'Ada'), CarbonAvatar(name: 'Grace')])
/// ```
///
/// {@category Lists and data}
class CarbonAvatarGroup extends StatelessWidget {
  /// A group of [avatars].
  const CarbonAvatarGroup({
    super.key,
    required this.avatars,
    this.max = 4,
    this.size,
    this.style,
  }) : assert(max > 0, 'shows at least one');

  /// The avatars.
  final List<CarbonAvatar> avatars;

  /// How many show before the rest are counted.
  final int max;

  /// Each one's side; null: the style's size, else 36.
  final double? size;

  /// Overrides, over [CarbonThemeData.avatarStyle], for each avatar (one's
  /// own style wins) and the count at the end: their fill, line, outline,
  /// shadows, words, space and size, as [CarbonAvatar.style] reads them; the
  /// count's space round its figure ([RawStyle.padding]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `shadows`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([style, theme.avatarStyle], const {});
    final size =
        this.size ??
        carbonIndicatorSize(layered, const Size.square(32)).shortestSide;
    final shown = avatars.take(max).toList();
    final rest = avatars.length - shown.length;
    // Each face shows 85 in 100 of its width past its ring, so two initials
    // stand clear of the face over them.
    final step = size * 0.85 + 2;
    final count = shown.length + (rest > 0 ? 1 : 0);
    // Each face stands on a 2 px margin of the ground, which parts it from
    // the face under it.
    Widget ringed(Widget child) => ColoredBox(
      color: CarbonLayer.colorOf(context),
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
                  CarbonAvatar(
                    name: a.name,
                    image: a.image,
                    size: size,
                    style: a.style ?? style,
                  ),
                ),
              ),
            if (rest > 0)
              PositionedDirectional(
                start: step * shown.length,
                child: ringed(
                  SizedBox.square(
                    dimension: size,
                    child: CarbonFrame(
                      decoration: carbonStyledDecoration(
                        theme,
                        layered,
                        CarbonDecoration(
                          fill: c.layerAccentHover01,
                          radii: theme.radiiFor(
                            const RawCorners.all(RawCorner.extraSmall),
                            Size.square(size),
                          ),
                        ),
                        corners: const RawCorners.all(RawCorner.extraSmall),
                        size: Size.square(size),
                      ),
                      child: Padding(
                        padding: carbonPadding(
                          layered,
                          context,
                          EdgeInsets.zero,
                        ),
                        child: Center(
                          child: Text(
                            '+${words.formatDecimal(rest)}',
                            textScaler: TextScaler.noScaling,
                            style: theme.textTheme.label01
                                .copyWith(
                                  color: c.textPrimary,
                                  fontSize: size * 0.34,
                                )
                                .merge(layered.textStyle)
                                .copyWith(color: layered.foregroundColor),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A badge: a count on a small square of Red 60 at the top end of [child] (a glyph, an
/// avatar); past [maxCount] it reads "99+"; at 0 it hides. In the dark themes it keeps Red 60
/// where Carbon's badge indicator takes `support-error` (Red 50), so its figure reads 5.0:1.
///
/// ```dart
/// CarbonBadge(count: 3, semanticLabel: '3 new notes', child: CarbonIcon(CarbonIcons.notification))
/// ```
///
/// {@category Feedback}
class CarbonBadge extends StatelessWidget {
  /// A badge of [count].
  const CarbonBadge({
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

  /// Overrides, over [CarbonThemeData.badgeStyle]: its plane
  /// ([RawStyle.backgroundColor]), a frame ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline (square unless [RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners] give another), [RawStyle.shadows], the figure's
  /// words ([RawStyle.foregroundColor], [RawStyle.textStyle]), the space round it
  /// and its size (at least 20 by 20 of its own).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `shadows`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([style, theme.badgeStyle], const {});
    final text = count > maxCount
        ? '${words.formatDecimal(maxCount)}+'
        : words.formatDecimal(count);
    final badge = Semantics(
      label: semanticLabel ?? text,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: carbonConstraints(layered, minWidth: 20, minHeight: 20),
        child: CarbonFrame(
          decoration: carbonStyledDecoration(
            theme,
            layered,
            CarbonDecoration(
              // Red 60, the danger button's fill, in every theme: Carbon's
              // badge indicator takes `support-error`, Red 50 in the dark
              // themes, where its white figure reads 3.4:1. A count is text,
              // so it keeps 4.5:1 (5.0:1).
              fill: c.buttonDangerPrimary,
              radii: theme.radiiFor(
                const RawCorners.all(RawCorner.extraSmall),
                const Size(28, 20),
              ),
            ),
            corners: const RawCorners.all(RawCorner.extraSmall),
            size: const Size(28, 20),
          ),
          child: Padding(
            padding: carbonPadding(
              layered,
              context,
              const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                text,
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.4),
                style: theme.textTheme.label01
                    .copyWith(color: c.textOnColor, fontSize: 12, height: 1.1)
                    .merge(layered.textStyle)
                    .copyWith(color: layered.foregroundColor),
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

/// A picture on the next plane up at [aspectRatio], said to a screen reader
/// by [semanticLabel].
///
/// ```dart
/// CarbonMedia(image: const AssetImage('cover.png'), semanticLabel: 'The cover of Middlemarch')
/// ```
///
/// {@category Lists and data}
class CarbonMedia extends StatelessWidget {
  /// [image], framed; a drawn picture glyph while [image] is null.
  const CarbonMedia({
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

  /// Overrides, over [CarbonThemeData.mediaStyle]: its fill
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
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.mediaStyle], const {});
    final direction = Directionality.of(context);
    final ink = carbonStyledDecoration(
      theme,
      layered,
      CarbonDecoration(fill: CarbonLayer.nextOf(context)),
      corners: const RawCorners.all(RawCorner.none),
      size: const Size(320, 240),
    );
    final room = carbonPadding(layered, context, const EdgeInsets.all(3));
    final inset = room.resolve(direction);
    final glyph = layered.iconColor ?? c.textSecondary;
    return carbonSized(
      layered,
      AspectRatio(
        aspectRatio: aspectRatio,
        child: CarbonFrame(
          decoration: ink,
          child: Padding(
            padding: room,
            child: ClipPath(
              clipBehavior: carbonShaped(layered)
                  ? Clip.antiAlias
                  : Clip.hardEdge,
              clipper: CarbonDecorationClipper(
                carbonNested(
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
                    child: carbonGlyph(
                      context,
                      CarbonGlyph.brokenImage,
                      size: layered.iconSize,
                      color: glyph,
                    ),
                  ),
                ),
                null => Semantics(
                  image: true,
                  label: semanticLabel,
                  child: Center(
                    child: carbonGlyph(
                      context,
                      CarbonGlyph.image,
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

/// What a [CarbonStatusView] says.
///
/// {@category Lists and data}
enum CarbonStatus {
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

/// A status view: a glyph drawn in a circle (a spinner while
/// loading), a title, a line of words and the actions under
/// them, centred where something would be. Wrong and offline are said as
/// they arrive.
///
/// ```dart
/// CarbonStatusView(status: CarbonStatus.empty, title: const Text('No books yet'), message: const Text('Add the first to start a shelf.'), actions: [addBook])
/// ```
///
/// {@category Feedback}
class CarbonStatusView extends StatelessWidget {
  /// A status view titled [title].
  const CarbonStatusView({
    super.key,
    required this.status,
    required this.title,
    this.message,
    this.icon,
    this.actions = const [],
    this.style,
  });

  /// What it says.
  final CarbonStatus status;

  /// Its title (a [Text] takes the title style).
  final Widget title;

  /// More words under it.
  final Widget? message;

  /// Its glyph; null: the status's own (an [Icon] is redrawn with square caps).
  final Widget? icon;

  /// Buttons under it.
  final List<Widget> actions;

  /// Overrides, over [CarbonThemeData.statusViewStyle]: the circle round
  /// its glyph (its fill [RawStyle.backgroundColor], its line [RawStyle.side] or
  /// [RawStyle.sideColor], its outline [RawStyle.shape], [RawStyle.borderRadius]
  /// or [RawStyle.corners], [RawStyle.shadows] and its size), the glyph
  /// ([RawStyle.iconColor], [RawStyle.iconSize]), the title's words
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]) and the space round it
  /// all ([RawStyle.padding]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize` and `shadows`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.statusViewStyle], const {});
    final ink = switch (status) {
      CarbonStatus.error => c.supportError,
      CarbonStatus.success => c.supportSuccess,
      CarbonStatus.offline => c.textSecondary,
      CarbonStatus.empty || CarbonStatus.loading => c.interactive,
    };
    final glyph = layered.iconColor ?? ink;
    final glyphSize = layered.iconSize ?? 28;
    final face = carbonIndicatorSize(layered, const Size.square(64));
    final role = switch (status) {
      CarbonStatus.empty => CarbonGlyph.empty,
      CarbonStatus.error => RawGlyph.error,
      CarbonStatus.offline => CarbonGlyph.offline,
      CarbonStatus.success => RawGlyph.success,
      CarbonStatus.loading => RawGlyph.busy,
    };
    return Semantics(
      container: true,
      liveRegion:
          status == CarbonStatus.error || status == CarbonStatus.offline,
      child: Padding(
        padding: carbonPadding(
          layered,
          context,
          const EdgeInsets.symmetric(
            horizontal: CarbonSpacing.spacing05,
            vertical: CarbonSpacing.spacing06,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.fromSize(
              size: face,
              child: status == CarbonStatus.loading
                  ? const Center(child: CarbonSpinner(size: 40))
                  : CarbonFrame(
                      decoration: carbonStyledDecoration(
                        theme,
                        layered,
                        CarbonDecoration(
                          round: true,
                          fill: CarbonColors.mix(ink, 0.1, c.layer01),
                          edge: ink,
                          stroke: theme.stroke,
                        ),
                        corners: const RawCorners.all(RawCorner.full),
                        size: face,
                      ),
                      child: Center(
                        child: icon == null
                            ? carbonGlyph(
                                context,
                                role,
                                size: glyphSize,
                                color: glyph,
                              )
                            : carbonIconAt(
                                icon!,
                                size: glyphSize,
                                color: glyph,
                              ),
                      ),
                    ),
            ),
            const SizedBox(height: CarbonSpacing.spacing05),
            Semantics(
              header: true,
              child: carbonText(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.heading03
                    .merge(layered.textStyle)
                    .copyWith(color: layered.foregroundColor ?? c.textPrimary),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: CarbonSpacing.spacing03),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: carbonText(
                  message!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.body01.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ),
            ],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: CarbonSpacing.spacing06),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: CarbonSpacing.spacing03,
                runSpacing: CarbonSpacing.spacing03,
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
      ..add(EnumProperty<CarbonStatus>('status', status))
      ..add(StringProperty('title', carbonTextOf(title)));
  }
}

/// One term of a [CarbonDescriptionList].
///
/// {@category Lists and data}
@immutable
class CarbonDescription {
  /// [term] and what it is.
  const CarbonDescription(this.term, this.description);

  /// The term.
  final String term;

  /// What it is.
  final String description;
}

/// A description list: each term in the muted text colour and its value in
/// the text colour, side by side where there is space and stacked where there is
/// not, a light rule between entries.
///
/// ```dart
/// CarbonDescriptionList(entries: const [CarbonDescription('Author', 'George Eliot')])
/// ```
///
/// {@category Lists and data}
class CarbonDescriptionList extends StatelessWidget {
  /// A list of [entries].
  const CarbonDescriptionList({super.key, required this.entries, this.style});

  /// The entries.
  final List<CarbonDescription> entries;

  /// Overrides, over [CarbonThemeData.descriptionListStyle]: each value's
  /// words ([RawStyle.foregroundColor], [RawStyle.textStyle]), the lines between
  /// entries ([RawStyle.side], else [RawStyle.sideColor]), each entry's space
  /// ([RawStyle.padding]) and its size. `fill`, `shape`, `borderRadius`,
  /// `corners`, `depth` and `shadows` don't apply: a list of terms has no
  /// surface.
  ///
  /// Reads only `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.descriptionListStyle], const {});
    final term = theme.textTheme.helperText01.copyWith(color: c.textSecondary);
    final value = theme.textTheme.body01
        .merge(layered.textStyle)
        .copyWith(color: layered.foregroundColor ?? c.textPrimary);
    final rule = layered.side;
    final room = carbonPadding(
      layered,
      context,
      const EdgeInsets.symmetric(vertical: CarbonSpacing.spacing03),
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
                CarbonRule(
                  color: rule?.style == BorderStyle.none
                      ? const Color(0x00000000)
                      : rule?.color ?? layered.sideColor ?? c.borderSubtle01,
                  width: rule?.width ?? 1.2,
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
    return carbonSized(layered, list);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// Carbon's skeleton: a `skeleton-background` block where words or a
/// picture will be, with Carbon's `skeleton-element` sweeping across it
/// every 3 s; with the platform's animations off the element stands over
/// the whole block, as Carbon's. A screen reader skips it unless it has a
/// [semanticLabel].
///
/// ```dart
/// const CarbonSkeleton(width: 160)
/// ```
///
/// {@category Feedback}
class CarbonSkeleton extends StatefulWidget {
  /// A block [width] by [height]; null width fills the row.
  const CarbonSkeleton({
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

  /// Overrides, over [CarbonThemeData.skeletonStyle]: the block's plane
  /// ([RawStyle.backgroundColor]), the element that sweeps it ([RawStyle.foregroundColor]),
  /// its outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners]) and its size.
  ///
  /// Reads only `fill`, `foreground`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize` and `fixedSize`.
  final CarbonStyle? style;

  @override
  State<CarbonSkeleton> createState() => _CarbonSkeletonState();
}

class _CarbonSkeletonState extends State<CarbonSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  );
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_still) {
      _sweep.stop();
    } else if (!_sweep.isAnimating) {
      _sweep.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([widget.style, theme.skeletonStyle], const {});
    final given = layered.fixedSize;
    final height =
        widget.height ?? carbonIndicatorSize(layered, const Size(0, 16)).height;
    final width = widget.round
        ? height
        : widget.width ??
              (given != null && given.width.isFinite ? given.width : null);
    final outline = carbonShaped(layered)
        ? carbonStyledDecoration(
            theme,
            layered,
            CarbonDecoration(round: widget.round),
            corners: const RawCorners.all(RawCorner.small),
            size: Size(width ?? 160, height),
          )
        : null;
    final block = SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _SkeletonPainter(
          plane: layered.backgroundColor ?? c.skeletonBackground,
          element: layered.foregroundColor ?? c.skeletonElement,
          sweep: _still ? null : _sweep,
          round: widget.round,
          outline: outline,
          direction: Directionality.of(context),
        ),
      ),
    );
    final label = widget.semanticLabel;
    final sized = carbonSized(layered, block);
    return label == null
        ? ExcludeSemantics(child: sized)
        : Semantics(label: label, child: sized);
  }
}

class _SkeletonPainter extends CustomPainter {
  _SkeletonPainter({
    required this.plane,
    required this.element,
    required this.sweep,
    required this.round,
    this.outline,
    this.direction = TextDirection.ltr,
  }) : super(repaint: sweep);

  final Color plane;
  final Color element;
  final Animation<double>? sweep;
  final bool round;
  final CarbonDecoration? outline;
  final TextDirection direction;

  // Carbon's `skeleton` keyframes: the element's width and opacity at each
  // step, every step eased in and out.
  static const _widths = <(double, double)>[
    (0, 0),
    (.20, 1),
    (.28, 1),
    (.51, 0),
    (.58, 0),
    (.82, 1),
    (.83, 1),
    (.96, 0),
    (1, 0),
  ];
  static const _opacities = <(double, double)>[(0, .3), (.20, 1), (1, .3)];

  static double _at(List<(double, double)> keys, double t) {
    for (var i = 1; i < keys.length; i++) {
      final (t1, v1) = keys[i];
      if (t <= t1) {
        final (t0, v0) = keys[i - 1];
        return v0 +
            (v1 - v0) * Curves.easeInOut.transform((t - t0) / (t1 - t0));
      }
    }
    return keys.last.$2;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final drawn = outline;
    canvas.save();
    if (drawn != null) {
      canvas.clipPath(carbonDecorationOutline(drawn, rect, direction));
    } else if (round) {
      canvas.clipPath(Path()..addOval(rect));
    }
    canvas.drawRect(rect, Paint()..color = plane);
    // Still (the platform's animations off), the element covers the block,
    // as Carbon's with `animation: none`.
    final t = sweep?.value;
    final share = t == null ? 1.0 : _at(_widths, t);
    if (share > 0) {
      final opacity = t == null ? 1.0 : _at(_opacities, t);
      // It grows from the start, shrinks to the end, grows back from the
      // end and shrinks to the start.
      final fromEnd = t != null && t > .24 && t < .825;
      final fromLeft = fromEnd == (direction == TextDirection.rtl);
      final wide = size.width * share;
      canvas.drawRect(
        Rect.fromLTWH(fromLeft ? 0 : size.width - wide, 0, wide, size.height),
        Paint()..color = element.withValues(alpha: element.a * opacity),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SkeletonPainter old) =>
      old.outline != outline ||
      old.direction != direction ||
      old.plane != plane ||
      old.element != element ||
      old.sweep != sweep ||
      old.round != round;
}

/// A meter: a measure (not a task's progress) as an 8 px track on the
/// tonal plane filled up to [value]; at or past [high] the fill turns to
/// the warning's, and a warning glyph by the figure says so too. Its [label] and figure stand over it.
///
/// ```dart
/// const CarbonMeter(value: 0.62, label: Text('Shelf space'))
/// ```
///
/// {@category Feedback}
class CarbonMeter extends StatelessWidget {
  /// A meter at [value] of [max].
  const CarbonMeter({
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

  /// The measure in words; null: a percentage in the app's words.
  final Widget? valueText;

  /// What a screen reader hears it named; null: [label]'s words.
  final String? semanticLabel;

  /// Overrides, over [CarbonThemeData.meterStyle]: the measure's text colour below
  /// [high] ([RawStyle.foregroundColor]), the track it fills (its plane
  /// [RawStyle.backgroundColor], its line [RawStyle.side] or [RawStyle.sideColor], its
  /// outline [RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners], [RawStyle.shadows], its height and the space
  /// round the text colour, [RawStyle.padding]), the label's words
  /// ([RawStyle.textStyle]) and the warning glyph ([RawStyle.iconColor],
  /// [RawStyle.iconSize]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize` and `shadows`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([style, theme.meterStyle], const {});
    final share = (value / max).clamp(0.0, 1.0);
    final over = high != null && value >= high!;
    final percent = words.formatPercent(share);
    final said = carbonTextOf(valueText) ?? percent;
    final name = semanticLabel ?? carbonTextOf(label);
    final ink = over
        ? c.supportWarning
        : layered.foregroundColor ?? c.interactive;
    final track = carbonIndicatorSize(layered, const Size(0, 8)).height;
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
            spacing: CarbonSpacing.spacing03,
            children: [
              carbonText(
                label,
                style: theme.textTheme.body01
                    .merge(layered.textStyle)
                    .copyWith(color: c.textPrimary),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (over) ...[
                    carbonGlyph(
                      context,
                      RawGlyph.warning,
                      size: layered.iconSize ?? 16,
                      color: layered.iconColor ?? c.textPrimary,
                    ),
                    const SizedBox(width: CarbonSpacing.spacing02),
                  ],
                  Flexible(
                    child: carbonText(
                      valueText ?? Text(percent),
                      style: theme.textTheme.bodyCompact01.tabular.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: CarbonSpacing.spacing02),
          SizedBox(
            height: track,
            child: CarbonFrame(
              decoration: carbonStyledDecoration(
                theme,
                layered,
                CarbonDecoration(fill: c.layerAccent01),
                corners: const RawCorners.all(RawCorner.none),
                size: Size(240, track),
              ),
              child: Padding(
                padding: carbonPadding(layered, context, EdgeInsets.zero),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: share,
                    heightFactor: 1,
                    child: ColoredBox(color: ink),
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
      ..add(StringProperty('label', carbonTextOf(label)));
  }
}

/// Carbon's inline notification (`InlineNotification`): a status across
/// the page, at least 48 high and as wide as it may be up to Carbon's
/// breakpoint widths (288, 608 from `md`, 736 from `lg`, 832 at `max`).
/// High contrast by default (`background-inverse`, `text-inverse`), or
/// [lowContrast] (`notification-background-*`, `text-primary`, a 1 px frame
/// at 40 %); a 3 px rule down its start and the 20 status icon in the
/// tone's `support` colour, the title in `heading-compact-01` with the
/// [message] beside it in `body-compact-01`, [actions] at its end (under
/// the text below Carbon's `md`, as Carbon's) and, with
/// [onClose], Carbon's 48 close key. With [live] a screen reader says it as
/// it arrives.
///
/// ```dart
/// const CarbonBanner(title: Text('Sync is paused'), message: Text('Changes stay on this device.'), tone: CarbonTone.warning)
/// ```
///
/// {@category Feedback}
class CarbonBanner extends StatelessWidget {
  /// A banner titled [title].
  const CarbonBanner({
    super.key,
    required this.title,
    this.message,
    this.tone = CarbonTone.info,
    this.icon,
    this.actions = const [],
    this.lowContrast = false,
    this.onClose,
    this.live = false,
    this.style,
  });

  /// What it says first, in `heading-compact-01` (a [Text] takes it).
  final Widget title;

  /// Carbon's subtitle, beside the title in `body-compact-01`.
  final Widget? message;

  /// Its kind: info, success, warning or danger (Carbon's error);
  /// neutral is Carbon's `info-square`.
  final CarbonTone tone;

  /// Its glyph; null: Carbon's status icon for [tone].
  final Widget? icon;

  /// Keys at its end (Carbon's actionable notification).
  final List<Widget> actions;

  /// Carbon's `lowContrast`.
  final bool lowContrast;

  /// Called by the close key; null: no close key (`hideCloseButton`).
  final VoidCallback? onClose;

  /// Whether a screen reader says it as it arrives.
  final bool live;

  /// Overrides, over [CarbonThemeData.bannerStyle]: its plane
  /// ([RawStyle.backgroundColor]), its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]), [RawStyle.shadows], its
  /// words ([RawStyle.foregroundColor], [RawStyle.textStyle]), its glyph
  /// ([RawStyle.iconColor], [RawStyle.iconSize]) and its size.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize` and `shadows`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.bannerStyle], const {});
    final look = carbonNotificationColors(c, tone, lowContrast: lowContrast);
    final words = layered.foregroundColor ?? look.text;
    final glyphColor = layered.iconColor ?? look.icon;
    final glyphSize = layered.iconSize ?? 20;
    final wide = MediaQuery.sizeOf(context).width;
    final most = wide >= 1584
        ? 832.0
        : wide >= 1056
        ? 736.0
        : wide >= 672
        ? 608.0
        : 288.0;
    final close = onClose;
    // Below Carbon's md the actions wrap under the words
    // (`flex-wrap: wrap`), 40 in from the rule.
    final narrow = most == 288;
    // Carbon's ghost actions on the notification: `link-inverse` words,
    // `background-inverse-hover` under a pointer and the inverse focus on
    // the high-contrast plane; `notification-action-hover` on the low one.
    final keys = CarbonTheme(
      data: theme.copyWith(
        colors: lowContrast
            ? c.copyWith(
                backgroundHover: c.notificationActionHover,
                backgroundActive: c.notificationActionHover,
              )
            : c.copyWith(
                linkPrimary: c.linkInverse,
                linkPrimaryHover: c.linkInverse,
                backgroundHover: c.backgroundInverseHover,
                backgroundActive: c.backgroundInverseHover,
                focus: c.focusInverse,
              ),
      ),
      child: Wrap(
        spacing: CarbonSpacing.spacing03,
        runSpacing: CarbonSpacing.spacing02,
        children: actions,
      ),
    );
    final body = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            // The 3 px rule and Carbon's 13 after it; 13 at the end.
            padding: carbonPadding(
              layered,
              context,
              const EdgeInsetsDirectional.only(start: 16, end: 13),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: icon == null
                          ? carbonNotificationGlyph(
                              tone,
                              glyphColor,
                              size: glyphSize,
                            )
                          : carbonIconAt(
                              icon!,
                              size: glyphSize,
                              color: glyphColor,
                            ),
                    ),
                    const SizedBox(width: CarbonSpacing.spacing05),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        child: Wrap(
                          children: [
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 4),
                              child: carbonText(
                                title,
                                style: theme.textTheme.headingCompact01
                                    .merge(layered.textStyle)
                                    .copyWith(color: words),
                              ),
                            ),
                            if (message != null)
                              carbonText(
                                message!,
                                style: theme.textTheme.bodyCompact01.copyWith(
                                  color: words,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (actions.isNotEmpty && !narrow) ...[
                      const SizedBox(width: CarbonSpacing.spacing05),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: CarbonSpacing.spacing03,
                        ),
                        child: keys,
                      ),
                    ],
                  ],
                ),
                if (actions.isNotEmpty && narrow)
                  Padding(
                    // 43 from the box's edge: the 3 px rule and 40.
                    padding: const EdgeInsetsDirectional.only(
                      start: 27,
                      bottom: CarbonSpacing.spacing03,
                    ),
                    child: keys,
                  ),
              ],
            ),
          ),
        ),
        if (close != null)
          CarbonNotificationClose(
            color: look.close,
            focus: look.focus,
            onPressed: close,
          ),
      ],
    );
    return Semantics(
      container: true,
      liveRegion: live,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: most),
        child: SizedBox(
          width: double.infinity,
          child: carbonSized(
            layered,
            CustomPaint(
              foregroundPainter: lowContrast
                  ? CarbonNotificationFramePainter(
                      look.rule,
                      Directionality.of(context),
                    )
                  : null,
              child: CarbonFrame(
                decoration: carbonStyledDecoration(
                  theme,
                  layered,
                  CarbonDecoration(
                    fill: look.fill,
                    rules: [
                      CarbonLine(
                        side: CarbonSide.start,
                        color: look.rule,
                        width: 3,
                      ),
                    ],
                  ),
                  corners: const RawCorners.all(RawCorner.none),
                  size: const Size(608, 48),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: body,
                ),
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
      ..add(StringProperty('title', carbonTextOf(title)))
      ..add(EnumProperty<CarbonTone>('tone', tone));
  }
}
