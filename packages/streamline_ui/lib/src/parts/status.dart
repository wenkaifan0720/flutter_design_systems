import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// What a status says: the signal lamps of a panel. Each tone has its own
/// glass, and its own icon wherever an icon goes with it, so it never rests
/// on colour alone.
///
/// {@category Feedback}
enum StreamlineTone {
  /// Nothing in particular: custard catalin, soft ink.
  neutral,

  /// For information: blue glass.
  info,

  /// Done, or well: jade glass.
  success,

  /// Needs a look: amber glass.
  warning,

  /// Failed, or about to destroy something: red glass.
  danger,
}

/// A tone's glass (a badge's enamel, a lamp), the ink printed on that
/// glass, and the tone's ink on the dial, the page or the enamel (an icon
/// in a porthole, a stat's change).
({Color glass, Color onGlass, Color ink}) toneColors(
  StreamlineColors c,
  StreamlineTone tone,
) {
  final night = c.brightness == Brightness.dark;
  final (glass, ink) = switch (tone) {
    StreamlineTone.neutral => (c.neutral, c.inkSoft),
    StreamlineTone.info =>
      night
          ? (const Color(0xFF8DB4E2), const Color(0xFF8DB4E2))
          : (const Color(0xFF2E5E8C), const Color(0xFF2E5E8C)),
    StreamlineTone.success =>
      night ? (c.teal, c.teal) : (c.teal, const Color(0xFF285F4F)),
    StreamlineTone.warning =>
      night
          ? (const Color(0xFFF2B34C), const Color(0xFFFFB347))
          : (const Color(0xFFFFB347), c.lampCore),
    StreamlineTone.danger => (c.error, c.error),
  };
  final onGlass = tone == StreamlineTone.neutral
      ? c.onNeutral
      : glass.computeLuminance() > 0.3
      ? const Color(0xFF1C2630)
      : const Color(0xFFFFF4DC);
  return (glass: glass, onGlass: onGlass, ink: ink);
}

/// The icon that goes with [tone].
StreamlineIconData toneIcon(StreamlineTone tone) => switch (tone) {
  StreamlineTone.neutral || StreamlineTone.info => StreamlineIcons.info,
  StreamlineTone.success => StreamlineIcons.success,
  StreamlineTone.warning => StreamlineIcons.warning,
  StreamlineTone.danger => StreamlineIcons.error,
};

/// A count printed on a small enamel disc in a chrome rim, or, with no
/// [label], a lit pilot lamp: on its own, or at the top end corner of
/// [child] (an icon's unread count).
///
/// ```dart
/// StreamlineBadge(
///   label: '3',
///   semanticLabel: '3 unread',
///   child: const StreamlineIcon(StreamlineIcons.bell),
/// )
/// ```
///
/// {@category Feedback}
class StreamlineBadge extends StatelessWidget {
  /// A badge reading [label] (a lamp when null).
  const StreamlineBadge({
    super.key,
    this.label,
    this.child,
    this.tone = StreamlineTone.danger,
    this.semanticLabel,
  });

  /// Its words, short: a count. A lamp when null.
  final String? label;

  /// What it marks; the badge alone when null.
  final Widget? child;

  /// Its glass.
  final StreamlineTone tone;

