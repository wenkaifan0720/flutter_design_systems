/// The header and the marks that the two calendars share.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../components/pressable/pressable.dart';
import '../theme.dart';
import '../style.dart';
import 'face.dart';
import 'state_face.dart';
import 'styled.dart';

/// Whether the numbers of the weeks stand beside them, as [shows] says; null shows
/// them where weeks are chosen.
bool ledgerNumbersWeeks(RawCalendarUnit unit, bool? shows) =>
    shows ?? unit == RawCalendarUnit.week;

/// The name over a calendar's days. A press shows the months of the year, and
/// another the years.
class LedgerCalendarName extends StatelessWidget {
  /// The name that [header] has.
  const LedgerCalendarName(this.header, {super.key, this.maxLines});

  /// What the calendar says about its header.
  final RawCalendarHeaderDetails header;

  /// The most lines of it; null wraps it as often as it needs.
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    Widget name({bool isHot = false}) => Text(
      header.label,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      style: t.barTitle
          .colored(t.textPrimary)
          .copyWith(
            decoration: isHot ? TextDecoration.underline : null,
            decorationColor: t.textPrimary,
          ),
    );
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: MergeSemantics(
        child: Semantics(
          header: true,
          liveRegion: true,
          child: switch (header.zoomOut) {
            null => name(),
            final zoomOut => RawTapTargetPadding(
              alignment: AlignmentDirectional.centerStart,
              child: LedgerPressable(
                onTap: zoomOut,
                child: Builder(
                  builder: (context) =>
                      name(isHot: LedgerPressStates.isHot(context)),
                ),
              ),
            ),
          },
        ),
      ),
    );
  }
}

/// The number of a week beside its days.
class LedgerWeekNumber extends StatelessWidget {
  /// The number [label].
  const LedgerWeekNumber(this.label, {super.key});

  /// The number.
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    return Center(
      heightFactor: 1,
      child: Text(
        label,
        maxLines: 1,
        style: t.tag
            .colored(t.textTertiary)
            .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      ),
    );
  }
}

/// The background of a range behind [day], [height] high. It runs from the
/// middle of the first to the middle of the last, and is darker than the page
/// and than a sheet, so it shows on both.
class LedgerSpanBand extends StatelessWidget {
  /// The background behind [day].
  const LedgerSpanBand({super.key, required this.day, required this.height});

  /// What it is behind.
  final RawCalendarDayDetails day;

  /// Its height.
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final isStart = day.isRangeStart;
    final isEnd = day.isRangeEnd || day.isPreviewEnd;
    // A range of one day has none, chosen or under the pointer: with the start
    // waiting, the pointer on the start draws nothing beside it.
    // Nor has a month whose range goes on in the next row.
    final isAlone =
        day.unit != RawCalendarUnit.day &&
        (isStart && day.isRowEnd || isEnd && day.isRowStart);
    if (!(day.inRange || day.inPreview) ||
        isStart && isEnd ||
        isAlone ||
        !day.inMonth) {
      return const SizedBox.shrink();
    }
    return Align(
      alignment: isStart
          ? AlignmentDirectional.centerEnd
          : isEnd
          ? AlignmentDirectional.centerStart
          : Alignment.center,
      child: FractionallySizedBox(
        widthFactor: isStart || isEnd ? .5 : 1,
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _BandPaint(day.inRange ? t.surfaceAlt : t.hairline),
          ),
        ),
      ),
    );
  }
}

class _BandPaint extends CustomPainter {
  const _BandPaint(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..color = color
      ..isAntiAlias = false,
  );

  @override
  bool shouldRepaint(_BandPaint oldDelegate) => oldDelegate.color != color;
}

/// A week, a month, a quarter or a year of a calendar. A chosen one is filled
/// with the text's colour, and the one of today has a line round it.
class LedgerPeriodMark extends StatelessWidget {
  /// The mark of [day].
  const LedgerPeriodMark({
    super.key,
    required this.day,
    required this.states,
    this.isRinged = false,
    this.style,
    this.child,
  });

