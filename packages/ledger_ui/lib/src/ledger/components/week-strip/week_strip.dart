import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../check/check.dart';
import '../../localizations.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// How a day of a [LedgerWeekStrip] went.
enum LedgerDayMark {
  /// It is done.
  kept,

  /// It was missed.
  missed,

  /// It is today and not done yet.
  today,

  /// It is still to come.
  upcoming,
}

/// The seven days of a week and which of them are done, as for a habit. It
/// can't be pressed.
///
/// ```dart
/// LedgerWeekStrip(days: const [LedgerDayMark.kept, LedgerDayMark.kept, LedgerDayMark.missed, LedgerDayMark.today, LedgerDayMark.upcoming, LedgerDayMark.upcoming, LedgerDayMark.upcoming], semanticLabel: 'Morning pages this week')
/// ```
class LedgerWeekStrip extends StatelessWidget {
  /// A week of [days].
  const LedgerWeekStrip({
    required this.days,
    this.letters = _letters,
    this.names = _names,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The seven days, Monday first unless [letters] and [names] begin with
  /// another day.
  final List<LedgerDayMark> days;

  /// The letter of each day. In another language than English they are
  /// translated if you give none.
  final List<String> letters;

  /// The name of each day for a screen reader. In another language than English
  /// they are translated if you give none.
  final List<String> names;

  /// What the week is about, as the name for a screen reader; null takes
  /// [LedgerLocalizations.thisWeek].
  final String? semanticLabel;

  static const List<String> _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const List<String> _names = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// Its style, over [LedgerComponentThemes.calendar].
  ///
  /// Uses only `foregroundColor`, `sideColor`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerDayMark>('days', days))
      ..add(IterableProperty<String>('letters', letters))
      ..add(IterableProperty<String>('names', names))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(days.length == 7, 'a week has seven days');
    assert(letters.length == 7 && names.length == 7, 'seven of each');
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.calendar], const {});
    final mark = so.sized(BoxConstraints.tight(const Size.square(_mark)));
    final words = LedgerLocalizations.of(context);
    // Left at Ledger's English, the days take the reader's language: their
    // short names spoken, their narrow ones printed.
    final english =
        (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en';
    final shared = RawWidgetsLocalizations.of(context);
    final spoken = english || !identical(names, _names)
        ? names
        : [for (var d = 1; d <= 7; d++) shared.formatShortWeekday(d)];
    final printed = english || !identical(letters, _letters)
        ? letters
        : [for (var d = 1; d <= 7; d++) shared.formatNarrowWeekday(d)];
    return RawValueSemantics(
      label: (semanticLabel ?? LedgerLocalizations.of(context).thisWeek),
      value: [
        for (var i = 0; i < 7; i++) words.dayMarkLabel(spoken[i], days[i]),
      ].join(', '),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _gap,
        children: [
          for (var i = 0; i < 7; i++)
            SizedBox(
              width: math.max(_column, mark.minWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: _lift,
                children: [
                  ConstrainedBox(
                    constraints: mark,
                    child: days[i] == LedgerDayMark.kept
                        ? LedgerCheck(value: true, size: mark.minWidth)
                        : CustomPaint(
                            painter: _MarkPainter(
                              days[i],
                              ring: so.sideColor ?? t.borderStrong,
                              ink: so.foregroundColor ?? t.textPrimary,
                              faint: t.textTertiary,
                            ),
                          ),
                  ),
                  Text(
                    printed[i],
                    textScaler: TextScaler.noScaling,
                    style: so.textStyleOver(
                      t.tag.colored(
                        days[i] == LedgerDayMark.today
                            ? t.textPrimary
                            : t.textTertiary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Each day a column as wide
  // as its 20 mark, its letter centred 6 under, 34 apart (14 between), so
  // the first mark stands on the strip's start, not 5 in.
  static const double _column = _mark;
  static const double _mark = 20;
  static const double _lift = 6;
  static const double _gap = 14;
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(
    this.mark, {
    required this.ring,
    required this.ink,
    required this.faint,
  });

  final LedgerDayMark mark;
  final Color ring;
  final Color ink;
  final Color faint;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    switch (mark) {
      case LedgerDayMark.kept:
        break;
      case LedgerDayMark.missed:
        canvas
          ..drawCircle(c, r - .75, line..color = ring)
          ..drawLine(
            c + Offset(-r * .45, r * .45),
            c + Offset(r * .45, -r * .45),
            line
              ..color = faint
              ..strokeWidth = 1.25
              ..strokeCap = StrokeCap.round,
          );
      case LedgerDayMark.today:
        canvas
          ..drawCircle(c, r - .75, line..color = ink)
          ..drawCircle(c, 2, Paint()..color = ink);
      case LedgerDayMark.upcoming:
        canvas.drawCircle(c, 1.75, Paint()..color = faint);
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.mark != mark ||
      old.ring != ring ||
      old.ink != ink ||
      old.faint != faint;
}
