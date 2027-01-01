import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../parts/cap.dart';
import '../../parts/error_field.dart';
import '../../chrome_metrics.dart';
import '../../glyphs.dart';
import '../../localizations.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/picker_sides.dart';
import '../../parts/panel.dart' show frostedRingFor;
import '../../parts/styled.dart';
import '../../parts/today_ring.dart';
import '../../theme.dart';
import '../icon-button/round_button.dart';
import '../../parts/measure.dart';
import '../../parts/field_words.dart';
import '../../parts/well.dart';
import '../button/button.dart';
import '../calendar/calendar.dart'
    show
        FrostedDateRangePicker,
        FrostedMonthName,
        FrostedMonths,
        frostedNamedRangesRoom,
        frostedRangeHeight;
import '../forms/forms.dart';
import '../pressable/pressable.dart';
import '../raise/raise.dart';
import '../controls/controls.dart';

import 'package:ui_core/ui_core.dart';

import '../../parts/act_row.dart';
import '../../parts/ink_on.dart';
import '../../parts/shared_words.dart';
import '../../parts/solid.dart';
import '../../parts/words.dart';

export 'package:ui_core/ui_core.dart' show RawTimeOfDay, RawTimeRange;

// ---------------------------------------------------------------------------
// Time of day
// ---------------------------------------------------------------------------

/// A time of day, without a dependency on Material.
///
/// ```dart
/// const FrostedTime(hour: 9, minute: 30)
/// ```
@immutable
class FrostedTime {
  /// A time with an [hour] from 0 to 23 and a [minute] from 0 to 59.
  const FrostedTime({required this.hour, required this.minute})
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  /// The time of [value].
  factory FrostedTime.fromDateTime(DateTime value) =>
      FrostedTime(hour: value.hour, minute: value.minute);

  /// The current time.
  factory FrostedTime.now() => FrostedTime.fromDateTime(DateTime.now());

  /// The hour, from 0 to 23.
  final int hour;

  /// The minute, from 0 to 59.
  final int minute;

  /// A copy with another [hour] or [minute].
  FrostedTime copyWith({int? hour, int? minute}) =>
      FrostedTime(hour: hour ?? this.hour, minute: minute ?? this.minute);

  /// The time as text: 9:30 AM, or 09:30 where the platform or the language
  /// uses 24 hours.
  String format(BuildContext context) =>
      FrostedSharedLocalizations.of(context)
          .time(hour, minute, use24: _use24(context));

  @override
  bool operator ==(Object other) =>
      other is FrostedTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => 'FrostedTime(${_two(hour)}:${_two(minute)})';
}

String _two(int n) => n.toString().padLeft(2, '0');

bool _use24(BuildContext context) =>
    MediaQuery.maybeAlwaysUse24HourFormatOf(context) ??
    FrostedLocalizations.of(context).alwaysUse24HourFormat;

// ---------------------------------------------------------------------------
// Wheel
// ---------------------------------------------------------------------------

// The wheel's row and the rows it shows.
const double _wheelRow = 40;
const int _wheelRows = 5;

/// A wheel to select one of several [options], which turns by a drag, the mouse
/// wheel or the arrow keys, as Cupertino's picker.
///
/// Page Up, Page Down, Home, End and typed letters turn it too. Disabled
/// options are passed over. A screen reader reads a value that can be changed,
/// named [semanticLabel].
///
/// ```dart
/// FrostedWheelPicker<int>(semanticLabel: 'Guests', options: [for (var n = 1; n <= 12; n++) FrostedSelectOption(n, Text('$n'))], value: guests, onChanged: (v) => setState(() => guests = v))
/// ```
class FrostedWheelPicker<T> extends StatelessWidget {
  /// A wheel with [options], of which [value] is selected.
  const FrostedWheelPicker({
    required this.options,
    required this.value,
    required this.semanticLabel,
    this.onChanged,
    this.looping = false,
    this.width,
    this.style,
    super.key,
  });

  /// The options.
  final List<FrostedSelectOption<T>> options;

  /// The selected value.
  final T value;

  /// Its name for a screen reader.
  final String semanticLabel;

  /// Called with the value at which the wheel stops; null disables it.
  final ValueChanged<T>? onChanged;

  /// Whether the first option follows the last.
  final bool looping;

  /// Its width; null uses the whole width.
  final double? width;

  /// Its style, over [FrostedComponentThemes.wheelPicker], for the surface
  /// round it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.wheelPicker],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    return SizedBox(
      width: width,
      height: _wheelRow * _wheelRows,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _WheelBand(t: t),
          _wheels(
            context,
            live: onChanged != null,
            columns: [
              RawPickerColumn(
                itemCount: options.length,
                itemLabel: (i) => frostedPlainText(options[i].label) ?? '',
                semanticLabel: semanticLabel,
                isItemEnabled: (i) => options[i].enabled,
                looping: looping,
              ),
            ],
            selection: [_indexOf(value)],
            onChanged: (picked) {
              final option = options[picked.first];
              if (option.enabled && option.value != value) {
                onChanged?.call(option.value);
              }
            },
          ),
        ],
      ),
    );
  }

  int _indexOf(T value) {
    final i = options.indexWhere((o) => o.value == value);
    return i < 0 ? 0 : i;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<FrostedSelectOption<T>>('options', options))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(FlagProperty('looping', value: looping, ifTrue: 'looping'))
      ..add(DoubleProperty('width', width, defaultValue: null));
  }
}

/// The band behind the selected row of a wheel.
class _WheelBand extends StatelessWidget {
  const _WheelBand({required this.t, this.style, this.error = false});

  final FrostedThemeData t;

  /// The style of the time picker, over that of the theme.
  final FrostedStyle? style;

  /// Whether the time has an error, which makes the band red.
  final bool error;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: SizedBox(
      height: _wheelRow,
      width: double.infinity,
      child: Builder(
        builder: (context) {
          // The time picker's theme style dresses the band the chosen row
          // stands in: its fill, edge or side and shape.
          final s = FrostedStyleLayers(
            style,
            t.components.timePicker,
            const <WidgetState>{},
            t,
          );
          final cut = s.given(
            FrostedCorners.small,
            own: t.corner(RawCorner.medium, FrostedCorners.r12),
          );
          final (edge, edges) = s.edgeOf(t.glass.edge, FrostedStrokes.regular);
          return FrostedGlass(
            material: FrostedMaterial.paint,
            radius: BorderRadius.circular(
              FrostedStyleLayers.radiusOf(
                cut,
                _wheelRow,
                t.corner(RawCorner.medium, FrostedCorners.r12),
              ),
            ),
            shape: cut,
            color: s.fill ?? frostedWash(context, t.glass.fillHigh),
            edge: edge,
            edges: edges,
            sheen: t.glass.rim,
            overlayColor: error ? t.colorScheme.overTint : null,
            shadows: s.lift(const <BoxShadow>[]),
          );
        },
      ),
    ),
  );
}

/// The wheels of a picker, with [columns] and the selected row of each in
/// [selection]. [align] aligns the rows of a column, or else they are in the
/// middle, and [layout] places the columns, or else they have the same width.
/// When it isn't [live] it is disabled.
// A wheel row's figures: the body size on half the row's line.
TextStyle _wheelStyle(FrostedThemeData t) =>
    t.textTheme.bodyLarge.line(_wheelRow / 2);

// The room each side of a wheel row's figures.
const double _wheelInset = FrostedSpacing.s12;

// The width a wheel needs for the widest of [labels], set as the chosen row
// sets them (the heavier weight), at the reader's text size.
double _wheelWidth(
  BuildContext context,
  Iterable<String> labels, {
  TextStyle? textStyle,
  double room = 2 * _wheelInset,
}) {
  final style = _wheelStyle(context.frostedTheme).merge(textStyle).semibold;
  final scaler = MediaQuery.textScalerOf(context);
  var widest = 0.0;
  for (final label in labels) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    widest = math.max(widest, painter.width);
    painter.dispose();
  }
  return widest.ceilToDouble() + room;
}