  /// What it marks.
  final RawCalendarDayDetails day;

  /// The states of its button.
  final Set<WidgetState> states;

  /// Whether the line for today is round it.
  final bool isRinged;

  /// Its style, over [LedgerComponentThemes.calendar].
  final LedgerStyle? style;

  /// The days of a week; null shows its name.
  final Widget? child;

  /// The colour of the text of [day].
  static Color inkOf(LedgerThemeData t, RawCalendarDayDetails day) =>
      !day.enabled
      ? t.textFaint
      : day.isChosen
      ? t.textInverse
      : day.inMonth || day.unit == RawCalendarUnit.week
      ? t.textPrimary
      : t.textTertiary;

  /// The line round what is today.
  static const double ring = LedgerChromeMetrics.focusRing;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf(
      [style, t.components.calendar],
      {
        // A week between the ends of a range counts as selected too.
        ...states.difference(const {WidgetState.selected}),
        if (day.isChosen) WidgetState.selected,
        if (!day.enabled) WidgetState.disabled,
      },
    );
    final isWeek = day.unit == RawCalendarUnit.week;
    final text = MediaQuery.textScalerOf(context).scale(t.amount.fontSize!);
    // As high as a day, and a month a little higher.
    final mark = math.max(36.0, text * 1.5 + 6) + (isWeek ? 0 : 4);
    final row = math.max(
      (so.tapTargetSize ?? RawTapTargets.of(context).sizeOn()).height,
      mark + 4,
    );
    final face = so.dress(
      LedgerSurfaceStyle(
        foregroundColor: inkOf(t, day),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(mark / 2),
          color: day.isChosen ? t.surfaceInverse : null,
          border: isRinged && !day.isChosen
              ? Border.all(color: t.textPrimary, width: ring)
              : null,
        ),
      ),
    );
    final days = child;
    final surface = LedgerStateSurface(
      states: states,
      borderRadius:
          face.decoration.borderRadius ?? BorderRadius.circular(mark / 2),
      child: Container(
        height: mark,
        alignment: Alignment.center,
        decoration: face.decoration,
        child: days == null
            ? FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  day.label,
                  maxLines: 1,
                  style: so.textStyleIn(t.amount, face.foregroundColor),
                ),
              )
            : null,
      ),
    );
    return SizedBox(
      height: isWeek ? row : row + 4,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // A chosen week is as wide as its background.
          if (!isWeek || !day.isChosen) LedgerSpanBand(day: day, height: mark),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: surface,
          ),
          ?days,
        ],
      ),
    );
  }
}

/// The number of a day where whole weeks are chosen. Today has a line round it.
class LedgerWeekDay extends StatelessWidget {
  /// The number of [day].
  const LedgerWeekDay({super.key, required this.day, this.isRinged = false});

  /// The day.
  final RawCalendarDayDetails day;

  /// Whether the line for today is round it.
  final bool isRinged;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final ink = LedgerPeriodMark.inkOf(t, day);
    return LayoutBuilder(
      builder: (context, box) => Center(
        heightFactor: 1,
        child: Container(
          width: LedgerChromeMetrics.calendarDayDiameter(
            box.maxWidth,
            MediaQuery.textScalerOf(context).scale(t.amount.fontSize!),
          ),
          height: LedgerChromeMetrics.calendarDayDiameter(
            box.maxWidth,
            MediaQuery.textScalerOf(context).scale(t.amount.fontSize!),
          ),
          alignment: Alignment.center,
          decoration: isRinged
              ? BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: ink, width: LedgerPeriodMark.ring),
                )
              : null,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              day.label,
              maxLines: 1,
              style: t.amount.colored(
                day.inMonth || day.isChosen || !day.enabled
                    ? ink
                    : t.textTertiary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
