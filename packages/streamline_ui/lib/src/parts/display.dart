import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../material/touch.dart';
import '../theme/fonts.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'entries.dart' show FocusWithin;
import 'readout.dart';
import 'status.dart';

/// A key of the keyboard as text shows it ("Ctrl", "K"): a tiny custard
/// catalin keycap seated in the page, its legend engraved, as written.
///
/// ```dart
/// Row(
///   mainAxisSize: MainAxisSize.min,
///   children: const [
///     StreamlineKbd('Ctrl'),
///     SizedBox(width: 4),
///     StreamlineKbd('K'),
///   ],
/// )
/// ```
///
/// {@category Display}
class StreamlineKbd extends StatelessWidget {
  /// A cap reading [label].
  const StreamlineKbd(this.label, {super.key, this.semanticLabel});

  /// What the cap reads.
  final String label;

  /// What a screen reader hears ("Control").
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final m = Metal.of(context);
    return Semantics(
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: InkPaint(
        painter: _Cap(m),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 3, 8, 5),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              // The text font has no command key: drawn, it stands in line
              // with the letters on the other caps.
              child: label == '\u2318'
                  ? StreamlineIcon(
                      StreamlineIcons.command,
                      size: 14,
                      color: theme.colors.onNeutral,
                    )
                  : Text(
                      label,
                      maxLines: 1,
                      style: theme.textTheme.small.copyWith(
                        color: theme.colors.onNeutral,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        height: 1.2,
                        shadows: const [
                          Shadow(
                            offset: Offset(0, 0.8),
                            color: Color(0x80FFFFFF),
                          ),
                        ],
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
    properties.add(StringProperty('label', label));
  }
}

class _Cap extends CustomPainter {
  _Cap(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    final face = m.seat(c, rr(Offset.zero & s, 6));
    m.catalin(c, face, m.neutral, PV.rest);
  }

  @override
  bool shouldRepaint(_Cap old) => old.m != m;
}

/// How a [StreamlineStat]'s figure moved.
typedef StreamlineStatTrend = RawStatTrend;

/// One figure that matters: its name printed above, the figure lit behind
/// an instrument's glass, how it moved and against what, and a pen trace
/// of its history.
///
/// ```dart
/// StreamlineStat(
///   label: 'On time',
///   value: '94%',
///   change: '3%',
///   trend: StreamlineStatTrend.up,
///   comparison: 'vs last week',
/// )
/// ```
///
/// {@category Display}
class StreamlineStat extends StatelessWidget {
  /// The figure [value] named [label].
  const StreamlineStat({
    super.key,
    required this.label,
    required this.value,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.comparison,
    this.footnote,
    this.history,
    this.historySummary,
  });

  /// What it counts.
  final String label;

  /// The figure, as words.
  final String value;

  /// How much it moved, as words, unsigned.
  final String? change;

  /// Which way it moved.
  final StreamlineStatTrend? trend;

  /// Whether a rise is good news (seats sold) or bad (minutes late).
  final bool increaseIsPositive;

  /// What it moved against ("vs last week").
  final String? comparison;

  /// A note under it.
  final String? footnote;

  /// Its recent values, oldest first, traced in ink under it.
  final List<double>? history;

  /// What the trace says, for a screen reader.
  final String? historySummary;

  @override
  Widget build(BuildContext context) => RawStat(
    label: label,
    value: value,
    change: change,
    trend: trend,
    increaseIsPositive: increaseIsPositive,
    comparison: comparison,
    footnote: footnote,
    history: history,
    historySummary: historySummary,
    builder: (context, s) {
      final theme = StreamlineTheme.of(context);
      final c = theme.colors;
      final ink = switch (s.sentiment) {
        RawStatSentiment.positive => toneColors(c, StreamlineTone.success).ink,
        RawStatSentiment.negative => toneColors(c, StreamlineTone.danger).ink,
        RawStatSentiment.neutral => c.inkSoft,
      };
      final moved = s.signedChange;
      final small = theme.textTheme.small.copyWith(color: c.inkSoft);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            theme.textTheme.caps(s.label, Localizations.maybeLocaleOf(context)),
            semanticsLabel: s.label,
            style: theme.textTheme.overline.copyWith(color: c.inkSoft),
          ),
          const SizedBox(height: 6),
          StreamlineReadout(
            padding: const EdgeInsets.fromLTRB(16, 9, 16, 9),
            // A figure too wide for its tile steps down to fit, in a window
            // as high as its neighbours'.
            child: SizedBox(
              height: legendHeight(
                context,
                [s.value],
                theme.textTheme.display,
                double.infinity,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text.rich(
                  TextSpan(
                    children: [
                      for (final p in s.valueParts)
                        TextSpan(
                          text: p.text,
                          style: p.isUnit
                              ? TextStyle(
                                  fontSize: theme.textTheme.heading.fontSize,
                                )
                              : null,
                        ),
                    ],
                  ),
                  maxLines: 1,
                ),
              ),
            ),
          ),
          if (moved != null || s.comparison != null) ...[
            const SizedBox(height: 6),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                if (moved != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (s.trend != null && s.trend != RawStatTrend.flat)
                        StreamlineIcon(
                          s.trend == RawStatTrend.up
                              ? StreamlineIcons.arrowUp
                              : StreamlineIcons.arrowDown,
                          size: 14,
                          color: ink,
                        ),
                      // A hair apart: the arrow points at the figure, it is
                      // not its first letter.
                      if (s.trend != null && s.trend != RawStatTrend.flat)
                        const Gap(3),
                      Text(
                        moved,
                        style: theme.textTheme.small.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                if (s.comparison != null) Text(s.comparison!, style: small),
              ],
            ),
          ],
          if (s.history.length > 1) ...[
            const SizedBox(height: 8),
            // The figure already says it; the trace is for the eye.
            ExcludeSemantics(
              child: SizedBox(
                height: 28,
                width: double.infinity,
                child: InkPaint(painter: _Trace(s.history, c.inkSoft)),
              ),
            ),
          ],
          if (s.footnote != null) ...[
            const SizedBox(height: 6),
            Text(s.footnote!, style: small),
          ],
        ],
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(StringProperty('value', value))
      ..add(EnumProperty('trend', trend));
  }
}

/// A pen trace of [values] printed across the box, its last point a dot.
class _Trace extends CustomPainter {
  _Trace(this.values, this.ink);

