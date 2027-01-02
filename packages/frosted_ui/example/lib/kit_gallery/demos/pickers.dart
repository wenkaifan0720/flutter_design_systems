/// [FrostedSelect], [FrostedDatePicker], [FrostedTimePicker],
/// [FrostedDateTimePicker] and [FrostedWheelPicker], and their show
/// functions.
library;

import 'package:frosted_ui/frosted_ui.dart';

import '../kit.dart';

Widget kitPickersDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  measured: true,
  title: 'Select & pickers',
  sections: [
    kitSection(
      'Select',
      children: [
        KitHeld<String?>(
          null,
          (v, set) => FrostedSelect<String>(
            labelText: 'Room',
            helperText: 'Where the meeting is held',
            value: v,
            onChanged: set,
            options: const [
              FrostedSelectOption('k', Text('Kitchen')),
              FrostedSelectOption('s', Text('Study')),
              FrostedSelectOption('g', Text('Garden'), note: Text('Outdoors')),
            ],
          ),
        ),
        // Wrong and disabled are two states, shown apart: a field asking
        // for a choice stays live under its red rim.
        KitHeld<String?>(
          null,
          (v, set) => FrostedSelect<String>(
            labelText: 'Team',
            errorText: v == null ? 'Choose a team' : null,
            value: v,
            onChanged: set,
            options: const [
              FrostedSelectOption('a', Text('Alpha')),
              FrostedSelectOption('b', Text('Beta')),
            ],
          ),
        ),
        const FrostedSelect<String>(
          labelText: 'Building',
          helperText: 'Set by your office',
          value: 'n',
          options: [FrostedSelectOption('n', Text('North wing'))],
          onChanged: null,
        ),
      ],
    ),
    kitSection(
      'Date',
      children: [
        KitHeld<DateTime?>(
          DateTime(2026, 11, 12),
          (v, set) => FrostedDatePicker(
            value: v,
            currentDate: kitToday,
            firstDate: DateTime(2026, 11, 3),
            lastDate: DateTime(2027, 6, 30),
            onChanged: set,
          ),
        ),
      ],
    ),
    kitSection(
      'Time',
      children: [
        KitHeld<FrostedTime>(
          const FrostedTime(hour: 9, minute: 30),
          (v, set) =>
              FrostedTimePicker(value: v, minuteInterval: 5, onChanged: set),
        ),
      ],
    ),
    kitSection(
      'Month, and a range of times',
      children: [
        KitHeld<DateTime>(
          DateTime(2026, 11),
          (v, set) => FrostedDateField(
            labelText: 'Invoice month',
            unit: RawCalendarUnit.month,
            value: v,
            currentDate: kitToday,
            firstDate: DateTime(2024),
            lastDate: DateTime(2027, 6, 30),
            onChanged: set,
          ),
        ),
        KitHeld<RawTimeRange?>(
          const RawTimeRange(
            RawTimeOfDay(hour: 9, minute: 0),
            RawTimeOfDay(hour: 17, minute: 30),
          ),
          (v, set) => FrostedTimeRangePicker(
            labelText: 'Opening hours',
            value: v,
            onChanged: set,
          ),
        ),
      ],
    ),
    kitSection(
      'Date and time',
      children: [
        // Typed in the field, or picked on the card the button raises.
        KitHeld<DateTime?>(
          DateTime(2026, 11, 12, 9),
          (v, set) => FrostedDateTimePicker(
            labelText: 'Call starts',
            helperText: 'Calls last 30 minutes.',
            value: v,
            currentDate: kitToday,
            firstDate: DateTime(2026, 11, 3),
            lastDate: DateTime(2027, 6, 30),
            onChanged: set,
          ),
        ),
        KitHeld<DateTime?>(
          null,
          (v, set) => FrostedDateTimePicker(
            labelText: 'Follow-up',
            errorText: v == null ? 'Choose when to follow up' : null,
            value: v,
            currentDate: kitToday,
            firstDate: DateTime(2026, 11, 3),
            lastDate: DateTime(2027, 6, 30),
            onChanged: set,
          ),
        ),
      ],
    ),
    kitSection(
      'Wheel',
      children: [
        // A wheel as wide as the time picker's block, at the line's start
        // (filling a desktop column it was a band across the whole page).
        KitHeld<int>(
          2,
          (v, set) => Align(
            alignment: AlignmentDirectional.centerStart,
            child: FrostedWheelPicker<int>(
              semanticLabel: 'Guests',
              value: v,
              onChanged: set,
              width: 360,
              options: [
                for (var n = 1; n <= 12; n++)
                  FrostedSelectOption(n, Text('$n')),
              ],
            ),
          ),
        ),
      ],
    ),
    kitSection(
      'Raised',
      children: [
        Builder(
          builder: (context) => kitRow([
            FrostedButton.glass(
              onPressed: () => showFrostedDatePicker(
                context,
                initialDate: DateTime(2026, 11, 12),
                currentDate: kitToday,
              ),
              child: Text('Pick a date'),
            ),
            FrostedButton.glass(
              onPressed: () => showFrostedTimePicker(
                context,
                initialTime: const FrostedTime(hour: 18, minute: 0),
              ),
              child: Text('Pick a time'),
            ),
          ]),
        ),
      ],
    ),
  ],
);

/// A due date on its wheels.
Widget kitSpecimenDatePicker() => FrostedDatePicker(
  value: DateTime(2026, 10, 30),
  firstDate: DateTime(2026),
  lastDate: DateTime(2027, 12, 31),
  currentDate: DateTime(2026, 10, 28),
  onChanged: (_) {},
);

/// A reminder's time.
Widget kitSpecimenTimePicker() => FrostedTimePicker(
  value: const FrostedTime(hour: 9, minute: 30),
  onChanged: (_) {},
);

/// How many share a bill.
Widget kitSpecimenWheelPicker() => FrostedWheelPicker<int>(
  semanticLabel: 'Split between',
  options: [for (var n = 1; n <= 8; n++) FrostedSelectOption(n, Text('$n'))],
  value: 3,
  onChanged: (_) {},
);
