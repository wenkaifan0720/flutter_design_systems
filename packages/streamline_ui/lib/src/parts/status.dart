import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'button.dart';
import 'chart_marks.dart' show seriesGlass;
import 'common.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// What a status means. Each has its own colour, and an icon too wherever there
/// is space for one, so that colour never says it alone.
///
/// {@category Feedback}
enum StreamlineTone {
  /// Nothing special, without a colour of its own.
  neutral,

  /// For information, in blue.
  info,

  /// Done or in order, in green.
  success,

  /// Needs attention, in amber.
  warning,

  /// Failed, or about to destroy something, in red.
  danger,
}

/// The colours of a tone: of its light, of an icon on that light, and of an
/// icon on any other surface.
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

/// The icon of [tone].
StreamlineIconData toneIcon(StreamlineTone tone) => switch (tone) {
  StreamlineTone.neutral || StreamlineTone.info => StreamlineIcons.info,
  StreamlineTone.success => StreamlineIcons.success,
  StreamlineTone.warning => StreamlineIcons.warning,
  StreamlineTone.danger => StreamlineIcons.error,
};

/// A small count, or a light when there is no [label], on its own or at the top
/// corner of [child].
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
  /// A badge with [label].
  const StreamlineBadge({
    super.key,
    this.label,
    this.child,
    this.tone = StreamlineTone.danger,
    this.semanticLabel,
    this.style,
  });

  /// Its text, usually a count; null shows a light.
  final String? label;

  /// What it marks; null shows the badge on its own.
  final Widget? child;

  /// Its colour.
  final StreamlineTone tone;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.badgeStyle]. Uses only its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) =>
      dressed(context, [style, StreamlineTheme.of(context).badgeStyle], _build);

  Widget _build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final m = Metal.of(context);
    final tc = toneColors(theme.colors, tone);
    final words = label;
    final mark = Semantics(
      label: semanticLabel ?? words,
      excludeSemantics: true,
      child: words == null
          ? StreamlinePaint(
              size: const Size.square(12),
              painter: _Lamp(m, tc.glass),
            )
          : StreamlinePaint(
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
        AppContent(child: marked),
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
    final face = m.bezel(c, m.end(Offset.zero & s), 1.5, shadow: 0.4);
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

/// A message for a whole page or list, as an empty list, an error or a success:
/// an icon behind round glass, a title, a text and buttons.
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
  /// A status view with [title].
  const StreamlineStatusView({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.tone,
    this.actions = const [],
    this.compact = false,
    this.style,
  });

  /// What happened, in short.
  final Widget title;

  /// More about it, and what to do.
  final Widget? message;

  /// The icon; null uses the one of [tone], or none without a [tone].
  final Widget? icon;

  /// What the status means, which gives the icon its colour; null uses the soft
  /// text colour.
  final StreamlineTone? tone;

  /// Buttons below the text.
  final List<Widget> actions;

  /// Whether it is smaller, for a card or a list.
  final bool compact;

  /// Its style, over [StreamlineThemeData.statusViewStyle]. Uses
  /// `foregroundColor`, `textStyle` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).statusViewStyle,
  ], _build);

  Widget _build(BuildContext context) {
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
              StreamlinePaint(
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
                children: AppContent.all(actions),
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

/// Draws the round glass behind the icon.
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
    c.sheen(sky, m.night ? const Color(0x14FFFFFF) : const Color(0x52FFFFFF));
  }

  @override
  bool shouldRepaint(_Porthole old) => old.m != m || old.compact != compact;
}

/// A spinner for work that takes an unknown time: lights in a ring that go on
/// one after the other. With Reduce Motion it stands still.
///
/// ```dart
/// const StreamlineSpinner(semanticLabel: 'Loading trips')
/// ```
///
/// {@category Feedback}
class StreamlineSpinner extends StatelessWidget {
  /// A spinner of [size].
  const StreamlineSpinner({
    super.key,
    this.size = 30,
    this.semanticLabel,
    this.style,
  });

  /// Its width and height.
  final double size;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.spinnerStyle]. Uses only its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).spinnerStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final still = rawReduceMotionOf(context);
    return RawProgress(
      semanticLabel: semanticLabel,
      builder: (context, _) {
        final m = Metal.of(context);
        return RepaintBoundary(
          child: SizedBox.square(
            dimension: size,
            child: RawLoopBuilder(
              time: const Duration(milliseconds: 1100),
              running: !still,
              across: size,
              builder: (context, chase, _) =>
                  StreamlinePaint(painter: _Ring(m, still ? 0 : chase)),
            ),
          ),
        );
      },
    );
  }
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
      m.steel(m.night ? const Color(0xFF1A2138) : const Color(0xFF3A4452)),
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