  final List<double> values;
  final Color ink;

  @override
  void paint(Canvas c, Size s) {
    var lo = values.first, hi = values.first;
    for (final v in values) {
      if (v < lo) lo = v;
      if (v > hi) hi = v;
    }
    final span = hi - lo == 0 ? 1.0 : hi - lo;
    Offset at(int i) => Offset(
      2 + (s.width - 4) * i / (values.length - 1),
      s.height - 3 - (s.height - 6) * (values[i] - lo) / span,
    );
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    c
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = ink,
      )
      ..disc(at(values.length - 1), 2.6, Ink(ink));
  }

  @override
  bool shouldRepaint(_Trace old) =>
      !listEquals(old.values, values) || old.ink != ink;
}

/// A person: their initials enamelled on a round cream plate in a chrome
/// ring, or their portrait behind a round glass porthole in that ring. The
/// plate grows with larger text, up to 1.6 times; a portrait keeps [size].
///
/// ```dart
/// const StreamlineAvatar(initials: 'AL', semanticLabel: 'Ada Lund')
/// ```
///
/// {@category Display}
class StreamlineAvatar extends StatelessWidget {
  /// A plate of [initials], or a porthole showing [child].
  const StreamlineAvatar({
    super.key,
    this.initials,
    this.child,
    this.size = 40,
    this.semanticLabel,
  }) : assert(initials != null || child != null);

  /// One or two letters, enamelled when there is no [child].
  final String? initials;