Widget _wheels(
  BuildContext context, {
  required bool live,
  required List<RawPickerColumn> columns,
  required List<int> selection,
  required ValueChanged<List<int>> onChanged,
  Alignment Function(int column)? align,
  Widget Function(BuildContext context, List<Widget> columns)? layout,
  TextStyle? textStyle,
  EdgeInsetsGeometry? padding,
}) {
  final t = context.frostedTheme;
  // The rows off the band stand straight on the page: the page's ink
  // (FrostedPageForeground); the chosen row keeps the band's.
  final page = FrostedTheme.pageOf(context);
  final style = _wheelStyle(t).merge(textStyle);
  return FrostedDim(
    off: !live,
    child: RawPicker(
      columns: (_) => columns,
      selection: selection,
      onChanged: live && columns.every((c) => c.itemCount > 0)
          ? onChanged
          : null,
      itemExtent: _wheelRow,
      visibleItemCount: _wheelRows,
      diameterRatio: 1.6,
      perspective: 0.004,
      squeeze: 1,
      layoutBuilder: layout,
      itemBuilder: (context, row) => Align(
        alignment: align?.call(row.column) ?? Alignment.center,
        child: Padding(
          padding:
              padding ?? const EdgeInsets.symmetric(horizontal: _wheelInset),
          child: FrostedDim(
            off: !row.enabled && live,
            child: RawWholeLetters(
              child: Text(
                row.label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: row.selected
                    ? style.semibold.c(t.colorScheme.textPrimary)
                    : style.c(page.colorScheme.textSecondary),
              ),
            ),
          ),
        ),
      ),
      columnBuilder: (context, column, wheel) => frostedRingFor(
        column.states,
        ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) => const RawLinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0x00000000),
              Color(0xFF000000),
              Color(0xFF000000),
              Color(0x00000000),
            ],
            stops: [0, 0.3, 0.7, 1],
          ).createShader(bounds),
          child: wheel,
        ),
        radius: t.corner(RawCorner.medium, FrostedCorners.r12),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Time picker
// ---------------------------------------------------------------------------

/// Wheels to select a time: the hour, the minute, and AM or PM where the time
/// has 12 hours.
///
/// The arrow keys turn the wheel that has the focus, and a screen reader reads
/// each as a value that can be changed. [showFrostedTimePicker] shows them in a
/// dialog.
///
/// ```dart
/// FrostedTimePicker(value: alarm, onChanged: (v) => setState(() => alarm = v))
/// ```
class FrostedTimePicker extends StatelessWidget {
  /// Wheels with a [value], or midnight without one.
  const FrostedTimePicker({
    this.value,
    this.onChanged,
    this.minuteInterval = 1,
    this.style,
    this.errorText,
    super.key,
  }) : assert(minuteInterval > 0 && 60 % minuteInterval == 0);

  /// The time.
  final FrostedTime? value;

  /// Called with the time when a wheel stops; null disables it.
  final ValueChanged<FrostedTime>? onChanged;

  /// The steps of the minutes: 5 shows 00, 05, 10.
  final int minuteInterval;

  /// The error message below it; null for none. A FrostedFormField with an
  /// error marks it too.
  final String? errorText;

  /// Its style, over [FrostedComponentThemes.timePicker], for the band behind
  /// the selected row.
  ///
  /// Doesn't use `foregroundColor`, `iconColor` and `iconSize`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => frostedErrorField(
    errorText: errorText,
    enabled: onChanged != null,
    builder: (context, _) {
      final picker = _picker(context);
      return FrostedPickerSides.maybeOf(context)?.lay(context, days: picker) ??
          picker;
    },
  );

  Widget _picker(BuildContext context) {
    final t = context.frostedTheme;
    final s = FrostedStyleLayers(
      style,
      t.components.timePicker,
      const <WidgetState>{},
      t,
    );
    return Align(
      // The block stands at the line's start in the page's own direction
      // (inside the island it stood at the left of a right-to-left page); its
      // wheels read left to right, as figures do in any language.
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: ConstrainedBox(
        // A style's size in place of 360 wide at most.
        constraints: s.sizeConstraints ?? const BoxConstraints(maxWidth: 360),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(builder: _ltrBuild),
        ),
      ),
    );
  }

  Widget _ltrBuild(BuildContext context) {
    final t = context.frostedTheme;
    final words = FrostedLocalizations.of(context);
    final now = value ?? const FrostedTime(hour: 0, minute: 0);
    final h24 = _use24(context);
    final change = onChanged;
    final minute = now.minute - now.minute % minuteInterval;
    void set(FrostedTime next) => change?.call(next);
    // The style's words and room for the wheels' figures.
    final s = FrostedStyleLayers(
      style,
      t.components.timePicker,
      const <WidgetState>{},
      t,
    );
    final textStyle = s.textStyle;
    final padding = s.paddingIn(TextDirection.ltr);
    final room = padding?.horizontal ?? 2 * _wheelInset;

    // The hour's row i: 1 to 12 on the 12-hour clock (12 first is midnight
    // and noon), 00 to 23 on the 24-hour one.
    final hourIndex = h24 ? now.hour : (now.hour % 12 + 11) % 12;
    // Frosted's own words where an app gives them; left at English, the
    // shared ones ui_core speaks in the reader's language.
    final shared = RawWidgetsLocalizations.of(context);
    const english = FrostedLocalizationsEn();
    String say(String own, String plain, String theirs) =>
        own == plain ? theirs : own;
    final hourName = say(words.hour, english.hour, shared.timePickerHourLabel);
    final minuteName = say(
      words.minute,
      english.minute,
      shared.timePickerMinuteLabel,
    );
    final am = say(words.am, english.am, shared.anteMeridiemAbbreviation);
    final pm = say(words.pm, english.pm, shared.postMeridiemAbbreviation);
    final halves = [am, pm];
    // In the reader's digits (Arabic's ٠٩ and ٣٠), as Material's time
    // picker writes formatHour and formatMinute.
    String hourLabel(int i) => h24
        ? shared.formatHour(
            RawTimeOfDay(hour: i, minute: 0),
            alwaysUse24HourFormat: true,
          )
        : shared.formatDecimal(i + 1);
    String minuteLabel(int i) =>
        shared.formatMinute(RawTimeOfDay(hour: 0, minute: i * minuteInterval));
    final wheels = _wheels(
      context,
      live: change != null,
      textStyle: textStyle,
      padding: padding,
      columns: [
        RawPickerColumn(
          itemCount: h24 ? 24 : 12,
          itemLabel: hourLabel,
          semanticLabel: hourName,
          looping: true,
        ),
        RawPickerColumn(
          itemCount: 60 ~/ minuteInterval,
          itemLabel: minuteLabel,
          semanticLabel: minuteName,
          looping: true,
        ),
        if (!h24)
          RawPickerColumn(
            itemCount: 2,
            itemLabel: (i) => halves[i],
            // ui_core's pair is named by ui_core's word for the column; an
            // app's own pair by itself.
            semanticLabel:
                am == shared.anteMeridiemAbbreviation &&
                    pm == shared.postMeridiemAbbreviation
                ? shared.timeFieldDayPeriodLabel
                : '$am / $pm',
          ),
      ],
      selection: [
        hourIndex,
        minute ~/ minuteInterval,
        if (!h24) now.hour >= 12 ? 1 : 0,
      ],
      onChanged: (picked) {
        final pm = h24 ? false : picked[2] == 1;
        final hour = h24 ? picked[0] : (picked[0] + 1) % 12 + (pm ? 12 : 0);
        final next = FrostedTime(
          hour: hour,
          minute: picked[1] * minuteInterval,
        );
        if (next != now) set(next);
      },
      // The hour's figures end at the colon and the minute's start after it.
      align: (column) => switch (column) {
        0 => Alignment.centerRight,
        1 => Alignment.centerLeft,
        _ => Alignment.center,
      },
      layout: (context, columns) {
        final colon = SizedBox(
          width: FrostedSpacing.s8,
          child: Center(
            child: ExcludeSemantics(
              child: Text(
                ':',
                style: t.textTheme.bodyLarge.semibold.c(
                  t.colorScheme.textPrimary,
                ),
              ),
            ),
          ),
        );
        // The 24-hour clock's two wheels share the band, the colon at its
        // centre.
        if (columns.length < 3) {
          return Row(
            children: [
              Expanded(child: columns[0]),
              colon,
              Expanded(child: columns[1]),
            ],
          );
        }
        // On the 12-hour clock each wheel is as wide as its widest figure
        // or word and the three stand together at the band's centre (three
        // equal thirds put the colon a third of the way in and the time
        // off the centre). In a band too narrow for them they share it by
        // their widths.
        Widget wheel(Widget column, double width) => Flexible(
          flex: width.round(),
          child: SizedBox(width: width, child: column),
        );
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            wheel(
              columns[0],
              _wheelWidth(
                context,
                [for (var i = 0; i < 12; i++) hourLabel(i)],
                textStyle: textStyle,
                room: room,
              ),
            ),
            colon,
            wheel(
              columns[1],
              _wheelWidth(
                context,
                [for (var i = 0; i < 60 ~/ minuteInterval; i++) minuteLabel(i)],
                textStyle: textStyle,
                room: room,
              ),
            ),
            wheel(
              columns[2],
              _wheelWidth(context, halves, textStyle: textStyle, room: room),
            ),
          ],
        );
      },
    );
    // At most 360 wide, at the start of a wider field: the hour, the minute
    // and the half of the day stay together on one short band.
    final picker = SizedBox(
      height: _wheelRow * _wheelRows,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _WheelBand(
            t: t,
            style: style,
            error: RawInputDecorator.isErrorOf(context),
          ),
          wheels,
        ],
      ),
    );
    return picker;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FrostedTime>('value', value, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<FrostedTime>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(IntProperty('minuteInterval', minuteInterval, defaultValue: 1));
  }
}

