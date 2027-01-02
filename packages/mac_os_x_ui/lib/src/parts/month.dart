import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../paint/gels.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The month that a [MacOsXMonth] shows, and what is chosen in it.
class MacOsXMonthController extends RawCalendarController {
  /// A month with [selectedDate] or [selectedRange].
  MacOsXMonthController({
    DateTime? firstDate,
    DateTime? lastDate,
    super.mode,
    super.selectedDate,
    super.selectedRange,
    super.selectable,
    super.currentDate,
  }) : super(
         firstDate: firstDate ?? DateTime(1900),
         lastDate: lastDate ?? DateTime(2199, 12, 31),
       );

  /// The month [years] away, or the last one there is on the way; null if that
  /// is in the same year.
  DateTime? yearAway(int years) {
    var there = DateTime(month.year + years, month.month);
    final first = DateTime(firstDate.year, firstDate.month);
    final last = DateTime(lastDate.year, lastDate.month);
    if (there.isBefore(first)) there = first;
    if (there.isAfter(last)) there = last;
    return there.year == month.year ? null : there;
  }

  /// Shows [there], a month with days to choose.
  void show(DateTime there) =>
      turn(12 * (there.year - month.year) + there.month - month.month);

  // Always six weeks, so that its height stays.
  @override
  List<List<DateTime>> weeksOf(DateTime month, int firstWeekday) {
    final before =
        (DateTime(month.year, month.month).weekday - firstWeekday) % 7;
    return [
      for (var week = 0; week < 6; week++)
        [
          for (var day = 0; day < 7; day++)
            DateTime(month.year, month.month, 1 - before + 7 * week + day),
        ],
    ];
  }
}

/// A month with its name and the letters of the weekdays. With a mouse it has the
/// size that its text needs; with a finger it fills the width up to 420.
class MacOsXMonth extends StatelessWidget {
  /// Shows what [controller] has.
  const MacOsXMonth({
    super.key,
    required this.controller,
    required this.onPicked,
    this.autofocus = false,
    this.style,
  });

  /// What it shows.
  final MacOsXMonthController controller;

  /// Called with a day that was pressed, or chosen with Enter.
  final ValueChanged<DateTime> onPicked;

  /// Whether it gets the focus when it appears.
  final bool autofocus;

  /// Its style, over [MacOsXThemeData.calendarStyle].
  final MacOsXStyle? style;

  static const MacOsXShadow _cardShadow = MacOsXShadow([
    (alpha: .28, down: 2, soft: 4, radius: 0),
  ]);
  static const MacOsXShadow _gridShadow = MacOsXShadow([
    (alpha: .42, down: 1.5, soft: 1, radius: 0),
  ]);

  @override
  Widget build(BuildContext context) => MacOsXTheme.isTouched(context)
      ? LayoutBuilder(
          builder: (context, room) =>
              _touched(context, math.min(room.maxWidth, 420).floorToDouble()),
        )
      : _pointed(context);

  Widget _calendar(
    BuildContext context, {
    required double head,
    required double row,
    required TextStyle letters,
    required Color ink,
    required Widget Function(RawCalendarHeaderDetails header) title,
  }) {
    final layers = [style, MacOsXTheme.of(context).calendarStyle];
    return RawCalendarDatePicker(
      controller: controller,
      autofocus: autofocus,
      showOutsideDays: false,
      mouseCursor: macOsXCursor(layers),
      onChanged: onPicked,
      headerBuilder: (context, header) => title(header),
      weekdayBuilder: (context, weekday, _) => SizedBox(
        height: head,
        child: Center(
          child: macOsXLabel(
            Text(
              RawWidgetsLocalizations.of(context).formatNarrowWeekday(weekday),
            ),
            style: letters,
            color: ink,
          ),
        ),
      ),
      dayBuilder: (context, day, states) =>
          _DayFace(day: day, height: row, states: states, layers: layers),
    );
  }