  /// The portrait, usually an [Image], cut round by the ring.
  final Widget? child;

  /// Its width and height.
  final double size;

  /// Who it is, for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final picture = child;
    final Widget face;
    final double d;
    if (picture != null) {
      d = size;
      final rim = math.max(2.0, size * 0.065);
      face = InkPaint(
        painter: _Rim(m, rim),
        foregroundPainter: _Glass(m, rim),
        child: Padding(
          padding: EdgeInsets.all(rim),
          child: ClipOval(child: SizedBox.expand(child: picture)),
        ),
      );
    } else {
      final text = MediaQuery.textScalerOf(context).scale(size) / size;
      d = size * math.min(text, 1.6);
      final letters = initials ?? '';
      face = InkPaint(
        painter: _BadgePainter(m),
        child: Center(
          child: Text(
            letters,
            maxLines: 1,
            textScaler: TextScaler.noScaling,
            style: streamlineScriptStyle(
              theme.textTheme.legend.copyWith(
                fontSize: d * 0.34,
                letterSpacing: d * 0.02,
                // The plate is cream enamel by day and by night.
                color: theme.colors.onNeutral,
              ),
              letters,
            ),
          ),
        ),
      );
    }
    return Semantics(
      label: semanticLabel,
      image: picture != null,
      excludeSemantics: semanticLabel != null,
      child: SizedBox.square(dimension: d, child: face),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('initials', initials))
      ..add(DoubleProperty('size', size, defaultValue: 40));
  }
}

class _BadgePainter extends CustomPainter {
  _BadgePainter(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    final face = m.bezel(c, stadium(Offset.zero & s), 2.6, shadow: 0.6);
    c.rrect(
      face,
      radial(face.center - Offset(0, face.height * 0.25), face.width * 0.8, [
        lighten(m.colors.cream, m.night ? 0.1 : 0.35),
        m.colors.cream,
      ]),
    );
    innerShadowAll(c, face, 1.6, const Color(0x40000000), dy: 0.8);
  }

  @override
  bool shouldRepaint(_BadgePainter old) => old.m != m;
}

class _Rim extends CustomPainter {
  _Rim(this.m, this.rim);

  final Metal m;
  final double rim;

  @override
  void paint(Canvas c, Size s) {
    final face = m.bezel(c, stadium(Offset.zero & s), rim, shadow: 0.6);
    c.rrect(face, Ink(m.colors.dial));
  }

  @override
  bool shouldRepaint(_Rim old) => old.m != m || old.rim != rim;
}

/// The porthole's glass over the portrait: shade under the bezel's lip and
/// the room caught along its top.
class _Glass extends CustomPainter {
  _Glass(this.m, this.rim);

  final Metal m;
  final double rim;

  @override
  void paint(Canvas c, Size s) {
    final face = stadium(Offset.zero & s).deflate(rim);
    innerShadowAll(
      c,
      face,
      math.max(1.6, rim * 0.8),
      Color.fromRGBO(0, 0, 0, m.night ? 0.6 : 0.28),
      dy: 1,
    );
    final sky = Rect.fromLTWH(
      face.left + face.width * 0.2,
      face.top + 1.5,
      face.width * 0.6,
      face.height * 0.28,
    );
    c.drawOval(
      sky,
      vgrad(sky, [
        m.night ? const Color(0x1AFFFFFF) : const Color(0x47FFFFFF),
        const Color(0x00FFFFFF),
      ]).paint,
    );
  }

  @override
  bool shouldRepaint(_Glass old) => old.m != m || old.rim != rim;
}