/// Shows a [FrostedTimePicker] in a dialog, as `showTimePicker` does, and
/// completes with the time, or null when it is cancelled. It starts with
/// [initialTime], or else with the current time.
///
/// ```dart
/// final time = await showFrostedTimePicker(context, initialTime: alarm);
/// ```
Future<FrostedTime?> showFrostedTimePicker(
  BuildContext context, {
  FrostedTime? initialTime,
  int minuteInterval = 1,
  String? title,
}) {
  var chosen = initialTime ?? FrostedTime.now();
  chosen = chosen.copyWith(
    minute: chosen.minute - chosen.minute % minuteInterval,
  );
  return _raisePicker<FrostedTime>(
    context,
    height: _wheelsHeight,
    builder: (dialogContext) => _PickerCard(
      height: _wheelsHeight,
      title: title ?? FrostedSharedLocalizations.of(dialogContext).selectTime,
      onDone: () => Navigator.of(dialogContext).pop(chosen),
      child: StatefulBuilder(
        builder: (context, setState) => FrostedTimePicker(
          value: chosen,
          minuteInterval: minuteInterval,
          onChanged: (v) => setState(() => chosen = v),
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Date picker
// ---------------------------------------------------------------------------

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime _monthOf(DateTime d) => DateTime(d.year, d.month);

/// The month with which a picker opens: that of [d], or the nearest one with
/// days between [first] and [last].
DateTime _openingMonth(DateTime d, DateTime? first, DateTime? last) {
  final month = _monthOf(d);
  if (last != null && month.isAfter(_monthOf(last))) return _monthOf(last);
  if (first != null && month.isBefore(_monthOf(first))) return _monthOf(first);
  return month;
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// A calendar with one month to select a day, as Material's
/// `CalendarDatePicker`.
///
/// The selected day has a dark background, and today a ring. Days outside
/// [firstDate] and [lastDate] can't be selected. A screen reader reads the
/// whole date of a day. With [unit] it is for a whole week, month, quarter or
/// year. [showFrostedDatePicker] shows it in a dialog.
///
/// ```dart
/// FrostedDatePicker(value: due, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (d) => setState(() => due = d))
/// ```
class FrostedDatePicker extends StatefulWidget {
  /// A calendar with [value] selected.
  const FrostedDatePicker({
    this.value,
    this.onChanged,
    this.firstDate,
    this.lastDate,
    this.unit = RawCalendarUnit.day,
    this.currentDate,
    this.firstWeekday,
    this.showWeekNumbers,
    this.onDisplayedMonthChanged,
    this.style,
    this.errorText,
    super.key,
  });

  /// The selected day.
  final DateTime? value;

  /// Called with the pressed day, or with the first day of the pressed week,
  /// month, quarter or year; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// The first day that can be selected; null for no limit.
  final DateTime? firstDate;

  /// The last day that can be selected; null for no limit.
  final DateTime? lastDate;

  /// What is selected: a day, or a whole week, month, quarter or year.
  final RawCalendarUnit unit;

  /// Today; null uses the clock.
  final DateTime? currentDate;

  /// The first day of a week, from [DateTime.monday] to [DateTime.sunday]; null
  /// uses that of the reader's language.
  final int? firstWeekday;

  /// Whether the number of each week is beside it. Null shows them where weeks are
  /// selected.
  final bool? showWeekNumbers;

  /// Called with the first day of the month when another month is shown.
  final ValueChanged<DateTime>? onDisplayedMonthChanged;

  /// The error message below it; null for none. A FrostedFormField with an
  /// error marks it too.
  final String? errorText;

  /// Its style, over [FrostedComponentThemes.datePicker], for the days, also in
  /// the state `selected`, and for the size of the arrows.
  ///
  /// Doesn't use `iconColor` and `padding`. Also uses `overlayColor`. Weeks,
  /// months, quarters and years keep their own look, and so do days beside the
  /// numbers of their weeks.
  final FrostedStyle? style;

  @override
  State<FrostedDatePicker> createState() => _FrostedDatePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      )
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'firstDate',
          firstDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<DateTime>('lastDate', lastDate, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawCalendarUnit>(
          'unit',
          unit,
          defaultValue: RawCalendarUnit.day,
        ),
      )
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'showWeekNumbers',
          showWeekNumbers,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has(
          'onDisplayedMonthChanged',
          onDisplayedMonthChanged,
        ),
      );
  }
}

// A day row's height and the gap under it at [context]: the touch target
// tall (the floor, 40), never under the source's 44 (its visual row); the
// rows close up by what the target adds, so the days keep their pitch.
({double row, double gap}) _dayRows(BuildContext context) {
  final row = math.max(
    FrostedChromeMetrics.pickerDayRow,
    FrostedBreakpoints.hitTargetOf(context),
  );
  final gap = math.max(
    0.0,
    FrostedSpacing.s4 - (row - FrostedChromeMetrics.pickerDayRow),
  );
  return (row: row, gap: gap);
}

// A line of [style] at the reader's text size.
double _lineOf(BuildContext context, TextStyle style) =>
    MediaQuery.textScalerOf(context).scale(style.fontSize!) *
    (style.height ?? 1.25);

// The weekdays over a month's days, and the gap under them.
double _weekdaysHeight(BuildContext context) =>
    _lineOf(context, context.frostedTheme.textTheme.labelMedium) +
    FrostedSpacing.s4;

// A date picker's height: its head, and the weekdays over six weeks.
({double head, double body}) _monthHeight(BuildContext context) {
  final (:row, :gap) = _dayRows(context);
  return (
    head:
        math.max(36.0, FrostedBreakpoints.hitTargetOf(context)) +
        3 * FrostedSpacing.s4,
    body: _weekdaysHeight(context) + 6 * (row + gap) - gap,
  );
}

// A date picker's height with a time under it.
({double head, double body}) _dateTimeHeight(BuildContext context) {
  final (:head, :body) = _monthHeight(context);
  return (
    head:
        head +
        FrostedSpacing.s16 +
        _lineOf(context, context.frostedTheme.textTheme.labelSmall.line(15.6)) +
        FrostedChromeMetrics.fieldLabelGap +
        frostedFieldHeight(context),
    body: body,
  );
}

// The weeks [month] spans, its first day in the column of its weekday
// counted from [firstDayOfWeek] (1 Monday … 7 Sunday): four to six.
int _weeksIn(DateTime month, int firstDayOfWeek) {
  final days = DateTime(month.year, month.month + 1, 0).day;
  final lead = (month.weekday - firstDayOfWeek) % 7;
  return (lead + days + 6) ~/ 7;
}

// Around a month raised in a picker card: the month builds its own weeks
// only, and the card keeps the six-week room about itself.
class _HugWeeks extends InheritedWidget {
  const _HugWeeks({required super.child});

  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_HugWeeks>() != null;

  @override
  bool updateShouldNotify(_HugWeeks old) => false;
}

class _FrostedDatePickerState extends State<FrostedDatePicker> {
  late DateTime _month = _openingMonth(
    widget.value ?? widget.currentDate ?? DateTime.now(),
    widget.firstDate,
    widget.lastDate,
  );

  // The calendar of weeks, months, quarters or years; also the months and the
  // years that the month's name leads to. Null over the days.
  RawCalendarController? _periods;
  final FocusNode _name = FocusNode(debugLabel: 'The name of the month');

  bool get _hasDays =>
      widget.unit == RawCalendarUnit.day && !(widget.showWeekNumbers ?? false);

  RawCalendarController _make(RawCalendarUnit unit) {
    final today = widget.currentDate ?? DateTime.now();
    return RawCalendarController(
      // Without a limit a hundred years on both sides.
      firstDate: widget.firstDate ?? DateTime(today.year - 100),
      lastDate: widget.lastDate ?? DateTime(today.year + 100, 12, 31),
      unit: unit,
      selectedDate: widget.value,
      initialMonth: _hasDays ? _month : widget.value ?? widget.currentDate,
      currentDate: widget.currentDate,
    );
  }

  void _showPeriods(RawCalendarController? next) {
    final previous = _periods;
    setState(() => _periods = next);
    if (previous != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
    }
  }

  // The month that was selected among the months opens.
  void _open(DateTime month) {
    _showPeriods(null);
    setState(() => _month = month);
    widget.onDisplayedMonthChanged?.call(month);
    // The keyboard goes on from the name.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _name.requestFocus();
    });
  }

  @override
  void initState() {
    super.initState();
    if (!_hasDays) _periods = _make(widget.unit);
  }

  @override
  void didUpdateWidget(FrostedDatePicker old) {
    super.didUpdateWidget(old);
    final v = widget.value;
    if (v != null && v != old.value && _monthOf(v) != _month) {
      _month = _monthOf(v);
    }
    if (old.unit != widget.unit ||
        old.showWeekNumbers != widget.showWeekNumbers ||
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old.currentDate != widget.currentDate) {
      _showPeriods(_hasDays ? null : _make(widget.unit));
    } else if (v != null && v != old.value) {
      if (_hasDays) {
        if (_periods != null) _showPeriods(null);
      } else if (!_periods!.isSelected(v)) {
        _periods!.select(v);
      }
    }
  }

  @override
  void dispose() {
    _periods?.dispose();
    _name.dispose();
    super.dispose();
  }

  bool _allowed(DateTime day) {
    final first = widget.firstDate;
    final last = widget.lastDate;
    if (first != null && day.isBefore(_day(first))) return false;
    if (last != null && day.isAfter(_day(last))) return false;
    return true;
  }

  void _go(int by) {
    setState(() => _month = DateTime(_month.year, _month.month + by));
    widget.onDisplayedMonthChanged?.call(_month);
  }

  @override
  Widget build(BuildContext context) => frostedErrorField(
    errorText: widget.errorText,
    enabled: widget.onChanged != null,
    builder: (context, wrong) =>
        frostedTintBehind(context, shown: wrong, child: _daysOf(context)),
  );

  Widget _daysOf(BuildContext context) {
    // The month stands straight on the page: its words take the page's ink
    // (FrostedPageForeground); the chosen day's word is the button's own.
    final t = FrostedTheme.pageOf(context);
    final today = _day(widget.currentDate ?? DateTime.now());
    final first = widget.firstDate;
    final last = widget.lastDate;
    final canBack = first == null || _month.isAfter(_monthOf(first));
    final canOn = last == null || _month.isBefore(_monthOf(last));
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final lead =
        (_month.weekday -
            (widget.firstWeekday ??
                RawWidgetsLocalizations.of(context).firstDayOfWeek)) %
        7;
    final shared = FrostedSharedLocalizations.of(context);
    final title = shared.monthYear(_month);
    final digits = RawWidgetsLocalizations.of(context);

    // The date picker's theme style dresses the day cells: fill (selected
    // for the chosen day), words, edge (today's ring) or side, overlay and
    // shape, each per state.
    final dayStyle = FrostedStyleLayers(
      widget.style,
      t.components.datePicker,
      const <WidgetState>{},
      t,
    );

    Widget step(RawGlyph glyph, String label, VoidCallback? go) =>
        FrostedPressable(
          onPressed: go,
          semanticLabel: label,
          radius: 18,
          child: SizedBox.square(
            dimension: 36,
            child: FrostedDim(
              off: go == null,
              child: FrostedGlyph(
                glyph,
                size: dayStyle.iconSize ?? FrostedChromeMetrics.pickerGlyph + 2,
                color: t.colorScheme.textPrimary,
              ),
            ),
          ),
        );

    // The arrows stand on the last two columns' centres, over the days they
    // step from, where a column holds an arrow's touch target; in a narrower
    // card they stand side by side at the end, each target whole.
    final target = FrostedBreakpoints.hitTargetOf(context);
    Widget headOf(
      String title, {
      required VoidCallback? zoomOut,
      required String previousLabel,
      required VoidCallback? previous,
      required String nextLabel,
      required VoidCallback? next,
    }) => LayoutBuilder(
      builder: (context, box) {
        final onColumns = box.maxWidth / 7 >= target;
        Widget slot(Widget arrow) =>
            onColumns ? Expanded(child: Center(child: arrow)) : arrow;
        return Row(
          children: [
            Expanded(
              flex: onColumns ? 5 : 1,
              child: Semantics(
                liveRegion: true,
                header: true,
                // On the column's edge, as the field labels above it are; a
                // button's ground reaches past it.
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Transform.translate(
                    offset: Offset(
                      zoomOut == null
                          ? 0
                          : Directionality.of(context) == TextDirection.rtl
                          ? FrostedMonthName.inset
                          : -FrostedMonthName.inset,
                      0,
                    ),
                    child: FrostedMonthName(
                      title,
                      zoomOut: zoomOut,
                      focusNode: _name,
                    ),
                  ),
                ),
              ),
            ),
            slot(step(RawGlyph.chevronStart, previousLabel, previous)),
            slot(step(RawGlyph.chevronEnd, nextLabel, next)),
          ],
        );
      },
    );

    // In a card laid sideways the name stays where it is, beside the days.
    final sides = FrostedPickerSides.maybeOf(context);
    final head = headOf(
      title,
      zoomOut: sides == null && (canBack || canOn)
          ? () => _showPeriods(_make(RawCalendarUnit.month))
          : null,
      previousLabel: digits.previousMonthTooltip,
      previous: canBack ? () => _go(-1) : null,
      nextLabel: digits.nextMonthTooltip,
      next: canOn ? () => _go(1) : null,
    );

    final weekdays = ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Center(
                child: Text(
                  RawWidgetsLocalizations.of(context).formatShortWeekday(
                    ((widget.firstWeekday ??
                                    RawWidgetsLocalizations.of(context)
                                        .firstDayOfWeek) -
                                1 +
                                i) %
                            7 +
                        1,
                  ),
                  style: t.textTheme.labelMedium,
                ),
              ),
            ),
        ],
      ),
    );

    // A day is a round bead unless a style cuts it to its own outline.
    final dayCut = dayStyle.cut(FrostedCorners.full);
    // A day's bead at a style's size, else 38 across.
    const dayLook = Size.square(38);
    final dayBox = dayStyle.sizeConstraints?.constrain(dayLook) ?? dayLook;
    final dayCorner = FrostedStyleLayers.radiusOf(
      dayCut,
      dayBox.shortestSide,
      dayBox.shortestSide / 2,
    );
    Widget cell(int n) {
      final day = DateTime(_month.year, _month.month, n);
      final allowed = _allowed(day);
      final chosen = widget.value != null && _sameDay(widget.value!, day);
      final isToday = _sameDay(today, day);
      final change = widget.onChanged;
      // Today's figure is in the days' ink at their weight, its ring marking
      // it (as Material's today): in the ink it read bolder in dark mode than
      // the chosen day's dark word on its pill.
      final ink = chosen ? t.colorScheme.onButton : t.colorScheme.textSecondary;
      Widget draw(Set<WidgetState> states) {
        final s = dayStyle.at(states);
        final fill = s.fill;
        final side = s.side;
        Widget face = SizedBox.fromSize(
          size: dayBox,
          child: FrostedGlass(
            material: FrostedMaterial.paint,
            radius: BorderRadius.circular(dayCorner),
            shape: dayCut,
            color: fill,
            gradients: chosen && fill == null
                ? [t.colorScheme.buttonFill]
                : const [],
            overlayColor: s.overlay,
            edge: side?.color,
            edges: EdgeInsets.all(side?.width ?? FrostedStrokes.regular),
            sheen: chosen ? t.colorScheme.buttonSheen : null,
            // In a grid choosing is ink in place, not a raised act (law 6):
            // no drop shadow, which smudged the days beside it.
            shadows: s.lift(const []),
            child: Center(
              child: Text(
                // In the reader's digits (Arabic's ٢٠), as its head's year
                // and a calendar's days are.
                digits.formatDecimal(n),
                style: s.resolveTextStyle(() {
                  final figure =
                      (chosen
                              ? t.textTheme.labelLarge.semibold
                              : t.textTheme.labelLarge)
                          .c(ink)
                          .tabular;
                  return chosen ? frostedInkWord(t, figure) : figure;
                }()),
              ),
            ),
          ),
        );
        // Today wears the one mark a calendar's days wear too; a style's
        // edge colours it, a style's side stands in its place.
        if (isToday && side == null) {
          face = FrostedTodayRing(
            chosen: chosen,
            radius: dayCorner,
            shape: dayCut,
            color: s.edge,
            onChosen: s.foreground ?? t.colorScheme.onButton,
            child: face,
          );
        }
        face = FrostedDim(off: !allowed, child: face);
        return Center(child: face);
      }

      // The cell is the target; what a pointer or the keyboard lights is
      // the bead in it, so the ring stands in from the cell's edges to it.
      return LayoutBuilder(
        builder: (context, box) => FrostedPressable(
          onPressed: allowed && change != null ? () => change(day) : null,
          semanticLabel: shared.fullDate(day),
          selected: chosen,
          radius: dayCorner,
          shape: dayCut,
          ringInsets: EdgeInsets.symmetric(
            horizontal: math.max(0, (box.maxWidth - dayBox.width) / 2),
            vertical: math.max(0, (box.maxHeight - dayBox.height) / 2),
          ),
          builder: (context, states, _) => draw(states),
        ),
      );
    }

    var (:row, gap: rowGap) = _dayRows(context);
    // In a card laid sideways six rows share its height, down to the touch
    // target.
    if (sides != null) {
      final week = sides.weekIn(
        context,
        weekdays: _weekdaysHeight(context),
        most: row + rowGap,
      );
      row = math.min(row, week);
      rowGap = week - row;
    }
    final hug = sides == null && _HugWeeks.of(context);
    if (_periods case final periods?) {
      final change = widget.onChanged;
      final shownWeeks = hug
          ? _weeksIn(_month, widget.firstWeekday ?? digits.firstDayOfWeek)
          : 6;
      return FrostedMonths(
        controller: periods,
        firstWeekday: widget.firstWeekday,
        showWeekNumbers: widget.showWeekNumbers,
        autofocus: _hasDays,
        headBuilder: (context, shown) => Padding(
          padding: const EdgeInsets.only(bottom: 3 * FrostedSpacing.s4),
          child: headOf(
            shown.label,
            zoomOut: shown.zoomOut,
            previousLabel: shown.previousLabel,
            previous: shown.previous,
            nextLabel: shown.nextLabel,
            next: shown.next,
          ),
        ),
        // In place of the days they are as high as the days were.
        periodRow: _hasDays
            ? (_weekdaysHeight(context) +
                      shownWeeks * (row + rowGap) -
                      rowGap) /
                  4
            : 56,
        onChanged: _hasDays
            ? (months) => _open(months.selectedDate!)
            : change == null
            ? null
            : (selected) => change(selected.selectedDate!),
      );
    }
    final rows = <Widget>[];
    for (var start = 1 - lead; start <= days; start += 7) {
      rows.add(
        SizedBox(
          height: row,
          child: Row(
            children: [
              for (var n = start; n < start + 7; n++)
                Expanded(child: n < 1 || n > days ? const SizedBox() : cell(n)),
            ],
          ),
        ),
      );
    }
    // Six rows always, so the month keeps its height month to month; in a
    // picker card its own weeks only, growing and shrinking from the top
    // (the card keeps the six-week room, so its head never moves).
    while (!hug && rows.length < 6) {
      rows.add(SizedBox(height: row));
    }
    Widget weeks = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: rowGap,
      children: rows,
    );
    final motion = FrostedMotion.of(context);
    // An AnimatedSize of no duration would ask for a second layout from inside
    // its own.
    if (hug && motion.base > Duration.zero) {
      weeks = AnimatedSize(
        duration: motion.base,
        curve: motion.curve,
        alignment: Alignment.topCenter,
        child: weeks,
      );
    }

    if (sides != null) {
      return sides.lay(
        context,
        head: head,
        days: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: FrostedSpacing.s4,
          children: [weekdays, weeks],
        ),
      );
    }

    // A month stands at most 400 wide, at the start of a wider field, as
    // the calendar's does.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: FocusTraversalGroup(
            policy: ReadingOrderTraversalPolicy(
              requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                  ?.requestFocusCallback,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: FrostedSpacing.s4,
              children: [
                head,
                const SizedBox(height: FrostedSpacing.s4),
                weekdays,
                weeks,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a [FrostedDatePicker] in a dialog, as `showDatePicker` does, and
/// completes with the day, or null when it is cancelled. It starts with
/// [initialDate], or else in the month of [currentDate]. With [unit] it is for a
/// whole week, month, quarter or year, and completes with its first day.
///
/// ```dart
/// final day = await showFrostedDatePicker(context, initialDate: due, first: DateTime(2026), last: DateTime(2030));
/// ```
Future<DateTime?> showFrostedDatePicker(
  BuildContext context, {
  DateTime? initialDate,
  DateTime? first,
  DateTime? last,
  RawCalendarUnit unit = RawCalendarUnit.day,
  DateTime? currentDate,
  int? firstWeekday,
  bool? showWeekNumbers,
  String? title,
}) {
  var chosen = initialDate == null ? null : _day(initialDate);
  final hasNumbers = _hasNumbers(unit, showWeekNumbers);
  // The days hug their weeks; a calendar of another unit keeps its height.
  final hugs = unit == RawCalendarUnit.day && !hasNumbers;
  ({double head, double body}) height(BuildContext context) =>
      hugs ? _monthHeight(context) : frostedRangeHeight(context, unit: unit);
  var shown = _openingMonth(
    chosen ?? currentDate ?? DateTime.now(),
    first,
    last,
  );
  return _raisePicker<DateTime>(
    context,
    height: height,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) {
        // The card hugs the weeks of the month it shows and stands at the
        // top of the room six weeks take, so a month turning moves only
        // its foot: the head and its arrows stay under the finger (as
        // Material's month keeps six rows).
        final (:row, :gap) = _dayRows(context);
        final weeks = _weeksIn(
          shown,
          firstWeekday ?? RawWidgetsLocalizations.of(context).firstDayOfWeek,
        );
        return _HugWeeks(
          child: _PickerCard(
            columns: hasNumbers ? 8 : 7,
            height: height,
            spare: hugs ? (6 - weeks) * (row + gap) : 0,
            title:
                title ??
                FrostedSharedLocalizations.of(dialogContext).selectDate,
            onDone: chosen == null
                ? null
                : () => Navigator.of(dialogContext).pop(chosen),
            child: FrostedDatePicker(
              value: chosen,
              firstDate: first,
              lastDate: last,
              unit: unit,
              currentDate: currentDate,
              firstWeekday: firstWeekday,
              showWeekNumbers: showWeekNumbers,
              onChanged: (d) => setState(() => chosen = d),
              onDisplayedMonthChanged: (m) => setState(() => shown = m),
            ),
          ),
        );
      },
    ),
  );
}

