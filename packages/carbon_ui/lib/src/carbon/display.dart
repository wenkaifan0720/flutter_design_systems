/// Components that show something: a spinner, a timeline, avatars, a badge, a picture, a status view, a description
/// list, a placeholder, a meter and a banner.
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
import 'parts/chart_inks.dart';
import 'parts/notification.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// A spinner that shows that something is loading, or with a [value] how much is done.
///
/// ```dart
/// const CarbonSpinner()
/// ```
///
/// {@category Feedback}
class CarbonSpinner extends StatefulWidget {
  /// A spinner that turns, or that shows [value].
  const CarbonSpinner({
    super.key,
    this.value,
    this.size,
    this.color,
    this.semanticLabel,
    this.style,
  });

  /// How much is done, from 0 to 1; null when that isn't known.
  final double? value;

  /// Its width and height; null uses the style's size, or 88.
  final double? size;

  /// Its colour; null uses the style's `foregroundColor`, or the accent colour.
  final Color? color;

  /// The name for a screen reader; "Loading" when null.
  final String? semanticLabel;

  /// Its style, over [CarbonThemeData.spinnerStyle]. `side` and `sideColor` are the ring behind the moving line, the
  /// width of `side` is that of both.
  ///
  /// Uses only `foregroundColor`, `sideColor`, `side`, `minimumSize`, `maximumSize` and `fixedSize`.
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

/// An event in a [CarbonTimeline].
///
/// {@category Lists and data}
@immutable
class CarbonTimelineEntry {
  /// An event titled [title].
  const CarbonTimelineEntry({
    required this.title,
    this.time,
    this.body,
    this.done = true,
    this.mark,
  });

  /// What happened.
  final String title;

  /// When it happened, as a text.
  final String? time;

  /// A second text below the title.
  final String? body;

  /// Whether it has happened: its square is filled.
  final bool done;

  /// Something in place of the square, such as a `CarbonWorkMark`.
  final Widget? mark;
}

/// Events below each other along a line, with their times.
///
/// ```dart
/// CarbonTimeline(entries: const [CarbonTimelineEntry(title: 'Started Middlemarch', time: 'Nov 2, 2026')])
/// ```
///
/// {@category Lists and data}
class CarbonTimeline extends StatelessWidget {
  /// A timeline of [entries].
  const CarbonTimeline({super.key, required this.entries, this.style});

  /// The events, oldest first.
  final List<CarbonTimelineEntry> entries;

  /// Its style, over [CarbonThemeData.timelineStyle]. `backgroundColor` is the filled squares, `side` and `sideColor`
  /// are the line and the open squares, `foregroundColor` and `textStyle` the titles.
  ///
  /// Doesn't use `iconColor`, `shape`, `borderRadius`, `corners`, `iconSize`, `shadows` and `overlayColor`.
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
    // A mark of the app's own grows with the text, and its column with it.
    final room = entries.any((e) => e.mark != null)
        ? carbonRem(context, _TimelinePainter.top * 2)
        : _TimelinePainter.top * 2;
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
                  width: room + 8,
                  child: CustomPaint(
                    painter: _TimelinePainter(
                      done: e.done,
                      hasMark: e.mark != null,
                      nextHasMark:
                          i + 1 < entries.length && entries[i + 1].mark != null,
                      middle: room / 2,
                      first: i == 0,
                      last: i == entries.length - 1,
                      ink: layered.backgroundColor ?? c.interactive,
                      mark: mark ?? c.borderStrong01,
                      line: mark ?? c.borderSubtle01,
                      width: side?.width,
                    ),
                    child: e.mark == null
                        ? null
                        : Align(
                            alignment: Alignment.topCenter,
                            child: SizedBox(
                              height: room,
                              child: OverflowBox(
                                maxWidth: double.infinity,
                                maxHeight: double.infinity,
                                child: e.mark,
                              ),
                            ),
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
    required this.hasMark,
    required this.nextHasMark,
    required this.middle,
    required this.first,
    required this.last,
    required this.ink,
    required this.mark,
    required this.line,
    required this.width,
  });

  final bool done;

  /// Whether this event has its own [CarbonTimelineEntry.mark], and the next one. The line leaves room for it.
  final bool hasMark;
  final bool nextHasMark;