/// A row of [StreamlineAvatar]s, each porthole lying over the next one's
/// edge, the first on top. Past [max], one more porthole counts the rest.
///
/// ```dart
/// const StreamlineAvatarGroup(
///   max: 3,
///   children: [
///     StreamlineAvatar(initials: 'AL'),
///     StreamlineAvatar(initials: 'BK'),
///     StreamlineAvatar(initials: 'CM'),
///     StreamlineAvatar(initials: 'DN'),
///   ],
/// )
/// ```
///
/// {@category Display}
class StreamlineAvatarGroup extends StatelessWidget {
  /// A row of [children].
  const StreamlineAvatarGroup({
    super.key,
    required this.children,
    this.max,
    this.size = 40,
    this.overlap = 8,
    this.semanticLabel,
  });

  /// The avatars, each [size] across.
  final List<Widget> children;

  /// How many to show before counting the rest; all when null.
  final int? max;

  /// How wide each porthole is.
  final double size;

  /// How far each lies over the next.
  final double overlap;

  /// Who they are, for a screen reader ("Ada, Ben and 2 more").
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final cap = max;
    final shown = cap == null ? children : children.take(cap).toList();
    final rest = children.length - shown.length;
    final discs = [
      ...shown,
      // The count reads "+2" right to left too (the mark keeps it left to
      // right).
      if (rest > 0) StreamlineAvatar(initials: '\u200E+$rest', size: size),
    ];
    final step = size - overlap;
    // Every porthole keeps [size], so they lie evenly over each other; the
    // group's label carries the names.
    return Semantics(
      container: true,
      label: semanticLabel,
      child: MediaQuery.withNoTextScaling(
        child: SizedBox(
          height: size,
          width: size + step * (discs.length - 1),
          child: Stack(
            children: [
              // Drawn last to first: the first porthole lies on top.
              for (var i = discs.length - 1; i >= 0; i--)
                PositionedDirectional(
                  start: step * i,
                  top: 0,
                  width: size,
                  height: size,
                  child: discs[i],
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
      ..add(IntProperty('children', children.length))
      ..add(IntProperty('max', max));
  }
}

/// One line of a [StreamlineDescriptionList]: a [term] and its [details].
@immutable
class StreamlineDescription {
  /// [details] for [term].
  const StreamlineDescription(this.term, this.details);

  /// What is described.
  final String term;

  /// What it is, usually a [Text].
  final Widget details;
}

/// Facts set out as terms and their details, as on a timetable's card: the
/// terms printed soft at the start, the details beside them. Narrow, or
/// with large text, each detail goes under its term.
///
/// ```dart
/// const StreamlineDescriptionList(
///   items: [
///     StreamlineDescription('Departs', Text('Fenwick, 08:40')),
///     StreamlineDescription('Arrives', Text('Dorley, 11:05')),
///   ],
/// )
/// ```
///
/// {@category Display}
class StreamlineDescriptionList extends StatelessWidget {
  /// A list of [items].
  const StreamlineDescriptionList({
    super.key,
    required this.items,
    this.stacked,
    this.termFlex = 2,
    this.detailsFlex = 3,
  });

  /// The lines.
  final List<StreamlineDescription> items;

  /// Whether each detail goes under its term; when null, it does narrower
  /// than 360 or with large text.
  final bool? stacked;

  /// The terms' share of the width, side by side.
  final int termFlex;

  /// The details' share of the width, side by side.
  final int detailsFlex;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final c = theme.colors;
    final termStyle = theme.textTheme.small.copyWith(
      color: c.inkSoft,
      fontWeight: FontWeight.w600,
    );
    final detailStyle = theme.textTheme.body.copyWith(color: c.ink);
    return LayoutBuilder(
      builder: (context, constraints) {
        final big = MediaQuery.textScalerOf(context).scale(10) > 15;
        final under =
            stacked ??
            (big ||
                (constraints.hasBoundedWidth && constraints.maxWidth < 360));
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, item) in items.indexed)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                child: MergeSemantics(
                  child: under
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.term, style: termStyle),
                            const SizedBox(height: 2),
                            DefaultTextStyle.merge(
                              style: detailStyle,
                              child: item.details,
                            ),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Expanded(
                              flex: termFlex,
                              child: Text(item.term, style: termStyle),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: detailsFlex,
                              child: DefaultTextStyle.merge(
                                style: detailStyle,
                                child: item.details,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('stacked', value: stacked, ifTrue: 'stacked'));
  }
}

/// Which page of a set is showing: a row of jewel lamps, the current one
/// lit. With [onPageChanged], each lamp is a key to its page.
///
/// ```dart
/// StreamlinePageDots(
///   pageCount: 4,
///   page: page,
///   onPageChanged: (i) => setState(() => page = i),
/// )
/// ```
///
/// {@category Navigation}
class StreamlinePageDots extends StatelessWidget {
  /// Lamps for [pageCount] pages, [page] lit.
  const StreamlinePageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.pageLabel,
  });

  /// How many pages.
  final int pageCount;

  /// The page showing, from 0.
  final int page;

  /// Called with a page's index when its lamp is pressed; null: the lamps
  /// only show.
  final ValueChanged<int>? onPageChanged;

  /// A page's name for a screen reader; "Slide 2 of 4" when null.
  final String Function(int index, int count)? pageLabel;

  /// Each lamp's cell: wide enough for a finger between its neighbours.
  static const double _cell = 24;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    String label(int i) =>
        pageLabel?.call(i, pageCount) ?? words.carouselSlideLabel(i, pageCount);
    final tap = onPageChanged;
    // Where the lamps take a tap, a cell is at least the reach a finger or a
    // pointer needs; the lamps stay as drawn, spaced to their cells.
    final reach = tap == null ? Size.zero : RawTapTargets.of(context).sizeOn();
    return Semantics(
      container: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < pageCount; i++)
            SizedBox(
              width: math.max(_cell, reach.width),
              height: math.max(_cell + 4, reach.height),
              child: tap == null
                  ? Semantics(
                      label: label(i),
                      selected: i == page,
                      child: _PageLamp(current: i == page, states: const {}),
                    )
                  : RawButton(
                      onPressed: () => tap(i),
                      semanticLabel: label(i),
                      semanticSelected: i == page,
                      builder: (context, states, _) =>
                          _PageLamp(current: i == page, states: states),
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
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('page', page));
  }
}

class _PageLamp extends StatelessWidget {
  const _PageLamp({required this.current, required this.states});

  final bool current;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return MetalPart(
      states: states,
      on: current ? 1 : 0,
      onDuration: const Duration(milliseconds: 180),
      offDuration: const Duration(milliseconds: 260),
      onCurve: Curves.easeOutCubic,
      paint: (c, s, v) {
        final o = s.center(Offset.zero);
        m
          ..pool(c, rr((Offset.zero & s).deflate(1), 8), v.focus)
          ..jewel(c, o, 4, math.max(v.on, 0.4 * v.press).clamp(0.0, 1.0))
          // The reflection on the lamp's chrome bezel and its glass.
          ..streak(
            c,
            RRect.fromRectAndRadius(
              Rect.fromCircle(center: o, radius: 6),
              const Radius.circular(6),
            ),
            v,
          );
      },
    );
  }
}

/// A score out of [count]: a row of amber jewel lamps lit up to [value],
/// half a lamp for a half with [allowHalf]. A pointer over it lights, at
/// half strength, the lamps it would set; arrow keys step it.
///
/// ```dart
/// StreamlineRating(
///   value: stars,
///   onChanged: (v) => setState(() => stars = v),
///   semanticLabel: 'Your rating',
/// )
/// ```
///
/// {@category Inputs}
class StreamlineRating extends StatelessWidget {
  /// A rating showing [value].
  const StreamlineRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.count = 5,
    this.allowHalf = false,
    this.readOnly = false,
    this.size = 28,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// The score, from 0 to [count].
  final double value;

  /// Called with a new score; null: disabled.
  final ValueChanged<double>? onChanged;

  /// How many lamps.
  final int count;

  /// Whether a half lamp can be set.
  final bool allowHalf;

  /// Shows a score only: it takes no focus or input.
  final bool readOnly;

  /// Each lamp's width and height.
  final double size;

  /// What is rated, for a screen reader.
  final String? semanticLabel;

  /// The rating's focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when first shown.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final off = onChanged == null && !readOnly;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return FocusWithin(
      builder: (context, focused) => RawRating(
        value: value,
        onChanged: onChanged,
        itemCount: count,
        allowHalf: allowHalf,
        readOnly: readOnly,
        semanticLabel: semanticLabel,
        focusNode: focusNode,
        autofocus: autofocus,
        layoutBuilder: (context, items) {
          final row = Row(mainAxisSize: MainAxisSize.min, children: items);
          if (readOnly) return row;
          // Keyboard focus: the copper lamp under the row of jewels.
          return TweenAnimationBuilder<double>(
            tween: Tween(end: focused ? 1 : 0),
            duration: const Duration(milliseconds: 120),
            builder: (context, f, child) =>
                InkPaint(painter: _RatingPool(m, f), child: child),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: row,
            ),
          );
        },
        itemBuilder: (context, item) {
          final target = item.fill <= 0
              ? 0.0
              : (item.isPreview ? 0.5 : 1.0) * (off ? 0.5 : 1);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: target),
              duration: const Duration(milliseconds: 120),
              builder: (context, lit, _) => InkPaint(
                size: Size.square(size),
                painter: _RatingLamp(
                  m,
                  lit: lit,
                  half: item.fill > 0 && item.fill < 1,
                  rtl: rtl,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('count', count, defaultValue: 5))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read only'));
  }
}

class _RatingPool extends CustomPainter {
  _RatingPool(this.m, this.focus);

  final Metal m;
  final double focus;

  @override
  void paint(Canvas c, Size s) =>
      m.pool(c, rr(Offset.zero & s, s.height / 2), focus);

  @override
  bool shouldRepaint(_RatingPool old) => old.m != m || old.focus != focus;
}

class _RatingLamp extends CustomPainter {
  _RatingLamp(
    this.m, {
    required this.lit,
    required this.half,
    required this.rtl,
  });

  final Metal m;
  final double lit;
  final bool half;
  final bool rtl;

  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero);
    final r = s.shortestSide * 0.3;
    final glass = m.colors.lamp;
    // Lamps side by side: each throws a little light, not a pool each.
    if (!half) {
      m.jewel(c, o, r, lit, color: glass, glow: 0.3);
      return;
    }
    // Half a score: the glass's start half lit, its end half dark, inside
    // the chrome ring.
    m.jewel(c, o, r, 0, color: glass);
    c
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: r + 0.2)))
      ..clipRect(
        rtl
            ? Rect.fromLTRB(o.dx, 0, s.width, s.height)
            : Rect.fromLTRB(0, 0, o.dx, s.height),
      );
    m.jewel(c, o, r, lit, color: glass, glow: 0);
    c.restore();
  }

  @override
  bool shouldRepaint(_RatingLamp old) =>
      old.m != m || old.lit != lit || old.half != half || old.rtl != rtl;
}