/// Shows a [FrostedDateRangePicker] in a dialog and completes with the range,
/// or null when it is cancelled. For a [FrostedDateRangeField].
Future<RawDateRange?> frostedShowDateRangeCard(
  BuildContext context, {
  required RawDateRange? value,
  required DateTime firstDate,
  required DateTime lastDate,
  RawCalendarUnit unit = RawCalendarUnit.day,
  DateTime? currentDate,
  int? firstWeekday,
  bool? showWeekNumbers,
  List<RawNamedDateRange> namedRanges = const [],
  String? title,
}) {
  var chosen = value;
  final hasNumbers = _hasNumbers(unit, showWeekNumbers);
  // The named ranges stand beside the month where the window has room for
  // both, else over it.
  const wide = _PickerCard._widest + frostedNamedRangesRoom;
  bool beside(BuildContext context) =>
      namedRanges.isNotEmpty &&
      MediaQuery.sizeOf(context).width -
              MediaQuery.paddingOf(context).horizontal >=
          wide + 2 * FrostedChromeMetrics.dialogEdge;
  ({double head, double body}) height(BuildContext context) =>
      frostedRangeHeight(
        context,
        unit: unit,
        hasNamedRanges: namedRanges.isNotEmpty && !beside(context),
      );
  return _raisePicker<RawDateRange>(
    context,
    height: height,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => _PickerCard(
        columns: hasNumbers ? 8 : 7,
        widest: beside(context) ? wide : _PickerCard._widest,
        height: height,
        title:
            title ??
            RawWidgetsLocalizations.of(dialogContext).dateRangePickerHelpText,
        // OK waits for the span's end.
        onDone: chosen?.end == null
            ? null
            : () => Navigator.of(dialogContext).pop(chosen),
        child: FrostedDateRangePicker(
          months: 1,
          value: chosen,
          firstDate: firstDate,
          lastDate: lastDate,
          unit: unit,
          currentDate: currentDate,
          firstWeekday: firstWeekday,
          showWeekNumbers: showWeekNumbers,
          namedRanges: namedRanges,
          onChanged: (span) => setState(() => chosen = span),
        ),
      ),
    ),
  );
}