  // As a card, with the name of the month in its head.
  Widget _touched(BuildContext context, double width) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final words = theme.textTheme.heading.copyWith(shadows: macOsXCut(c));
    final title = math.max(39.0, macOsXLineOf(context, words) + 12);
    final letters = theme.textTheme.caption.copyWith(
      fontWeight: FontWeight.w700,
    );
    final head = macOsXLineOf(context, letters) + 13;
    final row = math.max(
      40.0,
      macOsXLineOf(context, theme.textTheme.body) + 12,
    );
    return MacOsXPaint(
      painter: (canvas) {
        final Size(:width, :height) = canvas.size;
        final line = canvas.either(
          const Color(0xFF9A9A9A),
          const Color(0xFF0B0C0E),
        );
        canvas
          ..shadow(0, 0, width, height, _cardShadow)
          ..rect(0, 0, width, height, line)
          ..rect(1, 1, width - 2, height - 2, c.field)
          ..shade(1, 1, width - 2, title - 1, MacOsXGels.head)
          ..rect(1, title, width - 2, 1, line);
      },
      child: Container(
        width: width,
        // Some months have fewer weeks.
        height: title + 1 + head + 6 * row + 8,
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(left: 11, right: 11),
          child: _calendar(
            context,
            head: head,
            row: row,
            letters: letters,
            ink: c.secondaryText,
            title: (header) => SizedBox(
              height: title + 1,
              child: Row(
                children: [
                  _Turn(
                    label: header.previousLabel,
                    onPressed: header.turnBack,
                  ),
                  Expanded(
                    child: Semantics(
                      container: true,
                      header: true,
                      child: macOsXLabel(
                        Text(header.label),
                        style: words,
                        color: c.text,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  _Turn(
                    label: header.nextLabel,
                    onPressed: header.turnForward,
                    isNext: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // The name of the month and the year over the days, each with two buttons.
  Widget _pointed(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final scale = macOsXScaleOf(context, theme.textTheme.body);
    final width = 7 * 17 * scale + 2;
    final top = 56 * scale, head = 16 * scale, row = 14 * scale;
    return MacOsXPaint(
      painter: (canvas) {
        final height = canvas.size.height - top;
        final line = canvas.either(
          const Color(0xFFADADAD),
          const Color(0xFF0B0C0E),
        );
        canvas
          ..shadow(0, top, width, height, _gridShadow)
          ..rect(0, top, width, height, c.field)
          ..rect(0, top, width, 1, line)
          ..shade(0, top + 1, width, head - 1, MacOsXGels.head)
          ..rect(0, top + head, width, 1, line);
        for (var week = 1; week < 6; week++) {
          canvas.rect(
            0,
            top + head + week * row,
            width,
            1,
            canvas.either(const Color(0xFFE7E7E7), const Color(0xFF34363B)),
          );
        }
      },
      child: Container(
        width: width,
        height: top + head + 6 * row + 3,
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(left: 1, right: 1),
          child: _calendar(
            context,
            head: head + 1,
            row: row,
            letters: theme.textTheme.caption,
            ink: c.text,
            title: (header) => SizedBox(
              height: top,
              child: Column(
                children: [
                  _titleRow(context, scale, header),
                  _titleRow(context, scale, null),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // The month, for which there is [header], or the year.
  Widget _titleRow(
    BuildContext context,
    double scale,
    RawCalendarHeaderDetails? header,
  ) {
    final theme = MacOsXTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final year = words.formatYear(controller.month);
    // Some languages write the year first.
    final month = words
        .formatMonthYear(controller.month)
        .replaceFirst(year, '')
        .trim();
    final isMonth = header != null;
    final text = isMonth ? month : year;
    VoidCallback? turn(int way) {
      if (header != null) return way < 0 ? header.turnBack : header.turnForward;
      final there = controller.yearAway(way);
      return there == null ? null : () => controller.show(there);
    }

    String yearAt(int years) =>
        words.formatYear(DateTime(controller.month.year + years));
    return SizedBox(
      height: 21 * scale,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SmallTurn(
            label: isMonth ? words.previousMonthTooltip : yearAt(-1),
            scale: scale,
            onPressed: turn(-1),
          ),
          Expanded(
            child: macOsXLabel(
              Text(text),
              style: macOsXFitting(
                context,
                text,
                theme.textTheme.body,
                85 * scale,
              ),
              color: theme.colors.text,
              textAlign: TextAlign.center,
            ),
          ),
          _SmallTurn(
            label: isMonth ? words.nextMonthTooltip : yearAt(1),
            scale: scale,
            isNext: true,
            onPressed: turn(1),
          ),
        ],
      ),
    );
  }
}

// A triangle in the head of the month, for a finger.
class _Turn extends StatelessWidget {
  const _Turn({
    required this.label,
    required this.onPressed,
    this.isNext = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final c = MacOsXTheme.of(context).colors;
    return RawButton(
      semanticLabel: label,
      onPressed: onPressed,
      builder: (context, states, _) => MacOsXPaint(
        painter: (canvas) {
          final Size(:width, :height) = canvas.size;
          final x = isNext ? width - 11 : 11.0, y = height / 2;
          final ink = macOsXInk(
            states.contains(WidgetState.pressed) ? c.disclosurePressed : c.text,
            disabled: states.contains(WidgetState.disabled),
          );
          canvas.fill(
            macOsXTriangleSideways(
              isNext ? x + 4.5 : x - 4.5,
              y,
              isNext ? -9 : 9,
              12,
            ),
            ink,
          );
          if (states.contains(WidgetState.focused)) {
            canvas.ring(
              isNext ? width - 24 : 0,
              4,
              24,
              height - 8,
              MacOsXRing(c.focus, radius: 4),
            );
          }
        },
        child: const SizedBox(width: 44, height: double.infinity),
      ),
    );
  }
}

// One of the two little buttons beside the month or the year.
class _SmallTurn extends StatelessWidget {
  const _SmallTurn({
    required this.label,
    required this.scale,
    required this.onPressed,
    this.isNext = false,
  });

  final String label;
  final double scale;
  final VoidCallback? onPressed;
  final bool isNext;

  static const List<Color> _colors = [
    Color(0xFFFFFFFF),
    Color(0xFFEFEFEF),
    Color(0xFFDEDEDE),
    Color(0xFFDEDEDE),
    Color(0xFFE7E7E7),
    Color(0xFFEFEFEF),
    Color(0xFFFFFFFF),
  ];
  static const List<Color> _dark = [
    Color(0xFF55575D),
    Color(0xFF4B4D53),
    Color(0xFF3D3F44),
    Color(0xFF3D3F44),
    Color(0xFF44464C),
    Color(0xFF4B4D53),
    Color(0xFF55575D),
  ];

  @override
  Widget build(BuildContext context) {
    final c = MacOsXTheme.of(context).colors;
    return RawButton(
      semanticLabel: label,
      onPressed: onPressed,
      builder: (context, states, _) => MacOsXPaint(
        painter: (canvas) {
          final Size(:width, :height) = canvas.size;
          final opacity = states.contains(WidgetState.disabled) ? .5 : 1.0;
          canvas
            ..rect(
              0,
              0,
              width,
              height,
              canvas
                  .either(const Color(0xFF848484), const Color(0xFF0B0C0E))
                  .withValues(alpha: opacity),
            )
            ..blend(
              1,
              1,
              width - 2,
              height - 2,
              canvas.isDark ? _dark : _colors,
            );
          if (states.contains(WidgetState.pressed)) {
            canvas.rect(1, 1, width - 2, height - 2, const Color(0x40000000));
          }
          canvas.fill(
            macOsXTriangleSideways(
              (isNext ? 10 : 5) * scale,
              7.5 * scale,
              (isNext ? -4.4 : 4.4) * scale,
              8 * scale,
            ),
            c.text.withValues(alpha: c.text.a * .8 * opacity),
          );
          if (states.contains(WidgetState.focused)) {
            canvas.ring(
              0,
              0,
              width,
              height,
              MacOsXRing(c.focus, radius: 1, scale: scale),
            );
          }
        },
        child: SizedBox.square(dimension: 15 * scale),
      ),
    );
  }
}

class _DayFace extends StatelessWidget {
  const _DayFace({
    required this.day,
    required this.height,
    required this.states,
    required this.layers,
  });

  final RawCalendarDayDetails day;
  final double height;
  final Set<WidgetState> states;
  final List<MacOsXStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final touched = MacOsXTheme.isTouched(context);
    final isStart = day.isRangeStart;
    final isEnd = day.isRangeEnd || day.isPreviewEnd;
    final chosen = day.selected || day.isPreviewEnd;
    final inRange = day.inRange || day.inPreview;
    final look = RawStyleOf(layers, {
      ...states.difference({WidgetState.selected}),
      if (chosen) WidgetState.selected,
    });
    final ink =
        look.foregroundColor ??
        (day.isToday && !touched && !chosen ? c.error : c.text);
    final isBold = chosen && (touched || inRange) || day.isToday && !touched;
    return MacOsXPaint(
      painter: (canvas) {
        final Size(:width, :height) = canvas.size;
        final band = canvas.either(
          const Color(0xFFC6DEFF),
          const Color(0xFF2A4170),
        );
        final scale = touched ? 1.5 : 1.0;
        if (!touched) {
          // The line between two weeks stays.
          final high = height - height / 14;
          if (chosen || inRange) canvas.rect(0, 0, width, high, band);
          if (chosen && inRange) {
            canvas.rect(0, 0, width, high, c.selection);
          }
          if (states.contains(WidgetState.pressed)) {
            canvas.rect(0, 0, width, high, const Color(0x26000000));
          }
        } else {
          final high = math.max(31.0, height - 6), y = (height - high) / 2;
          if (inRange && !(isStart && isEnd)) {
            final from = isStart ? width / 2 : 0.0;
            canvas.rect(
              from,
              y,
              (isEnd ? width / 2 : width) - from,
              high,
              band,
            );
          }
          if (chosen) {
            final wide = math.min(width - 3, 54.0);
            canvas.gel(
              (width - wide) / 2,
              y,
              wide,
              high,
              MacOsXGelLook(
                states.contains(WidgetState.pressed)
                    ? MacOsXGels.boxOnPressed
                    : MacOsXGels.boxOn,
                scale: high / 14,
              ),
            );
          } else if (states.contains(WidgetState.pressed)) {
            canvas.canvas.drawCircle(
              canvas.size.center(Offset.zero),
              high / 2,
              Paint()..color = c.text.withValues(alpha: .14),
            );
          }
          if (day.isToday) {
            canvas.canvas.drawCircle(
              canvas.size.center(Offset.zero),
              high / 2 - 1,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2
                ..color = c.error,
            );
          }
        }
        if (states.contains(WidgetState.focused)) {
          canvas.ring(
            1,
            touched ? 3 : 0,
            width - 2,
            height - (touched ? 6 : 1),
            MacOsXRing(c.focus, radius: touched ? 7 : 1, scale: scale),
          );
        }
      },
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: ExcludeSemantics(
          child: Center(
            child: macOsXLabel(
              Text(day.label),
              style: (touched ? theme.textTheme.body : theme.textTheme.caption)
                  .copyWith(fontWeight: isBold ? FontWeight.w700 : null)
                  .merge(look.textStyle),
              color: macOsXInk(ink, disabled: !day.enabled),
            ),
          ),
        ),
      ),
    );
  }
}