  /// How far down the square is: in the middle of the first line.
  final double middle;
  final bool first;
  final bool last;
  final Color ink;
  final Color mark;
  final Color line;
  final double? width;

  // The first line's middle at 100 % text, and half a mark's height.
  static const double top = 10;

  @override
  void paint(Canvas canvas, Size size) {
    // A square marker on the first line's middle, a hairline down through
    // the entries, broken round it.
    final r = hasMark ? middle : 5.0;
    final x = size.width / 2;
    final w = width ?? 1;
    final rule = Paint()..color = line;
    if (!first && !hasMark) {
      canvas.drawRect(
        Rect.fromLTRB(x - w / 2, 0, x + w / 2, middle - r - 2),
        rule,
      );
    }
    if (!last) {
      canvas.drawRect(
        Rect.fromLTRB(
          x - w / 2,
          middle + r + 2,
          x + w / 2,
          size.height - (nextHasMark ? 2 : 0),
        ),
        rule,
      );
    }
    if (hasMark) return;
    final dot = Rect.fromCircle(center: Offset(x, middle), radius: r);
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
      old.hasMark != hasMark ||
      old.nextHasMark != nextHasMark ||
      old.middle != middle ||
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

/// A person's picture, or their initials when there is none.
///
/// ```dart
/// const CarbonAvatar(name: 'Mary Ann Evans')
/// ```
///
/// {@category Lists and data}
class CarbonAvatar extends StatelessWidget {
  /// The avatar of [name].
  const CarbonAvatar({
    super.key,
    required this.name,
    this.image,
    this.size,
    this.style,
  });

  /// The person's name, which a screen reader reads.
  final String name;

  /// The picture; null shows the initials.
  final ImageProvider? image;

  /// Its width and height; null uses the style's size, or 32.
  final double? size;

  /// Its style, over [CarbonThemeData.avatarStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `overlayColor`.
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

/// Avatars side by side. After [max] it shows how many more there are, such as "+3".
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

  /// How many avatars show.
  final int max;

  /// The width and height of each; null uses the style's size, or 32.
  final double? size;

  /// The style of the number at the end, and of each avatar without its own, over [CarbonThemeData.avatarStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `overlayColor`.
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
    // Side by side, 2 px apart: a square under another only looks like a
    // narrower one, its initials off centre.
    final step = size + 2;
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
                            // "+2" in either direction.
                            textDirection: TextDirection.ltr,
                            textScaler: TextScaler.noScaling,
                            style: theme.textTheme.label01
                                .copyWith(
                                  color: c.textPrimary,
                                  fontSize: size * 0.34,
                                  height: 1,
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

/// A number at the corner of [child], such as an icon or an avatar. It is hidden at 0.
///
/// ```dart
/// CarbonBadge(count: 3, semanticLabel: '3 new notes', child: CarbonIcon(CarbonIcons.notification))
/// ```
///
/// {@category Feedback}
class CarbonBadge extends StatelessWidget {
  /// A badge that shows [count].
  const CarbonBadge({
    super.key,
    required this.count,
    this.child,
    this.maxCount = 99,
    this.semanticLabel,
    this.style,
  });

  /// The number.
  final int count;

  /// What it stands on; null shows only the number.
  final Widget? child;

  /// The highest number it shows; above it there is a plus, such as "99+".
  final int maxCount;

  /// The name for a screen reader, such as "3 new notes"; null reads the number.
  final String? semanticLabel;

  /// Its style, over [CarbonThemeData.badgeStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `overlayColor`.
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
              heightFactor: 1,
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

/// A picture in a frame of a fixed shape. While [image] is null or can't be loaded, it shows an icon.
///
/// ```dart
/// CarbonMedia(image: const AssetImage('cover.png'), semanticLabel: 'The cover of Middlemarch')
/// ```
///
/// {@category Lists and data}
class CarbonMedia extends StatelessWidget {
  /// A frame with [image].
  const CarbonMedia({
    super.key,
    required this.image,
    required this.semanticLabel,
    this.aspectRatio = 4 / 3,
    this.fit = BoxFit.cover,
    this.style,
  });

  /// The picture; null while there is none.
  final ImageProvider? image;

  /// What the picture shows, for a screen reader.
  final String semanticLabel;

  /// Its width divided by its height.
  final double aspectRatio;

  /// How the picture fills the frame.
  final BoxFit fit;

  /// The style of the frame, over [CarbonThemeData.mediaStyle]. `padding` is the space between the frame and the
  /// picture; `iconColor` and `iconSize` are for the icon in place of it.
  ///
  /// Doesn't use `foregroundColor`, `textStyle` and `overlayColor`.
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

/// What a [CarbonStatusView] is about.
///
/// {@category Lists and data}
enum CarbonStatus {
  /// There is nothing here yet.
  empty,

  /// Something went wrong.
  error,

  /// There is no connection.
  offline,

  /// Something went well.
  success,

  /// Something is loading.
  loading,
}

/// A message in place of the content: nothing there yet, an error, no connection, a success or loading. It has an icon,
/// a title and room for buttons.
///
/// A screen reader reads an error and a lost connection right away.
///
/// ```dart
/// CarbonStatusView(status: CarbonStatus.empty, title: const Text('No books yet'), message: const Text('Add the first to start a shelf.'), actions: [addBook])
/// ```
///
/// {@category Feedback}
class CarbonStatusView extends StatelessWidget {
  /// A message titled [title].
  const CarbonStatusView({
    super.key,
    required this.status,
    required this.title,
    this.message,
    this.icon,
    this.actions = const [],
    this.style,
  });

  /// What it is about.
  final CarbonStatus status;

  /// The title, usually a [Text].
  final Widget title;

  /// A longer text below the title.
  final Widget? message;

  /// The icon; null uses the one of [status]. While loading there is a spinner instead.
  final Widget? icon;

  /// The buttons below the text.
  final List<Widget> actions;

  /// Its style, over [CarbonThemeData.statusViewStyle]. `foregroundColor` and `textStyle` are the title's, `padding` is
  /// around everything, the rest is for the circle with the icon.
  ///
  /// Doesn't use `overlayColor`.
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

/// A term and its description in a [CarbonDescriptionList].
///
/// {@category Lists and data}
@immutable
class CarbonDescription {
  /// [term] with its [description].
  const CarbonDescription(this.term, this.description);

  /// The term, such as "Author".
  final String term;

  /// What it is.
  final String description;
}

/// Terms with their descriptions, such as the details of an order. They stand side by side from a width of 420, and
/// below each other when there is less room.
///
/// ```dart
/// CarbonDescriptionList(entries: const [CarbonDescription('Author', 'George Eliot')])
/// ```
///
/// {@category Lists and data}
class CarbonDescriptionList extends StatelessWidget {
  /// A list of [entries].
  const CarbonDescriptionList({super.key, required this.entries, this.style});

  /// The terms with their descriptions.
  final List<CarbonDescription> entries;

  /// Its style, over [CarbonThemeData.descriptionListStyle]. `foregroundColor` and `textStyle` are the descriptions',
  /// `side` and `sideColor` the lines, `padding` is around each entry.
  ///
  /// Uses only `foregroundColor`, `sideColor`, `side`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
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

/// A placeholder in the shape of what is loading, such as a line of text or a picture.
///
/// ```dart
/// const CarbonSkeleton(width: 160)
/// ```
///
/// {@category Feedback}
class CarbonSkeleton extends StatefulWidget {
  /// A placeholder of [width] by [height].
  const CarbonSkeleton({
    super.key,
    this.width,
    this.height,
    this.round = false,
    this.semanticLabel,
    this.style,
  });

  /// Its width; null uses the style's, or fills the width. Where the width has no limit, as in a [Row], it is 160.
  final double? width;

  /// Its height; null uses the style's, or 16.
  final double? height;

  /// Whether it is a circle, such as for an avatar; [height] is its size.
  final bool round;

  /// The name for a screen reader; null hides it from one.
  final String? semanticLabel;

  /// Its style, over [CarbonThemeData.skeletonStyle]. `foregroundColor` is what moves over it.
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `shape`, `borderRadius`, `corners`, `minimumSize`, `maximumSize`
  /// and `fixedSize`.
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
    _still = rawReduceMotionOf(context);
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
    final block = LimitedBox(
      maxWidth: width ?? 160,
      child: SizedBox(
        width: width ?? double.infinity,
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

/// A bar that shows how much of something is used, such as storage. From [high] on it turns yellow, with a warning
/// icon.
///
/// For the progress of a task use a [CarbonProgressBar].
///
/// ```dart
/// const CarbonMeter(value: 0.62, label: Text('Shelf space'))
/// ```
///
/// {@category Feedback}
class CarbonMeter extends StatelessWidget {
  /// A bar at [value] of [max].
  const CarbonMeter({
    super.key,
    required this.value,
    required this.label,
    this.max = 1,
    this.high,
    this.valueText,
    this.semanticLabel,
    this.style,
  }) : assert(max > 0, 'max is above 0'),
       parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = false,
       onActivePartChanged = null;

  /// A bar divided into [parts], with the name and the value of each below it.
  ///
  /// Pressing a part, moving the mouse over it or the arrow keys pick it.
  ///
  /// ```dart
  /// CarbonMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], label: const Text('Storage'), total: 256, freeLabel: 'Free', formatValue: (value) => '$value GB')
  /// ```
  const CarbonMeter.parts(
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

  /// The parts of [CarbonMeter.parts]; null for a bar with one value.
  final List<RawMeterPart>? parts;

  /// The whole; null is the sum of the [parts], and so is less than that.
  final double? total;

  /// The name of what is left of [total], such as "Free", which can then be picked too; null for none.
  final String? freeLabel;

  /// Writes a value with its unit, such as "84 GB"; null writes only the number.
  final String Function(double value)? formatValue;

  /// Whether the names and values are listed below the bar.
  final bool legend;

  /// Called with the index of the part that is picked, with the number of [parts] for what is left, or with null when
  /// none is.
  final ValueChanged<int?>? onActivePartChanged;

  /// How much is used.
  final double value;

  /// The label above it, usually a [Text].
  final Widget label;

  /// The most it can be.
  final double max;

  /// The value from which it is high; null for never.
  final double? high;

  /// The text at the end of the label; null shows a percentage, and nothing for [CarbonMeter.parts].
  final Widget? valueText;

  /// The name for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// Its style, over [CarbonThemeData.meterStyle]. `foregroundColor` is the filled length of the bar, `textStyle` the
  /// label's, `iconColor` and `iconSize` are for the warning; the rest is for the bar, whose height comes from the
  /// size.
  ///
  /// Doesn't use `overlayColor`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    if (parts != null) return _PartsMeter(this);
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
      ..add(StringProperty('label', carbonTextOf(label)))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'formatValue',
          formatValue,
        ),
      )
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onActivePartChanged',
          onActivePartChanged,
        ),
      );
  }
}

// Carbon Charts' proportional meter: the parts in their track, square and 1
// apart, under them a square of each one's colour, its name and its value.
class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final CarbonMeter meter;

  // Between two parts, and the least a part is drawn at.
  static const double _gap = 1, _least = 3;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([meter.style, theme.meterStyle], const {});
    final height = carbonIndicatorSize(layered, const Size(0, 8)).height;
    final track = carbonStyledDecoration(
      theme,
      layered,
      const CarbonDecoration(),
      corners: const RawCorners.all(RawCorner.none),
      size: Size(240, height),
    );
    return RawPartsMeter(
      parts: meter.parts!,
      total: meter.total,
      freeLabel: meter.freeLabel,
      formatValue: meter.formatValue,
      onActivePartChanged: meter.onActivePartChanged,
      semanticLabel: meter.semanticLabel ?? carbonTextOf(meter.label) ?? '',
      motion: const RawMotion.timed(
        duration: CarbonMotion.moderate02,
        curve: CarbonMotion.standardCurve,
      ),
      builder: (context, details) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: CarbonSpacing.spacing03,
            children: [
              carbonText(
                meter.label,
                style: theme.textTheme.body01
                    .merge(layered.textStyle)
                    .copyWith(color: c.textPrimary),
              ),
              if (meter.valueText case final said?)
                carbonText(
                  said,
                  style: theme.textTheme.bodyCompact01.tabular.copyWith(
                    color: c.textSecondary,
                  ),
                ),
            ],
          ),
          RawPartsMeterBar(
            child: Padding(
              // More to point at than the track itself.
              padding: const EdgeInsets.symmetric(
                vertical: CarbonSpacing.spacing03,
              ),
              child: SizedBox(
                height: height,
                child: CarbonFrame(
                  decoration: track,
                  child: Padding(
                    padding: carbonPadding(layered, context, EdgeInsets.zero),
                    child: LayoutBuilder(
                      builder: (context, box) => _track(
                        context,
                        details,
                        layered.backgroundColor ?? c.layerAccent01,
                        box.maxWidth,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (meter.legend)
            Wrap(
              spacing: CarbonSpacing.spacing03,
              children: [
                for (var i = 0; i < details.parts.length; i++)
                  _entry(context, details, i),
                if (details.free != null)
                  _entry(context, details, details.parts.length),
              ],
            ),
        ],
      ),
    );
  }

  Color _colorOf(CarbonColors c, RawPartsMeterDetails details, int i) =>
      details.parts[i].color ?? carbonSeriesColor(c, i);

  Widget _track(
    BuildContext context,
    RawPartsMeterDetails details,
    Color empty,
    double width,
  ) {
    final c = CarbonTheme.of(context).colors;
    final active = details.active;
    Widget at(int? index, double start, double end, Color color) =>
        PositionedDirectional(
          start: start,
          width: math.max(0, end - start),
          top: 0,
          bottom: 0,
          child: AnimatedOpacity(
            opacity: active == null || active == index ? 1 : .3,
            duration: rawReduceMotionOf(context)
                ? Duration.zero
                : CarbonMotion.fast02,
            curve: CarbonMotion.standardCurve,
            child: ColoredBox(color: color),
          ),
        );
    final pieces = <Widget>[];
    var from = 0.0;
    for (final (i, part) in details.parts.indexed) {
      if (part.share <= 0) continue;
      final start = math.max(from, part.start * width);
      final end = math.max(
        start + _least,
        math.min((part.start + part.share) * width - _gap, width),
      );
      from = end + _gap;
      pieces.add(at(i, start, end, _colorOf(c, details, i)));
    }
    // What is free, or only empty, is the track after them.
    if (from < width) {
      final free = details.free == null ? null : details.parts.length;
      pieces.add(at(free, from, width, empty));
    }
    return Stack(children: pieces);
  }

  Widget _entry(BuildContext context, RawPartsMeterDetails details, int i) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final free = i == details.parts.length;
    final part = free ? details.free! : details.parts[i];
    final picked = details.active == i;
    final square = MediaQuery.textScalerOf(context).scale(12);
    return RawPartsMeterItem(
      index: i,
      child: CarbonFocusBorder(
        shown: picked && details.states.contains(WidgetState.focused),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: RawTapTargets.of(context).sizeOn().height,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CarbonSpacing.spacing02,
              vertical: CarbonSpacing.spacing02,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: CarbonSpacing.spacing03,
              children: [
                Container(
                  width: square,
                  height: square,
                  decoration: BoxDecoration(
                    color: free ? null : _colorOf(c, details, i),
                    // What is free is an empty place, as in the track.
                    border: free ? Border.all(color: c.borderStrong01) : null,
                  ),
                ),
                Flexible(
                  child: DefaultTextStyle.merge(
                    style: theme.textTheme.label01.copyWith(
                      color: c.textPrimary,
                    ),
                    child: Wrap(
                      spacing: CarbonSpacing.spacing03,
                      children: [
                        Text(part.label),
                        Text(
                          part.valueText,
                          style: TextStyle(
                            color: picked ? c.textPrimary : c.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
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
}

/// A message on the page about its state, such as a warning; Carbon's inline notification. For a short message that
/// goes away by itself use a toast.
///
/// It gets no wider than 288 to 832, by the width of the window.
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

  /// The title, usually a [Text].
  final Widget title;

  /// The text after the title.
  final Widget? message;

  /// What it means, which gives it its colour and its icon.
  final CarbonTone tone;

  /// The icon; null uses the one of [tone].
  final Widget? icon;

  /// Buttons at its end, or below the text in a narrow window.
  final List<Widget> actions;

  /// Whether it has a light tint of its [tone]. Otherwise it is dark in light mode and light in dark mode.
  final bool lowContrast;

  /// Called by the close button; null for a banner without one.
  final VoidCallback? onClose;

  /// Whether a screen reader reads it as soon as it appears.
  final bool live;

  /// Its style, over [CarbonThemeData.bannerStyle].
  ///
  /// Doesn't use `overlayColor`.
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