// Whether a calendar of [unit] has the numbers of the weeks.
bool _hasNumbers(RawCalendarUnit unit, bool? shown) => switch (unit) {
  RawCalendarUnit.day => shown ?? false,
  RawCalendarUnit.week => shown ?? true,
  _ => false,
};

/// Shows the dialog of a picker with [height]. In a window that is too low the
/// space above and below the dialog becomes smaller, from 24 to 16.
Future<T?> _raisePicker<T>(
  BuildContext context, {
  required _PickerHeight height,
  required WidgetBuilder builder,
}) => frostedRaiseCard<T>(
  context,
  builder: builder,
  margin: (context) {
    const edge = FrostedChromeMetrics.dialogEdge;
    final window = MediaQuery.of(context);
    // The card stands over the keyboard a time is typed on.
    final keyboard = window.viewInsets.bottom;
    final room =
        window.size.height - window.padding.vertical - keyboard - 2 * edge;
    final over = room < _PickerCard.uprightHeight(context, height)
        ? FrostedSpacing.s16
        : edge;
    return EdgeInsets.fromLTRB(edge, over, edge, over + keyboard);
  },
);

/// The height of a picker: its header, and its days or wheels.
typedef _PickerHeight = ({double head, double body}) Function(BuildContext);

({double head, double body}) _wheelsHeight(BuildContext context) =>
    (head: 0, body: _wheelRow * _wheelRows);

