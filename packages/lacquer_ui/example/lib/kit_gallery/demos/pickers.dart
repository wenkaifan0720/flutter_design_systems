/// Lacquer's pickers: dates, a range, times, the calendar, a wheel, a rating
/// and colours.
library;

import 'package:lacquer_ui/lacquer_ui.dart';

import '../kit.dart';

/// The dates, times and pickers page.
Widget kitPickersDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Dates, times and pickers',
  sections: [
    KitSection(
      title: 'Fields',
      maxWidth: 480,
      children: [
        KitLive<DateTime?>(
          initial: DateTime(2026, 11, 23),
          builder: (context, v, set) => LacquerDatePicker(
            labelText: 'Due back',
            value: v,
            onChanged: set,
            firstDate: DateTime(2026),
            lastDate: DateTime(2027, 12, 31),
            currentDate: DateTime(2026, 11, 23),
          ),
        ),
        KitLive<LacquerDateRange?>(
          initial: null,
          builder: (context, v, set) => LacquerDateRangePicker(
            labelText: 'Away',
            hintText: 'From and to',
            value: v,
            onChanged: set,
            firstDate: DateTime(2026),
            lastDate: DateTime(2027, 12, 31),
            currentDate: DateTime(2026, 11, 23),
          ),
        ),
        KitLive<LacquerTime?>(
          initial: const LacquerTime(hour: 21, minute: 30),
          builder: (context, v, set) => LacquerTimeField(
            labelText: 'Remind at',
            value: v,
            onChanged: set,
          ),
        ),
        KitLive<DateTime>(
          initial: DateTime(2026, 11),
          builder: (context, v, set) => LacquerDatePicker(
            labelText: 'Invoice month',
            unit: RawCalendarUnit.month,
            value: v,
            onChanged: set,
            firstDate: DateTime(2024),
            lastDate: DateTime(2027, 12, 31),
            currentDate: DateTime(2026, 11, 23),
          ),
        ),
        KitLive<RawTimeRange?>(
          initial: const RawTimeRange(
            LacquerTime(hour: 9, minute: 0),
            LacquerTime(hour: 17, minute: 30),
          ),
          builder: (context, v, set) => LacquerTimeRangePicker(
            labelText: 'Reading room open',
            value: v,
            onChanged: set,
          ),
        ),
      ],
    ),
    KitSection(
      title: 'Calendar',
      maxWidth: 400,
      children: [
        KitLive<DateTime?>(
          initial: DateTime(2026, 11, 23),
          builder: (context, v, set) => LacquerCalendar(
            selectedDate: v,
            onDateChanged: set,
            firstDate: DateTime(2026),
            lastDate: DateTime(2027, 12, 31),
            currentDate: DateTime(2026, 11, 23),
          ),
        ),
      ],
    ),
    KitSection(
      title: 'Wheels',
      children: [
        KitRow(
          children: [
            KitLive<int>(
              initial: 20,
              builder: (context, v, set) => LacquerWheelPicker<int>(
                semanticLabel: 'Pages a day',
                items: const [10, 20, 30, 40, 50],
                labelOf: (n) => '$n pages',
                value: v,
                onChanged: set,
              ),
            ),
            KitLive<LacquerTime>(
              initial: const LacquerTime(hour: 7, minute: 30),
              builder: (context, v, set) => LacquerTimePicker(
                semanticLabel: 'Wake at',
                value: v,
                onChanged: set,
              ),
            ),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Rating and colour',
      maxWidth: 400,
      children: [
        KitLive<double>(
          initial: 4,
          builder: (context, v, set) =>
              LacquerRating(value: v, onChanged: set, semanticLabel: 'Rating'),
        ),
        KitLive<Color>(
          initial: const Color(0xFF982C1C),
          builder: (context, v, set) =>
              LacquerColorPicker(value: v, onChanged: set),
        ),
      ],
    ),
  ],
);
