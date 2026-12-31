import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawButton;

import 'faint.dart';
import 'glass.dart';
import 'press_reach.dart';
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'tones.dart';

const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);
const _line = Tones(
  Color(0x29000000),
  Color(0x38FFFFFF),
  Color(0x4D000000),
  Color(0x5CFFFFFF),
);

/// One moment of a [GlassTimeline]: what happened, and when.
///
/// ```dart
/// GlassTimeline(
///   index: 0,
///   entries: const [
///     GlassTimelineEntry(time: Text('11:40'), title: Text('Summit'), subtitle: Text('2,054 m, in cloud')),
///     GlassTimelineEntry(time: Text('16:30'), title: Text('Bus home')),
///   ],
/// )
/// ```
@immutable
class GlassTimelineEntry {
  /// Creates a moment.
  const GlassTimelineEntry({
    required this.title,
    this.time,
    this.subtitle,
    this.onTap,
  });

  /// What happened, in the page's ink; semibold while it is now.
  final Widget title;

  /// When, above the [title] in the second ink and figures of one width.
  final Widget? time;

  /// More about it, under the [title] in the second ink.
  final Widget? subtitle;

  /// Called when the moment is tapped; it is a button when it is set, its words fainter while it is held.
  final VoidCallback? onTap;
}

/// Moments in order down a thin line at the start, a dot for each: what has passed is in the accent, the moment that is now is a larger
/// accent dot with a soft halo, and what is to come is a ring in the line's grey.
///
/// A moment with a [GlassTimelineEntry.onTap] is a button. When [index] moves on, the accent runs down the line to the next dot and its halo goes with it; with Reduce
/// Motion it is there at once. A screen reader reads each moment as one, and hears the one that is now as selected.
///
/// ```dart
/// GlassTimeline(
///   index: 1,
///   entries: const [
///     GlassTimelineEntry(time: Text('08:10'), title: Text('Left the hut')),
///     GlassTimelineEntry(time: Text('11:40'), title: Text('Summit')),
///     GlassTimelineEntry(time: Text('16:30'), title: Text('Bus home')),
///   ],
/// )
/// ```
class GlassTimeline extends StatefulWidget {
  /// Creates a timeline of [entries].
  const GlassTimeline({
    super.key,
    required this.entries,
    this.index,
    this.brightness,
  });

  /// The moments, the first at the top.
  final List<GlassTimelineEntry> entries;

  /// Which of [entries] is now: those before it have passed, those after it are to come. All have passed, and none is now, when null.
  final int? index;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassTimeline> createState() => _GlassTimelineState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(IntProperty('index', index, defaultValue: null));
  }
}