/// The dialog of a picker: a [title], the picker, and the buttons Cancel and
/// OK.
///
/// In a low window, as a phone on its side, the title and the buttons are
/// beside the days ([FrostedPickerSides]). Where it is too narrow for that, the
/// picker scrolls.
class _PickerCard extends StatefulWidget {
  const _PickerCard({
    required this.title,
    required this.onDone,
    required this.height,
    required this.child,
    this.below,
    this.spare = 0,
    this.columns,
    this.widest = _widest,
  });

  final String? title;
  final VoidCallback? onDone;

  /// The height of [child], with that of [below] in its header.
  final _PickerHeight height;
  final Widget child;

  /// What is below [child], such as a time.
  final Widget? below;

  /// The empty space below the dialog when the month has fewer than six weeks.
  final double spare;

  /// The columns of [child] when it is a month: they need the width of a tap
  /// target more than the dialog needs its padding.
  final int? columns;

  /// The greatest width of the dialog when it isn't in a low window.
  final double widest;

  /// The greatest width for one picker.
  static const double _widest = 360;

  /// The greatest and the smallest width of what is beside the days.
  static const double _start = 240, _startLeast = 160;

  /// The height of the dialog for a picker with [height], when it isn't in a
  /// low window.
  static double uprightHeight(BuildContext context, _PickerHeight height) {
    final (:head, :body) = height(context);
    return 2 * FrostedChromeMetrics.dialogEdge +
        _lineOf(context, context.frostedTheme.textTheme.titleLarge) +
        head +
        body +
        FrostedChromeMetrics.buttonHeight +
        2 * FrostedSpacing.s16;
  }

  @override
  State<_PickerCard> createState() => _PickerCardState();
}

class _PickerCardState extends State<_PickerCard> {
  // The picker keeps its month and its keys as the phone is turned.
  final GlobalKey _child = GlobalKey(), _below = GlobalKey();

  double _keyboard = 0;