/// Turns a [StreamlineCarousel] from outside: [RawCarouselController].
typedef StreamlineCarouselController = RawCarouselController;

/// Slides seen one at a time through a window in a chrome frame, as on a
/// slide viewer: a swipe, the step keys or a page's lamp turns them. Under
/// the window, the keys either side of a row of [StreamlinePageDots].
///
/// ```dart
/// StreamlineCarousel(
///   height: 220,
///   itemCount: rooms.length,
///   itemBuilder: (context, i) => Image.asset(rooms[i], fit: BoxFit.cover),
///   semanticLabel: 'Rooms',
/// )
/// ```
///
/// {@category Display}
class StreamlineCarousel extends StatelessWidget {
  /// A carousel of [itemCount] slides built by [itemBuilder].
  const StreamlineCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.initialPage = 0,
    this.viewportFraction = 1,
    this.loop = false,
    this.autoplayInterval,
    this.onPageChanged,
    this.semanticLabel,
    this.showControls = true,
    this.height,
  });

  /// How many slides.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// Turns the slides from outside.
  final StreamlineCarouselController? controller;

  /// The slide it opens on.
  final int initialPage;

  /// How much of the window's width a slide takes; under 1 the next one
  /// shows at the edge.
  final double viewportFraction;

  /// Whether the last slide leads on to the first.
  final bool loop;

  /// How often it turns by itself; never when null. It stops while hovered
  /// or focused, and under Reduce Motion.
  final Duration? autoplayInterval;

  /// Called with the slide it turns to.
  final ValueChanged<int>? onPageChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Whether the keys and lamps show under the window.
  final bool showControls;

  /// The frame's height; when null, the height it is given, or 240 where
  /// that is unbounded.
  final double? height;

  /// The chrome round the window.
  static const double _rim = 5;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return RawCarousel(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      controller: controller,
      initialPage: initialPage,
      viewportFraction: viewportFraction,
      loop: loop,
      autoplayInterval: autoplayInterval,
      onPageChanged: onPageChanged,
      semanticLabel: semanticLabel,
      slidePadding: EdgeInsets.symmetric(
        horizontal: viewportFraction < 1 ? 4 : 0,
      ),
      // The frame's window cuts the slides, with its own round corners.
      clipBehavior: Clip.none,
      layoutBuilder: (context, viewport, controls) => LayoutBuilder(
        builder: (context, box) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height:
                  height ??
                  (box.hasBoundedHeight
                      ? math.max(0, box.maxHeight - (showControls ? 52 : 0))
                      : 240),
              child: _Window(focused: controls.focused, child: viewport),
            ),
            if (showControls) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  StreamlineIconButton(
                    small: true,
                    onPressed: controls.previous,
                    semanticLabel: words.previousPageTooltip,
                    icon: const StreamlineIcon(StreamlineIcons.chevronStart),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: StreamlinePageDots(
                        pageCount: controls.count,
                        page: controls.page,
                        onPageChanged: controls.goToPage,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  StreamlineIconButton(
                    small: true,
                    onPressed: controls.next,
                    semanticLabel: words.nextPageTooltip,
                    icon: const StreamlineIcon(StreamlineIcons.chevronEnd),
                  ),
                ],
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
      ..add(IntProperty('itemCount', itemCount))
      ..add(DoubleProperty('viewportFraction', viewportFraction))
      ..add(FlagProperty('loop', value: loop, ifTrue: 'loop'));
  }
}

