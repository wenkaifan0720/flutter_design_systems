/// Sketch's display parts: a timeline, avatars, a badge, a framed image,
/// a status view (empty, wrong, offline, done, loading), a description
/// list, a skeleton, a meter, a banner and a spinner.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'feedback.dart' show SketchTone;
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
class SketchSpinner extends StatefulWidget {
  /// A spinner; [value] 0 to 1 draws a share, null turns.
  const SketchSpinner({
    super.key,
    this.value,
    this.size = 28,
    this.color,
    this.semanticLabel,
  });

  /// The share done, 0 to 1; null while it is not known.
  final double? value;

  /// Its side.
  final double size;

  /// Its ink; null: the theme's accent.
  final Color? color;

  /// What a screen reader hears; null: the app's "Loading".
  final String? semanticLabel;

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
    final ink = widget.color ?? theme.colors.accent;
    final v = widget.value;
    return Semantics(
      label: widget.semanticLabel ?? words.loadingLabel,
      value: v == null ? null : words.formatPercent(v.clamp(0.0, 1.0)),
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _turn,
          builder: (context, _) => CustomPaint(
            painter: _SpinPainter(
              color: ink,
              track: theme.colors.hairline,
              share: v?.clamp(0.0, 1.0) ?? 0.7,
              turn: v == null ? _turn.value : 0,
              stroke: math.max(2, widget.size / 10),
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
    final rect = (Offset.zero & size).deflate(stroke);
    final loop = SketchPencil.loop(
      0x7370,
      RRect.fromRectAndRadius(rect, Radius.circular(rect.width / 2)),
      wobble: 0.6,
      over: 0,
    );
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawPath(loop, pen..color = track);
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..rotate(turn * 2 * math.pi)
      ..translate(-size.width / 2, -size.height / 2)
      ..drawPath(SketchPencil.drawn(loop, share), pen..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(_SpinPainter old) =>
      old.color != color ||
      old.track != track ||
      old.share != share ||
      old.turn != turn ||
      old.stroke != stroke;
}

/// One entry of a [SketchTimeline].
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

  /// More words under it.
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
class SketchTimeline extends StatelessWidget {
  /// A timeline of [entries], oldest first.
  const SketchTimeline({super.key, required this.entries});

  /// Its entries.
  final List<SketchTimelineEntry> entries;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return Column(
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
                      ink: c.accent,
                      pencil: c.pencil,
                      line: c.hairline,
                      seed: i,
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
                              color: c.inkMuted,
                            ),
                          ),
                        Text(
                          e.title,
                          style: theme.textTheme.strong.copyWith(color: c.ink),
                        ),
                        if (e.body != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            e.body!,
                            style: theme.textTheme.bodySmall.copyWith(
                              color: c.inkMuted,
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
    required this.seed,
  });

  final bool done;
  final bool first;
  final bool last;
  final Color ink;
  final Color pencil;
  final Color line;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    const top = 10.0;
    const r = 6.0;
    final x = size.width / 2;
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.3
      ..color = line;
    final rand = SketchRandom(seed + 0x746c);
    final p = Path();
    if (!first) {
      SketchPencil.stroke(
        p,
        rand,
        Offset(x, 0),
        Offset(x, top - r - 2),
        0.5,
        0,
      );
    }
    if (!last) {
      SketchPencil.stroke(
        p,
        rand,
        Offset(x, top + r + 2),
        Offset(x, size.height),
        0.7,
        0,
      );
    }
    canvas.drawPath(p, pen);
    final dot = RRect.fromRectAndRadius(
      Rect.fromCircle(center: Offset(x, top), radius: r),
      const Radius.circular(r),
    );
    final fill = Path();
    final ring = SketchPencil.loop(seed + 0x646f, dot, wobble: 0.5, fill: fill);
    if (done) canvas.drawPath(fill, Paint()..color = ink);
    canvas.drawPath(
      ring,
      pen
        ..color = done ? ink : pencil
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_TimelinePainter old) =>
      old.done != done ||
      old.first != first ||
      old.last != last ||
      old.ink != ink ||
      old.pencil != pencil ||
      old.line != line;
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  if (parts.isEmpty) return '';
  final first = parts.first.characters.first;
  final last = parts.length > 1 ? parts.last.characters.first : '';
  return (first + last).toUpperCase();
}

/// An avatar: a person's picture in a pencil circle, or their initials in
/// the hand on a light wash when there is none. A screen reader hears the
/// name.
///
/// ```dart
/// const SketchAvatar(name: 'Mary Ann Evans')
/// ```
class SketchAvatar extends StatelessWidget {
  /// [name]'s avatar.
  const SketchAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 40,
  });

  /// Whose it is.
  final String name;

  /// Their picture; null shows their initials.
  final ImageProvider? image;

  /// Its side.
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final picture = image;
    return Semantics(
      label: name,
      image: picture != null,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: SketchFrame(
          seed: sketchSeed(name),
          ink: SketchInk(
            round: true,
            fill: SketchColors.mix(c.accent, 0.14, c.surface),
            edge: c.pencil,
            stroke: theme.stroke,
          ),
          child: picture != null
              ? Padding(
                  padding: const EdgeInsets.all(2),
                  child: ClipOval(
                    child: Image(image: picture, fit: BoxFit.cover),
                  ),
                )
              : Center(
                  child: Text(
                    _initials(name),
                    maxLines: 1,
                    textScaler: TextScaler.noScaling,
                    style: theme.textTheme.label.copyWith(
                      color: c.ink,
                      fontSize: size * 0.4,
                      height: 1,
                    ),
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
class SketchAvatarGroup extends StatelessWidget {
  /// A group of [avatars].
  const SketchAvatarGroup({
    super.key,
    required this.avatars,
    this.max = 4,
    this.size = 36,
  }) : assert(max > 0, 'shows at least one');

  /// The avatars.
  final List<SketchAvatar> avatars;

  /// How many show before the rest are counted.
  final int max;

  /// Each one's side.
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final shown = avatars.take(max).toList();
    final rest = avatars.length - shown.length;
    final step = size * 0.7;
    final count = shown.length + (rest > 0 ? 1 : 0);
    Widget ringed(Widget child) => DecoratedBox(
      decoration: BoxDecoration(color: c.paper, shape: BoxShape.circle),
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
                  SketchAvatar(name: a.name, image: a.image, size: size),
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
                      ink: SketchInk(
                        round: true,
                        fill: c.sunk,
                        edge: c.pencil,
                        stroke: theme.stroke,
                      ),
                      child: Center(
                        child: Text(
                          '+${words.formatDecimal(rest)}',
                          textScaler: TextScaler.noScaling,
                          style: theme.textTheme.labelSmall.copyWith(
                            color: c.ink,
                            fontSize: size * 0.34,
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

/// A badge: a count in an inked circle at the top end of [child] (a
/// glyph, an avatar); past [maxCount] it reads "99+"; at 0 it hides.
///
/// ```dart
/// SketchBadge(count: 3, semanticLabel: '3 new notes', child: Icon(LucideIcons.bell))
/// ```
class SketchBadge extends StatelessWidget {
  /// A badge of [count].
  const SketchBadge({
    super.key,
    required this.count,
    this.child,
    this.maxCount = 99,
    this.semanticLabel,
  });

  /// The count.
  final int count;

  /// What it marks; null: the badge alone.
  final Widget? child;

  /// The most it writes before "+".
  final int maxCount;

  /// What a screen reader hears; null: the figure.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final text = count > maxCount
        ? '${words.formatDecimal(maxCount)}+'
        : words.formatDecimal(count);
    final badge = Semantics(
      label: semanticLabel ?? text,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
        child: SketchFrame(
          seed: 0x6264,
          ink: SketchInk(
            round: true,
            fill: c.danger,
            edge: c.danger,
            stroke: theme.stroke,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            child: Center(
              widthFactor: 1,
              child: Text(
                text,
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.4),
                style: theme.textTheme.labelSmall.copyWith(
                  color: c.onDanger,
                  fontSize: 12,
                  height: 1.1,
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
class SketchMedia extends StatelessWidget {
  /// [image], framed; a drawn picture glyph while [image] is null.
  const SketchMedia({
    super.key,
    required this.image,
    required this.semanticLabel,
    this.aspectRatio = 4 / 3,
    this.fit = BoxFit.cover,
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

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: SketchFrame(
        seed: sketchSeed(semanticLabel),
        ink: SketchInk(fill: c.sunk, edge: c.pencil, stroke: theme.stroke),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: ClipRect(
            child: switch (image) {
              final picture? => Image(
                image: picture,
                fit: fit,
                semanticLabel: semanticLabel,
                errorBuilder: (context, error, stack) => Center(
                  child: Icon(LucideIcons.imageOff, color: c.inkMuted),
                ),
              ),
              null => Semantics(
                image: true,
                label: semanticLabel,
                child: Center(
                  child: Icon(LucideIcons.image, color: c.inkMuted),
                ),
              ),
            },
          ),
        ),
      ),
    );
  }
}

/// What a [SketchStatusView] says.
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
/// loading), a hand-lettered title, a line of words and the actions under
/// them, centred where something would be. Wrong and offline are said as
/// they arrive.
///
/// ```dart
/// SketchStatusView(status: SketchStatus.empty, title: 'No books yet', message: 'Add the first to start a shelf.', actions: [addBook])
/// ```
class SketchStatusView extends StatelessWidget {
  /// A status view titled [title].
  const SketchStatusView({
    super.key,
    required this.status,
    required this.title,
    this.message,
    this.icon,
    this.actions = const [],
  });

  /// What it says.
  final SketchStatus status;

  /// Its title.
  final String title;

  /// More words under it.
  final String? message;

  /// Its glyph; null: the status's own.
  final IconData? icon;

  /// Buttons under it.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final ink = switch (status) {
      SketchStatus.error => c.danger,
      SketchStatus.success => c.success,
      SketchStatus.offline => c.inkMuted,
      SketchStatus.empty || SketchStatus.loading => c.accent,
    };
    final glyph =
        icon ??
        switch (status) {
          SketchStatus.empty => LucideIcons.bookOpen,
          SketchStatus.error => LucideIcons.circleAlert,
          SketchStatus.offline => LucideIcons.wifiOff,
          SketchStatus.success => LucideIcons.circleCheck,
          SketchStatus.loading => LucideIcons.loader,
        };
    return Semantics(
      container: true,
      liveRegion:
          status == SketchStatus.error || status == SketchStatus.offline,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: SketchSpacing.regular,
          vertical: SketchSpacing.large,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 64,
              child: status == SketchStatus.loading
                  ? const Center(child: SketchSpinner(size: 40))
                  : SketchFrame(
                      seed: sketchSeed('status$title'),
                      ink: SketchInk(
                        round: true,
                        fill: SketchColors.mix(ink, 0.1, c.surface),
                        edge: ink,
                        stroke: theme.stroke,
                      ),
                      child: Center(child: Icon(glyph, size: 28, color: ink)),
                    ),
            ),
            const SizedBox(height: SketchSpacing.regular),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.title.copyWith(color: c.ink),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: SketchSpacing.small),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.body.copyWith(color: c.inkMuted),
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
      ..add(StringProperty('title', title));
  }
}

/// One term of a [SketchDescriptionList].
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
/// the ink, side by side where there is room and stacked where there is
/// not, a light pencil line between entries.
///
/// ```dart
/// SketchDescriptionList(entries: const [SketchDescription('Author', 'George Eliot')])
/// ```
class SketchDescriptionList extends StatelessWidget {
  /// A list of [entries].
  const SketchDescriptionList({super.key, required this.entries});

  /// The entries.
  final List<SketchDescription> entries;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final term = theme.textTheme.bodySmall.copyWith(color: c.inkMuted);
    final value = theme.textTheme.body.copyWith(color: c.ink);
    return LayoutBuilder(
      builder: (context, box) {
        final side = box.maxWidth >= 420;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, e) in entries.indexed) ...[
              if (i > 0)
                SketchRule(
                  color: c.hairline,
                  seed: i,
                  child: const SizedBox(height: 1),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: SketchSpacing.small,
                ),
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
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// A skeleton: a pale hatched block where words or a picture will be,
/// breathing slowly while it waits (still with the platform's animations
/// off). A screen reader skips it unless it has a [semanticLabel].
///
/// ```dart
/// const SketchSkeleton(width: 160)
/// ```
class SketchSkeleton extends StatefulWidget {
  /// A block [width] by [height]; null width fills the row.
  const SketchSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.round = false,
    this.semanticLabel,
  });

  /// Its width; null fills the row.
  final double? width;

  /// Its height.
  final double height;

  /// Whether it is a circle (an avatar's place).
  final bool round;

  /// What a screen reader hears; null: it is skipped.
  final String? semanticLabel;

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
    final block = AnimatedBuilder(
      animation: _breath,
      builder: (context, _) => SizedBox(
        width: widget.round ? widget.height : widget.width,
        height: widget.height,
        child: CustomPaint(
          painter: _SkeletonPainter(
            fill: SketchColors.mix(
              c.inkFaint,
              0.18 + 0.1 * _breath.value,
              c.surface,
            ),
            hatch: SketchColors.mix(c.inkFaint, 0.35, c.surface),
            round: widget.round,
          ),
        ),
      ),
    );
    final label = widget.semanticLabel;
    return label == null
        ? ExcludeSemantics(child: block)
        : Semantics(label: label, child: block);
  }
}

class _SkeletonPainter extends CustomPainter {
  const _SkeletonPainter({
    required this.fill,
    required this.hatch,
    required this.round,
  });

  final Color fill;
  final Color hatch;
  final bool round;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(
      rect,
      Radius.circular(round ? size.shortestSide / 2 : 3),
    );
    canvas
      ..save()
      ..clipRRect(shape)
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
      old.fill != fill || old.hatch != hatch || old.round != round;
}

/// A meter: a measure (not a task's progress) as a pencil box inked up to
/// [value]; at or past [high] the ink turns to the warning's, and the
/// figure says so too. Its [label] and figure stand over it.
///
/// ```dart
/// const SketchMeter(value: 0.62, label: 'Shelf space')
/// ```
class SketchMeter extends StatelessWidget {
  /// A meter at [value] of [max].
  const SketchMeter({
    super.key,
    required this.value,
    required this.label,
    this.max = 1,
    this.high,
    this.valueText,
  }) : assert(max > 0, 'max is above 0');

  /// The measure.
  final double value;

  /// What it measures.
  final String label;

  /// The most it measures.
  final double max;

  /// From here the measure is high; null: never.
  final double? high;

  /// The measure in words; null: a percentage in the app's words.
  final String? valueText;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final share = (value / max).clamp(0.0, 1.0);
    final over = high != null && value >= high!;
    final said = valueText ?? words.formatPercent(share);
    final ink = over ? c.warning : c.accent;
    return Semantics(
      label: label,
      value: said,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.body.copyWith(color: c.ink),
                ),
              ),
              if (over) ...[
                Icon(LucideIcons.triangleAlert, size: 16, color: c.ink),
                const SizedBox(width: SketchSpacing.tight),
              ],
              Text(
                said,
                style: theme.textTheme.figure.copyWith(color: c.inkMuted),
              ),
            ],
          ),
          const SizedBox(height: SketchSpacing.tight),
          SizedBox(
            height: 12,
            child: SketchFrame(
              seed: sketchSeed('meter$label'),
              ink: SketchInk(
                fill: c.sunk,
                edge: c.pencil,
                stroke: theme.stroke,
              ),
              child: Padding(
                padding: const EdgeInsets.all(2),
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
      ..add(StringProperty('label', label));
  }
}

/// A banner across the page: a pencil box with a hatched band down its
/// start in its tone's ink, the tone's glyph, a title and words, and text
/// buttons at its foot. With [live] a screen reader says it as it arrives.
///
/// ```dart
/// const SketchBanner(title: 'Sync is paused', message: 'Changes stay on this device.', tone: SketchTone.warning)
/// ```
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
  });

  /// What it says first.
  final String title;

  /// More words under it.
  final String? message;

  /// Its tone.
  final SketchTone tone;

  /// Its glyph; null: the tone's own.
  final IconData? icon;

  /// Buttons at its foot.
  final List<Widget> actions;

  /// Whether a screen reader says it as it arrives.
  final bool live;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final ink = switch (tone) {
      SketchTone.neutral => c.inkMuted,
      SketchTone.info => c.info,
      SketchTone.success => c.success,
      SketchTone.warning => c.warning,
      SketchTone.danger => c.danger,
    };
    final glyph =
        icon ??
        switch (tone) {
          SketchTone.neutral => LucideIcons.messageSquare,
          SketchTone.info => LucideIcons.info,
          SketchTone.success => LucideIcons.circleCheck,
          SketchTone.warning => LucideIcons.triangleAlert,
          SketchTone.danger => LucideIcons.circleAlert,
        };
    return Semantics(
      container: true,
      liveRegion: live,
      child: SketchFrame(
        seed: sketchSeed('banner$title'),
        ink: SketchInk(fill: c.surface, edge: ink, stroke: theme.stroke),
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
                  padding: const EdgeInsetsDirectional.fromSTEB(10, 12, 16, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Icon(glyph, size: 20, color: ink),
                      ),
                      const SizedBox(width: SketchSpacing.medium),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              style: theme.textTheme.strong.copyWith(
                                color: c.ink,
                              ),
                            ),
                            if (message != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                message!,
                                style: theme.textTheme.bodySmall.copyWith(
                                  color: c.inkMuted,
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
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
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