/// Refreshes a list when it is pulled down past its top. A round indicator with
/// an arrow comes down with it, and shows a spinner while [onRefresh] runs.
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
  /// A refresh indicator for [child], which calls [onRefresh].
  const StreamlineRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.refreshLabel,
    this.style,
  });

  /// Refreshes the list. The spinner shows until it completes.
  final Future<void> Function() onRefresh;

  /// The scrolling list.
  final Widget child;

  /// The name of the action to refresh, for a screen reader.
  final String? refreshLabel;

  /// Its style, over [StreamlineThemeData.refreshStyle]. Uses `backgroundColor`
  /// and its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).refreshStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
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
              child: StreamlinePaint(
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
      child: AppContent(child: child),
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

/// A short label for a category, a state or a filter. With a [tone] it has a
/// small light before the text, and with [onDeleted] a button to remove it.
///
/// ```dart
/// StreamlineTag(label: 'Boarding', tone: StreamlineTone.success)
/// ```
///
/// {@category Display}
class StreamlineTag extends StatelessWidget {
  /// A tag with [label].
  const StreamlineTag({
    super.key,
    required this.label,
    this.tone = StreamlineTone.neutral,
    this.icon,
    this.onDeleted,
    this.style,
  });

  /// Its text.
  final String label;

  /// The colour of its light; a neutral tag has none.
  final StreamlineTone tone;

  /// An icon before the text in the colour of [tone], in place of the light.
  final Widget? icon;

  /// Called by the button that removes it; null shows no button.
  final VoidCallback? onDeleted;

  /// Its style, over [StreamlineThemeData.tagStyle]. Uses `backgroundColor`,
  /// `foregroundColor`, `textStyle` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).tagStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final t = toneColors(c, tone);
    final delete = onDeleted;
    final mark = icon;
    final face = StreamlinePaint(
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
                  child: StreamlinePaint(painter: _Lamp(m, t.glass)),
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

/// The button that removes a tag, at its end.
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
              final r = m.end(Offset.zero & s);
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
    final face = m.bezel(c, m.end(Offset.zero & s), 1.3, shadow: 0.3);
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

/// A message across the page, with an icon on a coloured light at its start,
/// buttons below the text, and a close button with [onDismiss].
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
  /// A banner with [message].
  const StreamlineBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = StreamlineTone.info,
    this.icon,
    this.actions = const [],
    this.onDismiss,
    this.style,
  });

  /// The message.
  final Widget message;

  /// A heading above [message].
  final Widget? title;

  /// What the message means, which gives the light its colour and icon. A
  /// screen reader reads a danger banner as soon as it shows.
  final StreamlineTone tone;

  /// The icon on the light; null uses the one of [tone].
  final Widget? icon;

  /// Buttons below the text.
  final List<Widget> actions;

  /// Called by the close button; null shows no button.
  final VoidCallback? onDismiss;

  /// Its style, over [StreamlineThemeData.bannerStyle]. Uses `backgroundColor`,
  /// `foregroundColor`, `textStyle`, `borderRadius` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).bannerStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final t = toneColors(c, tone);
    final head = title;
    final close = onDismiss;
    return Semantics(
      container: true,
      liveRegion: tone == StreamlineTone.danger,
      child: StreamlinePaint(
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
                child: StreamlinePaint(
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
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: AppContent.all(actions),
                        ),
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

/// A measure in a known range, as how full a tank is, shown as a lit bar. With
/// [low], [high] and [optimum] the bar is green, amber or red, depending on how
/// good the value is.
///
/// ```dart
/// StreamlineMeter(value: 0.72, semanticLabel: 'Seats taken')
/// ```
///
/// {@category Feedback}
class StreamlineMeter extends StatelessWidget {
  /// A meter at [value], from [min] to [max].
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
    this.style,
  }) : assert(min < max),
       parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = true,
       onActivePartChanged = null;

  /// A meter with several [parts] of a whole, as what takes the space on a
  /// disk. They stand side by side in their own colours, with a row below for
  /// the name and value of each. The pointer, a tap or the arrow keys pick one,
  /// and the others get darker.
  ///
  /// ```dart
  /// StreamlineMeter.parts(
  ///   const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)],
  ///   semanticLabel: 'Storage',
  ///   total: 256,
  ///   freeLabel: 'Free',
  ///   formatValue: (value) => '$value GB',
  /// )
  /// ```
  const StreamlineMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.semanticLabel,
    this.style,
  }) : value = 0,
       min = 0,
       max = 1,
       low = null,
       high = null,
       optimum = null,
       semanticValue = null;

  /// The parts, in order, for [StreamlineMeter.parts]; null for a meter of one
  /// value.
  final List<RawMeterPart>? parts;

  /// The whole that the [parts] belong to. When it is null or less than their
  /// sum, the sum is used.
  final double? total;

  /// The name of what is left of [total], as "Free", which can then be picked
  /// too; null leaves it empty.
  final String? freeLabel;

  /// Writes the value of one of the [parts], as "84.2 GB"; null writes the
  /// number in the user's language.
  final String Function(double value)? formatValue;

  /// Whether the rows with the names and values show below.
  final bool legend;

  /// Called with the index of the part that is picked, with the length of
  /// [parts] for what is free, or with null for none.
  final ValueChanged<int?>? onActivePartChanged;

  /// The value.
  final double value;

  /// The value of an empty bar.
  final double min;

  /// The value of a full bar.
  final double max;

  /// Values below this are low.
  final double? low;

  /// Values above this are high.
  final double? high;

  /// The best value, which decides which of the ranges is good.
  final double? optimum;

  /// What it measures, for a screen reader.
  final String? semanticLabel;

  /// The value in words, as "72 of 100 seats", for a screen reader; null says
  /// the percentage.
  final String? semanticValue;

  /// Its style, over [StreamlineThemeData.meterStyle]. Uses only its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) =>
      dressed(context, [style, StreamlineTheme.of(context).meterStyle], _build);

  Widget _build(BuildContext context) =>
      parts == null ? _single(context) : _PartsMeter(this);

  Widget _single(BuildContext context) => RawMeter(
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
        child: StreamlinePaint(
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
      ..add(DoubleProperty('max', max))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(FlagProperty('legend', value: legend, ifFalse: 'no legend'))
      ..add(ObjectFlagProperty.has('formatValue', formatValue))
      ..add(ObjectFlagProperty.has('onActivePartChanged', onActivePartChanged))
      ..add(DoubleProperty('low', low))
      ..add(DoubleProperty('high', high))
      ..add(DoubleProperty('optimum', optimum))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null))
      ..add(
        DiagnosticsProperty<StreamlineStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// The glass of a part: its own colour, else its place's as a chart's.
Color _paneOf(Metal m, RawPartsMeterDetails details, int i) =>
    details.parts[i].color ?? seriesGlass(m, i);

class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final StreamlineMeter meter;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final seated = streamlineSeated(context, StreamlineMeter);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return RawPartsMeter(
      parts: meter.parts!,
      total: meter.total,
      freeLabel: meter.freeLabel,
      formatValue: meter.formatValue,
      onActivePartChanged: meter.onActivePartChanged,
      semanticLabel: meter.semanticLabel ?? '',
      motion: const RawMotion.timed(
        duration: Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      ),
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RawPartsMeterBar(
            child: Padding(
              // A little more to point at than the slot itself.
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: SizedBox(
                height: 20,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: details.active == null ? 0 : 1),
                  duration: RawMotion.durationOf(
                    const RawMotion.timed(
                      duration: Duration(milliseconds: 160),
                    ),
                    mode: RawMotionScope.of(context),
                  ),
                  builder: (context, picked, _) => StreamlinePaint(
                    painter: _Panes(m, seated, details, picked, rtl),
                  ),
                ),
              ),
            ),
          ),
          if (meter.legend) ...[const Gap(4), _legend(context, details)],
        ],
      ),
    );
  }

  Widget _legend(BuildContext context, RawPartsMeterDetails details) {
    final m = Metal.of(context);
    final theme = m.theme;
    final scaler = MediaQuery.textScalerOf(context);
    final all = [...details.parts, ?details.free];
    Widget row(int i) {
      final picked = details.active == i;
      return RawPartsMeterItem(
        index: i,
        child: MetalPart(
          states: {
            if (picked && details.states.contains(WidgetState.focused))
              WidgetState.focused,
          },
          reactive: false,
          on: picked ? 1 : 0,
          onDuration: const Duration(milliseconds: 80),
          offDuration: const Duration(milliseconds: 150),
          onCurve: Curves.easeOut,
          paint: (c, s, v) => m.flush(
            c,
            rr(Offset.zero & s, math.max(0, theme.shapes.row - 2)),
            v,
            lamp: v.on,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(
                36,
                RawTapTargets.of(context).sizeOn().height,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: [
                  StreamlinePaint(
                    size: Size.square(math.min(20, scaler.scale(13))),
                    painter: _Pane(
                      m,
                      // What is free is the slot left dark, as in the meter.
                      i == details.parts.length ? null : _paneOf(m, details, i),
                    ),
                  ),
                  const Gap(10),
                  // The value goes under its name where both have no room.
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      children: [
                        Text(all[i].label, style: theme.textTheme.body),
                        Text(
                          all[i].valueText,
                          style: theme.textTheme.body.copyWith(
                            color: m.colors.inkSoft,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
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
        // The rows reach past the slot at both sides, so that their marks and
        // values stand in line with its ends.
        const gap = 4.0, past = 10.0;
        final wide = box.maxWidth + 2 * past;
        final two = wide >= scaler.scale(202) * 2 + gap;
        final across = two ? (wide - gap) / 2 : wide;
        return OverflowBox(
          maxWidth: wide,
          fit: OverflowBoxFit.deferToChild,
          child: Wrap(
            spacing: gap,
            children: [
              for (var i = 0; i < all.length; i++)
                SizedBox(width: across, child: row(i)),
            ],
          ),
        );
      },
    );
  }
}

// The panes in their slot, a chrome bar between two; the lamp is down behind
// those not picked.
class _Panes extends CustomPainter {
  _Panes(this.m, this.seated, this.details, this.picked, this.rtl);

  final Metal m;
  final bool seated;
  final RawPartsMeterDetails details;
  final double picked;
  final bool rtl;

  @override
  void paint(Canvas c, Size s) {
    final face = m.slot(c, rr(Offset.zero & s, m.corner(7)), seated);
    double x(double at) =>
        rtl ? face.right - at * face.width : face.left + at * face.width;
    var from = 0.0;
    for (final (i, part) in details.parts.indexed) {
      if (part.share <= 0) continue;
      // The least still shows its glass.
      final to = math.min(
        1.0,
        math.max(from + 5 / face.width, part.start + part.share),
      );
      final pane = Rect.fromPoints(
        Offset(x(from), face.top),
        Offset(x(to), face.bottom),
      );
      final glass = _paneOf(m, details, i);
      final lit = details.active == i ? 1.0 : 1 - 0.76 * picked;
      c.rect(
        pane,
        vgrad(pane, [
          withA(lighten(glass, 0.14), lit),
          withA(glass, lit),
          withA(darken(glass, 0.08), lit),
        ]),
        within: face,
      );
      if (to < 1) {
        final bar = Rect.fromCenter(
          center: Offset(x(to), face.center.dy),
          width: 2,
          height: face.height,
        );
        c.rect(bar, vgrad(bar, [m.chrome[0], m.chrome[2], m.chrome[3]]));
      }
      from = to;
    }
    innerShadowAll(c, face, 2, const Color(0x80000000), dy: 1.2);
  }

  @override
  bool shouldRepaint(_Panes old) =>
      old.m != m ||
      old.seated != seated ||
      old.details != details ||
      old.picked != picked ||
      old.rtl != rtl;
}

// A part's mark in its line: a small pane in its slot.
class _Pane extends CustomPainter {
  _Pane(this.m, this.glass);

  final Metal m;
  final Color? glass;

  @override
  void paint(Canvas c, Size s) {
    final r = rr(Offset.zero & s, 3.5);
    c.rrect(r, Ink(m.colors.slot));
    if (glass case final glass?) {
      final pane = r.deflate(1.4);
      c.rrect(
        pane,
        vgrad(pane.outerRect, [
          lighten(glass, 0.14),
          glass,
          darken(glass, 0.08),
        ]),
      );
    }
    innerShadowAll(c, r, 1.2, const Color(0x66000000), dy: 0.6);
  }

  @override
  bool shouldRepaint(_Pane old) => old.m != m || old.glass != glass;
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

/// A blank shape in place of content that is still loading. It doesn't move.
///
/// ```dart
/// const StreamlineSkeleton(width: 180)
/// ```
///
/// {@category Feedback}
class StreamlineSkeleton extends StatelessWidget {
  /// A line, [width] wide and [height] high.
  const StreamlineSkeleton({
    super.key,
    this.width,
    this.height = 12,
    this.semanticLabel,
    this.style,
  }) : circle = false;

  /// A circle, [height] across, in place of a picture.
  const StreamlineSkeleton.circle({
    super.key,
    this.height = 40,
    this.semanticLabel,
    this.style,
  }) : width = height,
       circle = true;

  /// The width; null fills the space it is given, or is 160 in a [Row], which
  /// gives none.
  final double? width;

  /// The height.
  final double height;

  /// Whether it is round.
  final bool circle;

  /// What is loading, for a screen reader; null says "Loading" in the user's
  /// language.
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.skeletonStyle]. Uses only its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).skeletonStyle,
  ], _build);

  Widget _build(BuildContext context) => Semantics(
    label: semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
    excludeSemantics: true,
    child: LimitedBox(
      maxWidth: width ?? 160,
      child: SizedBox(
        width: width ?? double.infinity,
        height: height,
        child: StreamlinePaint(painter: _Blank(Metal.of(context), circle)),
      ),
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
        : rr(Offset.zero & s, m.corner(5));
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