/// The carousel's window: the slides behind a chrome frame (a seat on a
/// framed surface), lit from below while the keyboard is on it.
class _Window extends StatelessWidget {
  const _Window({required this.focused, required this.child});

  final bool focused;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final seated = streamlineSeated(context, StreamlineCarousel);
    final r = m.theme.shapes.card;
    final inset = seated ? 1.4 : StreamlineCarousel._rim;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: focused ? 1 : 0),
      duration: const Duration(milliseconds: 120),
      builder: (context, f, child) =>
          InkPaint(painter: _WindowFrame(m, seated, r, f), child: child),
      child: Padding(
        padding: EdgeInsets.all(inset),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(math.max(0, r - inset)),
          child: child,
        ),
      ),
    );
  }
}

class _WindowFrame extends CustomPainter {
  _WindowFrame(this.m, this.seated, this.radius, this.focus);

  final Metal m;
  final bool seated;
  final double radius;
  final double focus;

  @override
  void paint(Canvas c, Size s) {
    final face = m.frame(
      c,
      rr(Offset.zero & s, radius),
      StreamlineCarousel._rim,
      seated,
      focus: focus,
    );
    c.rrect(face, Ink(m.colors.dial));
  }

  @override
  bool shouldRepaint(_WindowFrame old) =>
      old.m != m ||
      old.seated != seated ||
      old.radius != radius ||
      old.focus != focus;
}
