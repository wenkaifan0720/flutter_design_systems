/// Clay's pickers: the calendar, date and range fields, the wheels, the time
/// field, the colour well, the date-time field, the ruler and the dial.
library;

import 'package:clay_ui/clay_ui.dart';

import '../kit.dart';

final _first = DateTime(2026);
final _last = DateTime(2027, 12, 31);
final _today = DateTime(2026, 11, 19);

/// The pickers page.
Widget kitPickersDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Pickers',
  sections: const [
    KitSection(
      title: 'A calendar',
      note:
          'Days pressed into a slab; the chosen day a raised coral ball, '
          'today ringed. Arrows walk the days, Page Up and Down the months.',
      maxWidth: 420,
      children: [_Calendar()],
    ),
    KitSection(
      title: 'Date fields',
      note:
          'A well that opens the calendar in a sheet; a range takes two taps.',
      maxWidth: 420,
      children: [_Dates()],
    ),
    KitSection(
      title: 'Wheels and times',
      note:
          'Drums turned in a well, the chosen row raised in its middle; the '
          'time field opens them in a sheet.',
      children: [_Times()],
    ),
    KitSection(
      title: 'Colour',
      note: 'A swatch well and a hue groove, the pick a clay ball.',
      maxWidth: 420,
      children: [_Colour()],
    ),
    KitSection(
      title: 'Date and time',
      note: 'The day and the time typed in one well, or picked on one slab of clay: OK commits both.',
      maxWidth: 420,
      children: [_DateTimes()],
    ),
    KitSection(
      title: 'Ruler',
      note: 'A scale slid along a well under a coral peg; a fling settles on a step.',
      maxWidth: 420,
      children: [_Ruler()],
    ),
    KitSection(
      title: 'Dial',
      note: "The coral coil turned round a groove by the slider's ball.",
      children: [_Dial()],
    ),
  ],
);

class _Calendar extends StatelessWidget {
  const _Calendar();

  @override
  Widget build(BuildContext context) => KitLive<DateTime?>(
    _today,
    (context, day, set) => ClayCard(
      child: ClayCalendar(
        firstDate: _first,
        lastDate: _last,
        selectedDate: day,
        currentDate: _today,
        onDateChanged: set,
      ),
    ),
  );
}

class _Dates extends StatelessWidget {
  const _Dates();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KitLive<DateTime?>(
        DateTime(2026, 11, 23),
        (context, day, set) => ClayDatePicker(
          labelText: 'Starts on',
          value: day,
          firstDate: _first,
          lastDate: _last,
          currentDate: _today,
          onChanged: set,
        ),
      ),
      const SizedBox(height: ClaySpacing.regular),
      KitLive<ClayDateRange?>(
        ClayDateRange(
          start: DateTime(2026, 12, 22),
          end: DateTime(2026, 12, 28),
        ),
        (context, range, set) => ClayDateRangePicker(
          labelText: 'A break',
          helperText: 'Streaks pause over these days.',
          value: range,
          firstDate: _first,
          lastDate: _last,
          currentDate: _today,
          onChanged: set,
        ),
      ),
      const SizedBox(height: ClaySpacing.regular),
      KitLive<DateTime>(
        DateTime(2026, 11),
        (context, month, set) => ClayDatePicker(
          labelText: 'Month of the recap',
          unit: RawCalendarUnit.month,
          value: month,
          firstDate: _first,
          lastDate: _last,
          currentDate: _today,
          onChanged: set,
        ),
      ),
      const SizedBox(height: ClaySpacing.regular),
      KitLive<RawTimeRange?>(
        const RawTimeRange(
          ClayTime(hour: 22, minute: 0),
          ClayTime(hour: 7, minute: 0),
        ),
        (context, hours, set) => ClayTimeRangePicker(
          labelText: 'Quiet hours',
          value: hours,
          onChanged: set,
        ),
      ),
    ],
  );
}

class _Times extends StatelessWidget {
  const _Times();

  @override
  Widget build(BuildContext context) {
    final time = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ClayFieldLabel(Text('Wake time')),
        KitLive<ClayTime>(
          const ClayTime(hour: 7, minute: 30),
          (context, time, set) => ClayTimePicker(
            value: time,
            onChanged: set,
            semanticLabel: 'Wake time',
          ),
        ),
      ],
    );
    final duration = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ClayFieldLabel(Text('Duration')),
        KitLive<int>(
          15,
          (context, n, set) => ClayWheelPicker<int>(
            items: const [5, 10, 15, 20, 30, 45, 60],
            value: n,
            labelOf: (n) => '$n min',
            onChanged: set,
            semanticLabel: 'Duration',
          ),
        ),
      ],
    );
    final wheels = ClayCard(
      child: LayoutBuilder(
        // Side by side where both drums keep their width; one over the
        // other on a phone.
        builder: (context, box) => box.maxWidth >= 480
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: time),
                  const SizedBox(width: ClaySpacing.regular),
                  Expanded(child: duration),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  time,
                  const SizedBox(height: ClaySpacing.large),
                  duration,
                ],
              ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        wheels,
        const SizedBox(height: ClaySpacing.regular),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: KitLive<ClayTime?>(
              const ClayTime(hour: 21, minute: 0),
              (context, time, set) => ClayTimeField(
                labelText: 'Remind me at',
                value: time,
                onChanged: set,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Colour extends StatelessWidget {
  const _Colour();

  @override
  Widget build(BuildContext context) => KitLive<Color>(
    const Color(0xFFF08A6B),
    (context, colour, set) => ClayCard(
      child: ClayColorPicker(value: colour, onChanged: set),
    ),
  );
}

class _DateTimes extends StatelessWidget {
  const _DateTimes();

  @override
  Widget build(BuildContext context) => KitLive<DateTime?>(
    DateTime(2026, 11, 26, 9, 30),
    (context, when, set) => ClayDateTimePicker(
      labelText: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      errorText: when == null ? 'Choose when the call starts.' : null,
      value: when,
      firstDate: DateTime(2026),
      lastDate: DateTime(2027, 12, 31),
      currentDate: DateTime(2026, 11, 19),
      onChanged: set,
    ),
  );
}

class _Ruler extends StatelessWidget {
  const _Ruler();

  @override
  Widget build(BuildContext context) => KitLive<double>(
    68,
    (context, kg, set) => ClayRulerPicker(
      value: kg,
      min: 30,
      max: 200,
      semanticLabel: 'Weight',
      format: (kg, words) => '${words.formatDecimal(kg)} kg',
      onChanged: set,
    ),
  );
}

class _Dial extends StatelessWidget {
  const _Dial();

  @override
  Widget build(BuildContext context) => KitLive<double>(
    21,
    (context, degrees, set) => ClayDialPicker(
      value: degrees,
      min: 10,
      max: 30,
      step: 0.5,
      label: 'Living room',
      format: (degrees, words) => '${words.formatDecimal(degrees)} °C',
      onChanged: set,
    ),
  );
}