  // As the keyboard rises, the figure it types scrolls into sight.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    if (keyboard > _keyboard) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final typed = FocusManager.instance.primaryFocus?.context;
        if (!mounted || typed == null || !typed.mounted) return;
        if (typed.findAncestorStateOfType<_PickerCardState>() != this) return;
        typed.findRenderObject()?.showOnScreen();
      });
    }
    _keyboard = keyboard;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final target = FrostedBreakpoints.hitTargetOf(context);
    final motion = FrostedMotion.of(context);
    const edge = FrostedChromeMetrics.dialogEdge;
    const rim = 2 * FrostedChromeMetrics.outline;
    const widest = _PickerCard._widest;
    return LayoutBuilder(
      builder: (context, box) {
        final tall =
            box.maxHeight >= _PickerCard.uprightHeight(context, widget.height);
        final columns = widget.columns;
        final daysLeast = columns == null ? widest / 2 : columns * target;
        final sideways =
            !tall &&
            box.maxWidth >=
                2 * FrostedSpacing.s16 +
                    rim +
                    _PickerCard._startLeast +
                    FrostedPickerSides.gap +
                    daysLeast;
        // The dialog's inset (24). A month's seven columns keep the touch
        // target first (the floor, 40): in a narrow card the inset gives way,
        // to 16 at the least. So does a sideways card's, for its weeks.
        final width = math.min(box.maxWidth, widest);
        final inset = switch (columns) {
          _ when sideways => FrostedSpacing.s16,
          final columns? =>
            ((width - rim - columns * target) / 2)
                .clamp(FrostedSpacing.s16, edge)
                .toDouble(),
          null => edge,
        };
        final daysWidth = math.min(
          widest - 2 * edge,
          box.maxWidth -
              2 * inset -
              rim -
              FrostedPickerSides.gap -
              _PickerCard._startLeast,
        );
        return AnimatedPadding(
          padding: EdgeInsets.only(bottom: tall ? widget.spare : 0),
          duration: motion.base,
          curve: motion.curve,
          child: RawPageSemantics(
            label:
                widget.title ?? RawWidgetsLocalizations.of(context).dialogLabel,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: sideways
                    ? 2 * inset +
                          rim +
                          _PickerCard._start +
                          FrostedPickerSides.gap +
                          daysWidth
                    : widget.widest,
              ),
              child: _face(
                t,
                inset,
                sideways
                    ? FrostedPickerSides(
                        room: math.min(
                          box.maxHeight - 2 * inset - rim,
                          widget.height(context).body,
                        ),
                        daysWidth: daysWidth,
                        title: _title(t),
                        below: _keyed(_below, widget.below),
                        acts: _acts(context),
                        child: _keyed(_child, widget.child)!,
                      )
                    : FrostedPickerInset(
                        inset: inset,
                        child: _upright(context, t),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget? _keyed(GlobalKey key, Widget? child) =>
      child == null ? null : KeyedSubtree(key: key, child: child);

  Widget? _title(FrostedThemeData t) => switch (widget.title) {
    null => null,
    final title => Semantics(
      header: true,
      child: Text(title, style: t.textTheme.titleLarge),
    ),
  };

  // The dialog's acts, at its gap.
  Widget _acts(BuildContext context) => FrostedActBar([
    FrostedButton.glass(
      onPressed: () => Navigator.of(context).pop(),
      child: Text(RawWidgetsLocalizations.of(context).cancelButtonLabel),
    ),
    FrostedButton(
      onPressed: widget.onDone,
      child: Text(RawWidgetsLocalizations.of(context).okButtonLabel),
    ),
  ]);

  Widget _upright(BuildContext context, FrostedThemeData t) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: FrostedSpacing.s16,
    children: [
      ?_title(t),
      Flexible(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: FrostedSpacing.s16,
            children: [
              _keyed(_child, widget.child)!,
              ?_keyed(_below, widget.below),
            ],
          ),
        ),
      ),
      _acts(context),
    ],
  );

  Widget _face(FrostedThemeData t, double inset, Widget child) => FrostedGlass(
    material: FrostedMaterial.slab,
    radius: BorderRadius.circular(
      t.corner(RawCorner.extraLarge, FrostedChromeMetrics.sheetWideRadius),
    ),
    // The dialog's rim: the lit hairline in light mode, lit from above in
    // dark mode (law 2).
    edge: frostedLitEdge(t, t.glass.sheetEdge),
    ring: frostedSlabRing(t),
    litFromAbove: t.isDark,
    sheen: t.glass.rim,
    shadows: t.shadows.dialog,
    clipChild: true,
    padding: EdgeInsets.all(inset),
    child: child,
  );
}

// ---------------------------------------------------------------------------
// Date and time
// ---------------------------------------------------------------------------

/// A field for a day with a time, which can be typed, and with a
/// button that opens a calendar with the time below it.
///
/// A typed value counts when both the day and the time are complete, and one
/// from the calendar at OK. Cancel or Escape changes nothing. With large text
/// the time is below the day.
///
/// ```dart
/// FrostedDateTimePicker(labelText: 'Call starts', value: start, firstDate: DateTime(2026), lastDate: DateTime(2030), onChanged: (when) => setState(() => start = when))
/// ```
class FrostedDateTimePicker extends StatelessWidget {
  /// A field for a day with a time.
  const FrostedDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.label,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.currentDate,
    this.initialTime,
    this.alwaysUse24HourFormat,
    this.style,
  });

  /// The day with the time; null for none.
  final DateTime? value;

  /// Called with the day and the time when both are complete, and with null
  /// when one is cleared. Null disables the field.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be selected.
  final DateTime firstDate;

  /// The last day that can be selected.
  final DateTime lastDate;

  /// The label above the field, which is also the title of the calendar.
  final String? labelText;

  /// The label as a widget, instead of [labelText].
  final Widget? label;

  /// {@macro frosted.helper}
  final String? helperText;

  /// The help text as a widget, instead of [helperText].
  final Widget? helper;

  /// {@macro frosted.error}
  final String? errorText;

  /// The error message as a widget, instead of [errorText].
  final Widget? error;

  /// Today; null uses the clock.
  final DateTime? currentDate;

  /// The time in the calendar while [value] is null; null leaves it empty, and
  /// OK needs one.
  final RawTimeOfDay? initialTime;

  /// Whether the time has 24 hours; null uses the setting of the platform.
  final bool? alwaysUse24HourFormat;

  /// Its style, over [FrostedComponentThemes.textField], as in a text field.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final live = onChanged != null;
    final words = RawWidgetsLocalizations.of(context);
    final fw = FrostedFieldLabels(
      label: label,
      labelText: labelText,
      helper: helper,
      helperText: helperText,
      error: error,
      errorText: errorText,
    );
    final layers = FrostedStyleLayers(
      style,
      t.components.textField,
      const <WidgetState>{},
      t,
    );
    Future<void> open(BuildContext context) async {
      final picked = await _raisePicker<DateTime>(
        context,
        height: _dateTimeHeight,
        builder: (dialogContext) => _DateTimeCard(
          title: fw.labelPlainText ?? words.datePickerHelpText,
          value: value,
          firstDate: firstDate,
          lastDate: lastDate,
          currentDate: currentDate,
          initialTime: initialTime,
          alwaysUse24HourFormat: alwaysUse24HourFormat,
        ),
      );
      if (picked != null) onChanged?.call(picked);
    }

    // Its column's width, as a text field's; alone in a row, its content's.
    return FrostedFieldWidth(
      child: RawInputDecorator(
        labelText: fw.labelPlainText,
        helperText: fw.helperPlainText,
        errorText: fw.errorPlainText,
        isError: fw.hasError,
        enabled: live,
        // The figures are each their own node; the field names them.
        mergeSemantics: false,
        builder: fw.builder(frostedFieldColumn),
        child: Builder(
          builder: (context) {
            final wrong = fw.hasError || RawInputDecorator.isErrorOf(context);
            return RawDateTimeField(
              value: value,
              onChanged: onChanged,
              firstDate: firstDate,
              lastDate: lastDate,
              alwaysUse24HourFormat: alwaysUse24HourFormat,
              frameBuilder: (context, states, parts) => _dateTimeGlass(
                context,
                states,
                parts,
                layers: layers,
                error: wrong,
                end: FrostedIconButton(
                  const FrostedGlyph(RawGlyph.calendar),
                  semanticLabel: words.datePickerHelpText,
                  size: FrostedIconButtonSize.small,
                  onPressed: live ? () => open(context) : null,
                ),
              ),
              // Each figure's room stands either side already.
              separatorBuilder: (context) =>
                  const SizedBox(width: FrostedSpacing.s8),
              literalBuilder: _dateTimeLiteral,
              segmentBuilder: _dateTimeSegment,
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime?>?>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(DiagnosticsProperty<DateTime>('firstDate', firstDate))
      ..add(DiagnosticsProperty<DateTime>('lastDate', lastDate))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(
        DiagnosticsProperty<DateTime>(
          'currentDate',
          currentDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawTimeOfDay>(
          'initialTime',
          initialTime,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'alwaysUse24HourFormat',
          alwaysUse24HourFormat,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

// The date picker's card holding the month and the time: OK commits both,
// Cancel drops them. As the date picker's card, it hugs the weeks of the
// month it shows and stands at the top of the room six weeks take.
class _DateTimeCard extends StatefulWidget {
  const _DateTimeCard({
    required this.title,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.currentDate,
    required this.initialTime,
    required this.alwaysUse24HourFormat,
  });

  final String title;
  final DateTime? value;
  final DateTime firstDate;
  final DateTime lastDate;
  final DateTime? currentDate;
  final RawTimeOfDay? initialTime;
  final bool? alwaysUse24HourFormat;

  @override
  State<_DateTimeCard> createState() => _DateTimeCardState();
}

class _DateTimeCardState extends State<_DateTimeCard> {
  late DateTime _shown = _openingMonth(
    widget.value ?? widget.currentDate ?? DateTime.now(),
    widget.firstDate,
    widget.lastDate,
  );

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final (:row, :gap) = _dayRows(context);
    final weeks = _weeksIn(_shown, words.firstDayOfWeek);
    final layers = FrostedStyleLayers(
      null,
      context.frostedTheme.components.textField,
      const <WidgetState>{},
      context.frostedTheme,
    );
    return RawDateTimePicker(
      initialValue: widget.value,
      initialTime: widget.initialTime,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      currentDate: widget.currentDate,
      onCommit: (when) => Navigator.of(context).pop(when),
      onCancel: () => Navigator.of(context).pop(),
      builder: (context, picker) => _HugWeeks(
        child: _PickerCard(
          columns: 7,
          height: _dateTimeHeight,
          spare: (6 - weeks) * (row + gap),
          title: widget.title,
          onDone: picker.commit,
          below: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: FrostedChromeMetrics.fieldLabelGap,
            children: [
              // The glass says its name; the drawn label is silent.
              FrostedFieldLabel(Text(words.timePickerInputHelpText)),
              RawTimeField(
                value: picker.time,
                onChanged: picker.onTimeChanged,
                onEditingComplete: picker.commit,
                alwaysUse24HourFormat: widget.alwaysUse24HourFormat,
                semanticLabel: words.timePickerInputHelpText,
                frameBuilder: (context, states, parts) => _dateTimeGlass(
                  context,
                  states,
                  parts,
                  layers: layers,
                  error: false,
                ),
                literalBuilder: _dateTimeLiteral,
                segmentBuilder: _dateTimeSegment,
              ),
            ],
          ),
          child: FrostedDatePicker(
            value: picker.calendar.selectedDate,
            firstDate: widget.firstDate,
            lastDate: widget.lastDate,
            currentDate: widget.currentDate,
            onChanged: picker.calendar.select,
            onDisplayedMonthChanged: (m) => setState(() => _shown = m),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Range of times
// ---------------------------------------------------------------------------

/// A field for a range of times, such as opening hours, which can be typed, and
/// with a button that opens wheels for both. It shows how long the range is.
///
/// An end before the start is on the next day, as of a night shift, and the
/// field says so. The wheels count at OK; Cancel or Escape changes nothing.
///
/// ```dart
/// FrostedTimeRangePicker(labelText: 'Open', value: hours, onChanged: (next) => setState(() => hours = next))
/// ```
class FrostedTimeRangePicker extends StatelessWidget {
  /// A field for a range of times.
  const FrostedTimeRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.label,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.alwaysUse24HourFormat,
    this.style,
  });

  /// The range; null while it isn't complete.
  final RawTimeRange? value;

  /// Called with the range when both times are complete. Called with null when a
  /// part is deleted, and when both times are the same: the field then shows that
  /// as an error. Null disables it.
  final ValueChanged<RawTimeRange?>? onChanged;

  /// The label above the field, which is also the title of the wheels.
  final String? labelText;

  /// The label as a widget, instead of [labelText].
  final Widget? label;

  /// {@macro frosted.helper}
  final String? helperText;

  /// The help text as a widget, instead of [helperText].
  final Widget? helper;

  /// {@macro frosted.error}
  final String? errorText;

  /// The error message as a widget, instead of [errorText].
  final Widget? error;

  /// Whether the times have 24 hours; null uses the setting of the platform.
  final bool? alwaysUse24HourFormat;

  /// Its style, over [FrostedComponentThemes.textField], as in a text field.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) =>
      RawTimeRangeDraft(value: value, onChanged: onChanged, builder: _build);

  Widget _build(
    BuildContext context,
    RawTimeRange? range,
    ValueChanged<RawTimeRange?>? change,
  ) {
    final t = context.frostedTheme;
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    final isWrong = range != null && range.isEmpty;
    final fw = FrostedFieldLabels(
      label: label,
      labelText: labelText,
      helper: helper,
      helperText: helperText,
      error: error,
      errorText: errorText ?? (isWrong ? periods.sameTimesLabel : null),
    );
    final layers = FrostedStyleLayers(
      style,
      t.components.textField,
      const <WidgetState>{},
      t,
    );
    Future<void> open(BuildContext context) async {
      final picked = await _raisePicker<RawTimeRange>(
        context,
        height: _timeRangeHeight,
        builder: (_) => _TimeRangeCard(
          title: fw.labelPlainText ?? words.timePickerDialHelpText,
          value: range,
          alwaysUse24HourFormat: alwaysUse24HourFormat,
        ),
      );
      if (picked != null) change?.call(picked);
    }

    return FrostedFieldWidth(
      child: RawInputDecorator(
        labelText: fw.labelPlainText,
        helperText: fw.helperPlainText,
        errorText: fw.errorPlainText,
        isError: fw.hasError,
        enabled: change != null,
        // The figures are each their own node; the field names them.
        mergeSemantics: false,
        builder: fw.builder(frostedFieldColumn),
        child: Builder(
          builder: (context) => RawTimeRangeField(
            value: range,
            onChanged: change,
            alwaysUse24HourFormat: alwaysUse24HourFormat,
            semanticLabel: fw.labelPlainText,
            frameBuilder: (context, states, times) => _dateTimeGlass(
              context,
              states,
              // On one line, or under one another where that is too long.
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: FrostedSpacing.s8,
                children: [
                  Padding(
                    // Clear of the well's top where the length is under them.
                    padding: EdgeInsets.symmetric(
                      vertical: math.max(
                        0,
                        (frostedFieldHeight(context) -
                                    FrostedBreakpoints.hitTargetOf(context)) /
                                2 -
                            1,
                      ),
                    ),
                    child: times,
                  ),
                  if (range != null && !isWrong)
                    // A screen reader hears it with the range.
                    ExcludeSemantics(
                      child: Padding(
                        // Where the figures begin, and clear of the well's foot
                        // on a line of its own.
                        padding: EdgeInsets.symmetric(
                          horizontal: _segmentReach(context),
                          vertical: FrostedSpacing.s8,
                        ),
                        child: Text(
                          [
                            periods.durationLabel(range.duration),
                            if (range.endsNextDay) periods.nextDayLabel,
                          ].join(' · '),
                          style: t.textTheme.labelMedium,
                        ),
                      ),
                    ),
                ],
              ),
              layers: layers,
              error: fw.hasError || RawInputDecorator.isErrorOf(context),
              end: FrostedIconButton(
                const FrostedGlyph(RawGlyph.clock),
                semanticLabel: words.timePickerDialHelpText,
                size: FrostedIconButtonSize.small,
                onPressed: change == null ? null : () => open(context),
              ),
            ),
            separatorBuilder: (context) => Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: FrostedSpacing.s8,
              ),
              child: _dateTimeLiteral(context, '–'),
            ),
            literalBuilder: _dateTimeLiteral,
            segmentBuilder: _dateTimeSegment,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawTimeRange>('value', value, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawTimeRange?>?>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'alwaysUse24HourFormat',
          alwaysUse24HourFormat,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

({double head, double body}) _timeRangeHeight(BuildContext context) => (
  head:
      math.max(
        frostedFieldHeight(context),
        FrostedBreakpoints.hitTargetOf(context),
      ) +
      FrostedSpacing.s16,
  body: _wheelRow * _wheelRows,
);

// The wheels' card for two times: the start and the end over one set of wheels.
class _TimeRangeCard extends StatefulWidget {
  const _TimeRangeCard({
    required this.title,
    required this.value,
    required this.alwaysUse24HourFormat,
  });

  final String title;
  final RawTimeRange? value;
  final bool? alwaysUse24HourFormat;

  @override
  State<_TimeRangeCard> createState() => _TimeRangeCardState();
}

class _TimeRangeCardState extends State<_TimeRangeCard> {
  late RawTimeRange _range;
  bool _isEnd = false;

  @override
  void initState() {
    super.initState();
    // Without a range the hour that comes.
    final next = DateTime.now().hour + 1;
    _range =
        widget.value ??
        RawTimeRange(
          RawTimeOfDay(hour: next % 24, minute: 0),
          RawTimeOfDay(hour: (next + 1) % 24, minute: 0),
        );
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final periods = RawPeriodWords.of(context);
    final media = MediaQuery.of(context);
    final long = widget.alwaysUse24HourFormat ?? media.alwaysUse24HourFormat;
    Text named(String name, RawTimeOfDay time) => Text(
      '$name ${words.formatTimeOfDay(time, alwaysUse24HourFormat: long)}',
      maxLines: 1,
    );
    final which = FrostedSegmentedButton<bool>(
      label: widget.title,
      fill: true,
      segments: [
        FrostedButtonSegment(
          false,
          named(periods.startTimeLabel, _range.start),
        ),
        FrostedButtonSegment(true, named(periods.endTimeLabel, _range.end)),
      ],
      value: _isEnd,
      onChanged: (isEnd) => setState(() => _isEnd = isEnd),
    );
    final time = _isEnd ? _range.end : _range.start;
    final wheels = MediaQuery(
      data: media.copyWith(alwaysUse24HourFormat: long),
      child: Builder(
        builder: (context) => FrostedTimePicker(
          value: FrostedTime(hour: time.hour, minute: time.minute),
          onChanged: (next) => setState(() {
            final time = RawTimeOfDay(hour: next.hour, minute: next.minute);
            _range = _isEnd
                ? RawTimeRange(_range.start, time)
                : RawTimeRange(time, _range.end);
          }),
        )._picker(context),
      ),
    );
    return _PickerCard(
      title: widget.title,
      height: _timeRangeHeight,
      onDone: _range.isEmpty ? null : () => Navigator.of(context).pop(_range),
      child: Builder(
        builder: (context) =>
            FrostedPickerSides.maybeOf(context)
                ?.lay(context, head: which, days: wheels) ??
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: FrostedSpacing.s16,
              children: [which, wheels],
            ),
      ),
    );
  }
}

// The space on both sides of a figure, for its tint. Half of a slash is in it
// too.
const double _segmentRoom = 3;

// The space on both sides of a figure in its target: all have the same, so that
// two figures are as wide as the least target.
double _segmentReach(BuildContext context) => math.max(
  _segmentTint(context),
  (FrostedBreakpoints.hitTargetOf(context) -
          _figureWidth(
            context,
            RawWidgetsLocalizations.of(context).formatDecimal(10),
          )) /
      2,
);

double _segmentTint(BuildContext context) =>
    _segmentRoom + _figureWidth(context, '/') / 2;

double _figureWidth(BuildContext context, String text) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: DefaultTextStyle.of(context).style
          .merge(_figures(context.frostedTheme)),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

// A text field's recessed glass round the figures, its frost cleared while
// the keys hold one of them, and [end] (the calendar button) at its end.
Widget _dateTimeGlass(
  BuildContext context,
  Set<WidgetState> states,
  Widget parts, {
  required FrostedStyleLayers layers,
  required bool error,
  Widget? end,
}) {
  // Large text wraps the figures: the lines keep clear of the well's edges,
  // by less than the well grows, so one line leaves its height alone.
  final clear = math.max(
    0.0,
    (MediaQuery.textScalerOf(context).scale(16) - 16) / 3,
  );
  return ConstrainedBox(
    constraints: layers.constraintsOr(frostedFieldHeight(context)),
    child: FrostedWell(
      layers: layers,
      focused: states.contains(WidgetState.focused),
      error: error,
      enabled: !states.contains(WidgetState.disabled),
      padding: EdgeInsetsDirectional.only(
        // Two figures start where a text field's text does.
        start: math.max(
          0,
          FrostedChromeMetrics.fieldInset - _segmentReach(context),
        ),
        end: end == null ? FrostedChromeMetrics.fieldInset : FrostedSpacing.s4,
      ).resolve(Directionality.of(context)),
      child: Row(
        spacing: FrostedSpacing.s8,
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: clear),
                child: parts,
              ),
            ),
          ),
          ?end,
        ],
      ),
    ),
  );
}

TextStyle _figures(FrostedThemeData t) =>
    t.textTheme.bodyLarge.line(19.2).tabular;

// What stands between two figures: a slash, a colon, drawn on the seam
// between their targets, inside the room each figure keeps (no width of
// its own, so the targets meet).
Widget _dateTimeLiteral(BuildContext context, String literal) {
  final t = context.frostedTheme;
  return SizedBox(
    width: 0,
    child: OverflowBox(
      maxWidth: double.infinity,
      fit: OverflowBoxFit.deferToChild,
      child: Text(
        literal.trim(),
        maxLines: 1,
        style: _figures(t).c(t.colorScheme.textTertiary),
      ),
    ),
  );
}

// A figure: on the selection's tint while the keys hold it, as selected
// text stands; each figure is the input's least target. Every figure takes
// the same room either side (what two figures need to reach the target),
// so the slashes and the colon stand evenly between them.
Widget _dateTimeSegment(BuildContext context, RawDateSegmentDetails segment) {
  final t = context.frostedTheme;
  final focused = segment.states.contains(WidgetState.focused);
  final least = FrostedBreakpoints.hitTargetOf(context);
  final tint = _segmentTint(context);
  return ConstrainedBox(
    constraints: BoxConstraints(minWidth: least, minHeight: least),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: _segmentReach(context) - tint,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: focused
                ? t.colorScheme.accent.withValues(alpha: 0.3)
                : const Color(0x00000000),
            borderRadius: BorderRadius.circular(FrostedCorners.r6),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: tint, vertical: 2),
            child: Text(
              segment.text,
              style: _figures(t).c(
                segment.isPlaceholder
                    ? t.colorScheme.textTertiary
                    : t.colorScheme.textPrimary,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