class _GlassTimelineState extends State<GlassTimeline>
    with SingleTickerProviderStateMixin {
  late final _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final _eased = CurvedAnimation(
    parent: _run,
    curve: Curves.easeInOutCubic,
  );
  late double _from = _now, _to = _now;

  // Where now is along the line, in moments; past the last when none is.
  double get _now => (widget.index ?? widget.entries.length + 1).toDouble();

  double get _at => _from + (_to - _from) * _eased.value;

  @override
  void didUpdateWidget(GlassTimeline old) {
    super.didUpdateWidget(old);
    if (_now == _to) return;
    _from = _at;
    _to = _now;
    if (Moves.of(context) == Moves.all) {
      _run.forward(from: 0);
    } else {
      _run.value = 1;
    }
  }

  @override
  void dispose() {
    _eased.dispose();
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.entries,
        scaler = MediaQuery.textScalerOf(context),
        sizes = Sizes.of(context),
        apart = GlassSizes.isDesktopOf(context) ? 10.0 : 12.0;
    return TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        final ink = pageInk(context).at(dark, strong),
            second = _second.at(dark, strong),
            line = _line.at(dark, strong),
            accent = accentTone(context, dark, strong);
        return AnimatedBuilder(
          animation: _eased,
          builder: (context, _) {
            final now = _at;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, entry) in entries.indexed)
                  _Moment(
                    now: widget.index == i,
                    onTap: entry.onTap,
                    rail: _Rail(
                      i: i,
                      count: entries.length,
                      now: now,
                      // The middle of the first line beside it.
                      dot: entry.time == null
                          ? scaler.scale(sizes.words) * 1.3 / 2
                          : scaler.scale(sizes.note) * 1.3 / 2 + 1,
                      line: line,
                      accent: accent,
                    ),
                    apart: apart,
                    last: i == entries.length - 1,
                    children: [
                      if (entry.time case final time?)
                        DefaultTextStyle.merge(
                          style: TextStyle(
                            fontSize: sizes.note,
                            height: 1.3,
                            leadingDistribution: TextLeadingDistribution.even,
                            color: second,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                          child: time,
                        ),
                      DefaultTextStyle.merge(
                        style: TextStyle(
                          fontSize: sizes.words,
                          height: wordsLineHeight,
                          leadingDistribution: TextLeadingDistribution.even,
                          color: ink,
                          fontWeight: (now - i).abs() < .5
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                        child: entry.title,
                      ),
                      if (entry.subtitle case final subtitle?)
                        DefaultTextStyle.merge(
                          style: TextStyle(
                            fontSize: sizes.note,
                            height: 1.3,
                            leadingDistribution: TextLeadingDistribution.even,
                            color: second,
                          ),
                          child: subtitle,
                        ),
                    ],
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

// One moment: its part of the line and its words, a button where it has something to do.
class _Moment extends StatelessWidget {
  const _Moment({
    required this.now,
    required this.onTap,
    required this.rail,
    required this.apart,
    required this.last,
    required this.children,
  });

  final bool now, last;
  final VoidCallback? onTap;
  final _Rail rail;

  // The room beside the line, and under the words of all but the last.
  final double apart;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
    Widget moment(Set<WidgetState> states) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: apart,
        children: [
          SizedBox(width: 14, child: CustomPaint(painter: rail)),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : apart),
              child: onTap == null
                  ? words
                  : Align(
                      alignment: AlignmentDirectional.topStart,
                      child: Ring(
                        shown: states.contains(WidgetState.focused),
                        shape: const GlassShape.rounded(4),
                        child: Strength(
                          strength: states.contains(WidgetState.pressed)
                              ? .5
                              : 1,
                          child: words,
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
    return onTap == null
        ? MergeSemantics(
            child: Semantics(
              selected: now ? true : null,
              child: moment(const {}),
            ),
          )
        : RawButton(
            reach: rowReach,
            onPressed: onTap,
            selected: now,
            semanticSelected: now ? true : null,
            builder: (context, states, _) => moment(states),
          );
  }
}

// The line beside one moment, its dot, and as much of the accent as has reached them.
class _Rail extends CustomPainter {
  const _Rail({
    required this.i,
    required this.count,
    required this.now,
    required this.dot,
    required this.line,
    required this.accent,
  });
  final int i, count;
  final double now, dot;
  final Color line, accent;

  // A ring to come is 4 across its middle and 2 wide: the line stops at its edge, and the page shows inside it.
  static const _ring = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    Paint pen(Color c) => Paint()
      ..color = c
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.butt;
    final passed = now >= i, here = (1 - (now - i).abs()).clamp(0.0, 1.0);
    // Into the dot: the second half of the way from the moment before; out of it, the first half of the way to the next.
    final into = passed ? dot : dot - _ring, outOf = passed ? dot : dot + _ring;
    if (i > 0) {
      final done = ((now - (i - 1)) * 2 - 1).clamp(0.0, 1.0);
      canvas.drawLine(Offset(x, 0), Offset(x, into), pen(line));
      if (done > 0) {
        canvas.drawLine(Offset(x, 0), Offset(x, into * done), pen(accent));
      }
    }
    if (i < count - 1) {
      final done = ((now - i) * 2).clamp(0.0, 1.0);
      canvas.drawLine(Offset(x, outOf), Offset(x, size.height), pen(line));
      if (done > 0) {
        canvas.drawLine(
          Offset(x, outOf),
          Offset(x, outOf + (size.height - outOf) * done),
          pen(accent),
        );
      }
    }
    final middle = Offset(x, dot);
    if (here > 0) {
      canvas.drawCircle(
        middle,
        5 + 6 * here,
        Paint()..color = accent.withValues(alpha: .22 * here),
      );
    }
    if (passed) {
      canvas.drawCircle(middle, 4 + 2 * here, Paint()..color = accent);
    } else {
      canvas.drawCircle(
        middle,
        4,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_Rail old) =>
      old.i != i ||
      old.count != count ||
      old.now != now ||
      old.dot != dot ||
      old.line != line ||
      old.accent != accent;
}