  /// What a screen reader says for it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final m = Metal.of(context);
    final tc = toneColors(theme.colors, tone);
    final words = label;
    final mark = Semantics(
      label: semanticLabel ?? words,
      excludeSemantics: true,
      child: words == null
          ? InkPaint(size: const Size.square(12), painter: _Lamp(m, tc.glass))
          : InkPaint(
              painter: _Disc(m, tc.glass),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      words,
                      maxLines: 1,
                      style: theme.textTheme.small.copyWith(
                        color: tc.onGlass,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        height: 1.2,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
    final marked = child;
    if (marked == null) return mark;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        marked,
        PositionedDirectional(
          top: words == null ? -2 : -9,
          end: words == null ? -2 : -11,
          child: mark,
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(EnumProperty('tone', tone));
  }
}

class _Disc extends CustomPainter {
  _Disc(this.m, this.glass);

  final Metal m;
  final Color glass;

  @override
  void paint(Canvas c, Size s) {
    final face = m.bezel(c, stadium(Offset.zero & s), 1.5, shadow: 0.4);
    c.rrect(
      face,
      vgrad(face.outerRect, [lighten(glass, 0.14), glass, darken(glass, 0.1)]),
    );
  }

  @override
  bool shouldRepaint(_Disc old) => old.m != m || old.glass != glass;
}

class _Lamp extends CustomPainter {
  _Lamp(this.m, this.glass);

  final Metal m;
  final Color glass;

  @override
  void paint(Canvas c, Size s) =>
      m.pilot(c, s.center(Offset.zero), s.shortestSide / 2 - 1.6, glass);

  @override
  bool shouldRepaint(_Lamp old) => old.m != m || old.glass != glass;
}

/// A whole-area status: an empty list, a failure, a success. An icon behind
/// a round glass porthole in a chrome bezel, a title, a message and keys.
///
/// ```dart
/// StreamlineStatusView(
///   title: const Text('No trips yet'),
///   message: const Text('Trips you book show here.'),
///   actions: [
///     StreamlineButton.primary(
///       onPressed: () {},
///       child: const Text('Book a trip'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Feedback}
class StreamlineStatusView extends StatelessWidget {
  /// A status titled [title].
  const StreamlineStatusView({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.tone,
    this.actions = const [],
    this.compact = false,
  });

  /// What happened, short.
  final Widget title;

  /// More about it, and what to do.
  final Widget? message;

  /// The porthole's icon; the tone's when null and [tone] is given.
  final Widget? icon;

  /// The icon's ink; soft ink when null.
  final StreamlineTone? tone;

  /// Keys under the words.
  final List<Widget> actions;

  /// Smaller, for a card or a list.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final c = theme.colors;
    final m = Metal.of(context);
    final t = tone;
    final shown = icon ?? (t == null ? null : StreamlineIcon(toneIcon(t)));
    final porthole = compact ? 56.0 : 84.0;
    final more = message;
    return Semantics(
      container: true,
      child: Padding(
        padding: EdgeInsets.all(compact ? 16 : 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (shown != null) ...[
              InkPaint(
                painter: _Porthole(m, compact),
                child: SizedBox.square(
                  dimension: porthole,
                  child: Center(
                    child: IconTheme.merge(
                      data: IconThemeData(
                        color: t == null ? c.inkSoft : toneColors(c, t).ink,
                        size: compact ? 24 : 34,
                        applyTextScaling: false,
                      ),
                      child: ExcludeSemantics(child: shown),
                    ),
                  ),
                ),
              ),
              SizedBox(height: compact ? 12 : 18),
            ],
            Semantics(
              container: true,
              header: true,
              child: DefaultTextStyle.merge(
                style: (compact ? theme.textTheme.label : theme.textTheme.title)
                    .copyWith(color: c.ink),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                child: title,
              ),
            ),
            if (more != null) ...[
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: DefaultTextStyle.merge(
                  style: theme.textTheme.body.copyWith(color: c.inkSoft),
                  textAlign: TextAlign.center,
                  maxLines: 6,
                  overflow: TextOverflow.ellipsis,
                  child: more,
                ),
              ),
            ],
            if (actions.isNotEmpty) ...[
              SizedBox(height: compact ? 14 : 20),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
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
      ..add(EnumProperty('tone', tone))
      ..add(FlagProperty('compact', value: compact, ifTrue: 'compact'));
  }
}

/// A round window: the dial behind glass in a chrome bezel, the glass
/// catching the room along its top.
class _Porthole extends CustomPainter {
  _Porthole(this.m, this.compact);

  final Metal m;
  final bool compact;

  @override
  void paint(Canvas c, Size s) {
    final face = m.bezel(c, stadium(Offset.zero & s), compact ? 3 : 4.2);
    c.rrect(face, Ink(m.colors.dial));
    innerShadowAll(
      c,
      face,
      compact ? 2.4 : 3.2,
      Color.fromRGBO(0, 0, 0, m.night ? 0.7 : 0.3),
      dy: 1.6,
    );
    final sky = Rect.fromLTWH(
      face.left + face.width * 0.2,
      face.top + 3,
      face.width * 0.6,
      face.height * 0.26,
    );
    c.drawOval(
      sky,
      vgrad(sky, [
        m.night ? const Color(0x14FFFFFF) : const Color(0x52FFFFFF),
        const Color(0x00FFFFFF),
      ]).paint,
    );
  }

  @override
  bool shouldRepaint(_Porthole old) => old.m != m || old.compact != compact;
}

/// Work under way for an unknown time: small lamps round a chrome ring, lit
/// in turn so the light chases round. With Reduce Motion the lamps at the
/// top stand lit.
///
/// ```dart
/// const StreamlineSpinner(semanticLabel: 'Loading trips')
/// ```
///
/// {@category Feedback}
class StreamlineSpinner extends StatefulWidget {
  /// A ring [size] across.
  const StreamlineSpinner({super.key, this.size = 30, this.semanticLabel});

  /// Its width and height.
  final double size;

  /// What a screen reader calls it.
  final String? semanticLabel;

  @override
  State<StreamlineSpinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<StreamlineSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _chase = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still && _chase.isAnimating) {
      _chase
        ..stop()
        ..value = 0;
    } else if (!still && !_chase.isAnimating) {
      _chase.repeat();
    }
  }

  @override
  void dispose() {
    _chase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawProgress(
    semanticLabel: widget.semanticLabel,
    builder: (context, _) {
      final m = Metal.of(context);
      return RepaintBoundary(
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedBuilder(
            animation: _chase,
            builder: (context, _) => InkPaint(painter: _Ring(m, _chase.value)),
          ),
        ),
      );
    },
  );
}

class _Ring extends CustomPainter {
  _Ring(this.m, this.t);

  final Metal m;
  final double t;

  static const int _lamps = 10;

  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero);
    final r = s.shortestSide / 2;
    final face = m.bezel(
      c,
      stadium(Rect.fromCircle(center: o, radius: r)),
      math.max(1.6, r * 0.14),
      shadow: 0.4,
    );
    c.rrect(face, Ink(m.colors.slot));
    final ring = face.width / 2 * 0.62;
    final cell = math.max(1.4, face.width / 2 * 0.2);
    final dark = fill(
      m.night ? const Color(0xFF1A2138) : const Color(0xFF3A4452),
    );
    final head = t * _lamps;
    for (var i = 0; i < _lamps; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / _lamps;
      final at = o + Offset(math.cos(a), math.sin(a)) * ring;
      // Lit at the head, fading over the four behind it.
      final d = (head - i) % _lamps;
      final k = d < 1 ? 1 - d * 0.2 : (1 - (d - 1) / 4).clamp(0.0, 1.0) * 0.8;
      c.drawCircle(at, cell, dark);
      if (k > 0) {
        c.disc(
          at,
          cell,
          radial(at, cell, [
            withA(const Color(0xFFFFE2A8), k),
            withA(const Color(0xFFFFB347), k),
            withA(const Color(0xFFE07A1A), k),
          ]),
        );
      }
    }
    innerShadowAll(c, face, 1.4, const Color(0x88000000), dy: 0.8);
  }

  @override
  bool shouldRepaint(_Ring old) => old.m != m || old.t != t;
}

/// Pull [child]'s list down past its top to refresh it: an enamel disc in a
/// chrome rim comes down with the pull, its arrow turning over as it arms;
/// let go, and the disc holds a ring of chasing lamps while [onRefresh] runs.
///
/// ```dart
/// StreamlineRefreshIndicator(
///   onRefresh: () async {},
///   child: ListView(children: const []),
/// )
/// ```
///
/// {@category Feedback}
class StreamlineRefreshIndicator extends StatelessWidget {
  /// [child] refreshed by [onRefresh].
  const StreamlineRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.refreshLabel,
  });

  /// Refreshes the list; the lamps chase until it completes.
  final Future<void> Function() onRefresh;

  /// The scrolling list.
  final Widget child;

  /// What a screen reader calls the refresh action.
  final String? refreshLabel;

  @override
  Widget build(BuildContext context) {
    final c = StreamlineTheme.of(context).colors;
    final m = Metal.of(context);
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      refreshLabel: refreshLabel,
      triggerDistance: 96,
      restExtent: 68,
      indicatorBuilder: (context, details) => SizedBox(
        height: details.extent,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.bottomCenter,
            minHeight: 0,
            maxHeight: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: InkPaint(
                painter: _PullDisc(m),
                child: SizedBox.square(
                  dimension: 44,
                  child: Center(
                    child: switch (details.mode) {
                      RawRefreshIndicatorMode.refresh =>
                        const StreamlineSpinner(size: 30),
                      RawRefreshIndicatorMode.done => StreamlineIcon(
                        StreamlineIcons.check,
                        size: 20,
                        color: toneColors(c, StreamlineTone.success).ink,
                        applyTextScaling: false,
                      ),
                      _ => Transform.rotate(
                        angle: details.progress.clamp(0.0, 1.0) * math.pi,
                        child: StreamlineIcon(
                          StreamlineIcons.arrowDown,
                          size: 20,
                          applyTextScaling: false,
                          color: details.mode == RawRefreshIndicatorMode.armed
                              ? c.ink
                              : c.inkSoft,
                        ),
                      ),
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      child: child,
    );
  }
}

class _PullDisc extends CustomPainter {
  _PullDisc(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) => m.panel(c, stadium(Offset.zero & s), 2.6);

  @override
  bool shouldRepaint(_PullDisc old) => old.m != m;
}

/// A short label on an enamel lozenge in a fine chrome rim: a category, a
/// state, a filter in force. A toned tag carries a small pilot lamp in its
/// glass before the words; [onDeleted] adds a key that takes it off.
///
/// ```dart
/// StreamlineTag(label: 'Boarding', tone: StreamlineTone.success)
/// ```
///
/// {@category Display}
class StreamlineTag extends StatelessWidget {
  /// A tag reading [label].
  const StreamlineTag({
    super.key,
    required this.label,
    this.tone = StreamlineTone.neutral,
    this.icon,
    this.onDeleted,
  });

  /// The words printed on it.
  final String label;

  /// Its lamp's glass; a neutral tag has none.
  final StreamlineTone tone;

  /// An icon before the words, in the tone's ink, in place of the lamp.
  final Widget? icon;

  /// Takes the tag off; null: it has no close key.
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final t = toneColors(c, tone);
    final delete = onDeleted;
    final mark = icon;
    final face = InkPaint(
      painter: _Lozenge(m),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 28),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            mark == null && tone == StreamlineTone.neutral ? 12 : 9,
            3,
            delete == null ? 12 : 2,
            3,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (mark != null) ...[
                IconTheme.merge(
                  data: IconThemeData(color: t.ink, size: 15),
                  child: mark,
                ),
                const SizedBox(width: 6),
              ] else if (tone != StreamlineTone.neutral) ...[
                SizedBox.square(
                  dimension: 11,
                  child: InkPaint(painter: _Lamp(m, t.glass)),
                ),
                const SizedBox(width: 7),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.small.copyWith(
                    color: c.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              // The close key's room; the key stands over it.
              if (delete != null) const SizedBox(width: 30, height: 22),
            ],
          ),
        ),
      ),
    );
    if (delete == null) return face;
    // The close key stands over its room at the face's end, its target as
    // high as a finger's or a pointer's reach: the layout grows round the
    // face, which keeps its height.
    return Stack(
      alignment: AlignmentDirectional.centerEnd,
      children: [
        face,
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 2),
          child: _TagClose(
            onPressed: delete,
            semanticLabel:
                '${RawWidgetsLocalizations.of(context).deleteButtonTooltip}'
                ' $label',
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(EnumProperty('tone', tone, defaultValue: StreamlineTone.neutral));
  }
}

/// The tag's close key: its end, the height of the tag, a printed cross;
/// keyboard focus lights it from below.
class _TagClose extends StatelessWidget {
  const _TagClose({required this.onPressed, required this.semanticLabel});

  final VoidCallback onPressed;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return RawButton(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      // Drawn as tall as the tag's words; its target reaches a finger's or
      // a pointer's floor round it.
      builder: (context, states, _) => RawTapTargetPadding(
        alignment: AlignmentDirectional.centerEnd,
        child: SizedBox(
          width: 30,
          height: 22,
          child: MetalPart(
            states: states,
            paint: (c, s, v) {
              final r = rr(Offset.zero & s, s.height / 2);
              m
                ..pool(c, r, v.focus)
                ..streak(c, r, v, gloss: true);
            },
            child: Center(
              child: StreamlineIcon(
                StreamlineIcons.close,
                size: 14,
                color: m.colors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Lozenge extends CustomPainter {
  _Lozenge(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    final face = m.bezel(c, stadium(Offset.zero & s), 1.3, shadow: 0.3);
    final e = m.colors.enamel;
    c.rrect(
      face,
      vgrad(face.outerRect, [
        lighten(e, m.night ? 0.05 : 0.4),
        e,
        darken(e, 0.05),
      ]),
    );
  }

  @override
  bool shouldRepaint(_Lozenge old) => old.m != m;
}

/// A message across the page: an enamel band in a chrome bezel, with a
/// lamp at its start whose lens carries the tone's sign, as a dashboard's
/// warning lamps do. Its keys go under the words; [onDismiss] adds a close
/// key at its end.
///
/// ```dart
/// StreamlineBanner(
///   tone: StreamlineTone.warning,
///   title: const Text('Line closed at Fenwick'),
///   message: const Text('Coaches run between Fenwick and Dorley.'),
/// )
/// ```
///
/// {@category Feedback}
class StreamlineBanner extends StatelessWidget {
  /// A banner saying [message].
  const StreamlineBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = StreamlineTone.info,
    this.icon,
    this.actions = const [],
    this.onDismiss,
  });

  /// What it says.
  final Widget message;

  /// A heading above [message].
  final Widget? title;

  /// The lamp's glass and sign. A danger banner is announced as it shows.
  final StreamlineTone tone;

  /// The sign on the lamp's lens; null: the tone's own.
  final Widget? icon;

  /// Keys under the words.
  final List<Widget> actions;

  /// Closes it; null: it has no close key.
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final t = toneColors(c, tone);
    final head = title;
    final close = onDismiss;
    return Semantics(
      container: true,
      liveRegion: tone == StreamlineTone.danger,
      child: InkPaint(
        painter: _Band(m, theme.shapes.card),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            16,
            14,
            close == null ? 18 : 8,
            14,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox.square(
                dimension: 28,
                child: InkPaint(
                  painter: _Lamp(m, t.glass),
                  child: Center(
                    child: ExcludeSemantics(
                      child: IconTheme.merge(
                        data: IconThemeData(color: t.onGlass, size: 14),
                        child: icon ?? StreamlineIcon(toneIcon(tone)),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (head != null)
                        DefaultTextStyle.merge(
                          style: theme.textTheme.label.copyWith(color: c.ink),
                          child: head,
                        ),
                      DefaultTextStyle.merge(
                        style:
                            (head == null
                                    ? theme.textTheme.body
                                    : theme.textTheme.small)
                                .copyWith(
                                  color: head == null ? c.ink : c.inkSoft,
                                ),
                        child: message,
                      ),
                      if (actions.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(spacing: 10, runSpacing: 10, children: actions),
                      ],
                    ],
                  ),
                ),
              ),
              if (close != null) ...[
                const SizedBox(width: 4),
                StreamlineIconButton(
                  flat: true,
                  small: true,
                  icon: const StreamlineIcon(StreamlineIcons.close),
                  semanticLabel: RawWidgetsLocalizations.of(context)
                      .closeButtonLabel,
                  onPressed: close,
                ),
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
      ..add(EnumProperty('tone', tone))
      ..add(IntProperty('actions', actions.length));
  }
}

class _Band extends CustomPainter {
  _Band(this.m, this.radius);

  final Metal m;
  final double radius;

  @override
  void paint(Canvas c, Size s) => m.panel(c, rr(Offset.zero & s, radius), 2.4);

  @override
  bool shouldRepaint(_Band old) => old.m != m || old.radius != radius;
}

/// A measure within a known range (a tank's level, seats taken): glass lit
/// from behind along a dark slot. Given [low], [high] and [optimum], the
/// glass is jade in the good zone, amber in the fair one and red in the bad.
///
/// ```dart
/// StreamlineMeter(value: 0.72, semanticLabel: 'Seats taken')
/// ```
///
/// {@category Feedback}
class StreamlineMeter extends StatelessWidget {
  /// A meter at [value] from [min] to [max].
  const StreamlineMeter({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.semanticLabel,
    this.semanticValue,
  }) : assert(min < max);

  /// The measure.
  final double value;

  /// The empty end.
  final double min;

  /// The full end.
  final double max;

  /// Below this the measure is low.
  final double? low;

  /// Above this the measure is high.
  final double? high;

  /// The best measure: it sets which zone is good.
  final double? optimum;

  /// What it measures, for a screen reader.
  final String? semanticLabel;

  /// The measure in words ("72 of 100 seats"); a percentage when null.
  final String? semanticValue;

  @override
  Widget build(BuildContext context) => RawMeter(
    value: value,
    min: min,
    max: max,
    low: low,
    high: high,
    optimum: optimum,
    semanticLabel: semanticLabel,
    semanticValue: semanticValue,
    builder: (context, details) {
      final m = Metal.of(context);
      final c = m.colors;
      final glass = switch (details.zone) {
        RawMeterZone.optimum => toneColors(c, StreamlineTone.success).glass,
        RawMeterZone.suboptimal => toneColors(c, StreamlineTone.warning).glass,
        RawMeterZone.critical => toneColors(c, StreamlineTone.danger).glass,
      };
      return SizedBox(
        height: 16,
        width: double.infinity,
        child: InkPaint(
          painter: _Gauge(
            m,
            streamlineSeated(context, StreamlineMeter),
            details.fraction,
            glass,
            Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max));
  }
}

class _Gauge extends CustomPainter {
  _Gauge(this.m, this.seated, this.fraction, this.glass, this.rtl);

  final Metal m;
  final bool seated;
  final double fraction;
  final Color glass;
  final bool rtl;

  @override
  void paint(Canvas c, Size s) {
    final r = stadium(Offset.zero & s);
    // The glass runs inside the slot's rim (a seat's chrome line, or the
    // slot's own bezel); the fill is measured along it.
    final inset = seated ? 1.4 : 2.4;
    final span = s.width - 2 * inset;
    final x = rtl ? s.width - inset - span * fraction : inset + span * fraction;
    m.slot(
      c,
      r,
      seated,
      lit: fraction > 0 ? 1 : 0,
      litTo: x,
      fromEnd: rtl,
      glass: glass,
    );
  }

  @override
  bool shouldRepaint(_Gauge old) =>
      old.m != m ||
      old.seated != seated ||
      old.fraction != fraction ||
      old.glass != glass ||
      old.rtl != rtl;
}

/// Room kept for content still on its way: blank enamel plates, sunk a
/// little into the ground, where the words and pictures will be printed.
/// They do not move: nothing sweeps or pulses.
///
/// ```dart
/// const StreamlineSkeleton(width: 180)
/// ```
///
/// {@category Feedback}
class StreamlineSkeleton extends StatelessWidget {
  /// A blank line [width] wide (the width given when null) and [height]
  /// tall.
  const StreamlineSkeleton({
    super.key,
    this.width,
    this.height = 12,
    this.semanticLabel,
  }) : circle = false;

  /// A blank round plate [height] across, for a picture.
  const StreamlineSkeleton.circle({
    super.key,
    this.height = 40,
    this.semanticLabel,
  }) : width = height,
       circle = true;

  /// How wide; as wide as allowed when null.
  final double? width;

  /// How tall.
  final double height;

  /// Whether it is round.
  final bool circle;

  /// What is coming, for a screen reader; "Loading" when null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
    excludeSemantics: true,
    child: SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: InkPaint(painter: _Blank(Metal.of(context), circle)),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width))
      ..add(DoubleProperty('height', height))
      ..add(FlagProperty('circle', value: circle, ifTrue: 'circle'));
  }
}

class _Blank extends CustomPainter {
  _Blank(this.m, this.circle);

  final Metal m;
  final bool circle;

  @override
  void paint(Canvas c, Size s) {
    final r = circle
        ? stadium(Offset.zero & s)
        : rr(Offset.zero & s, math.min(s.height / 2, 5));
    final c0 = m.colors;
    c.rrect(r, Ink(Color.lerp(c0.enamel, c0.inkSoft, m.night ? 0.2 : 0.16)!));
    innerShadowTop(
      c,
      r,
      math.min(2.0, s.height / 4),
      Color.fromRGBO(0, 0, 0, m.night ? 0.4 : 0.14),
    );
  }

  @override
  bool shouldRepaint(_Blank old) => old.m != m || old.circle != circle;
}
