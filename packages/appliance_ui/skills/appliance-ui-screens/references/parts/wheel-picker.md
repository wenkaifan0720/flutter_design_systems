# Wheel picker: `ApplianceKnob`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`ApplianceSelect`](select.md) for a list without such an order.
- [`ApplianceRulerPicker`](ruler-picker.md) for a number in a long range.
- [`ApplianceTimePicker`](time-picker.md) for a time of day.

## How it is made

`ApplianceKnob<T>(…)`

- `required List<ApplianceKnobOption<T>> options`: The options, in the order of the clock.
- `required T value`: The value of the chosen option.
- `required ValueChanged<T>? onChanged`: Called with the value the user chose; null disables it.
- `String? semanticLabel`: The name for a screen reader.
- `double diameter = 72`: The diameter of the knob, without the labels.
- `FocusNode? focusNode`: The focus node; null creates one.

Has to be true: `options.length > 1`.

## Its pieces

`ApplianceKnobOption<T>(…)`: An option of an `ApplianceKnob`.

- `required T value`: The value it stands for.
- `required Widget label`: The label beside the knob: a `Text` or any widget.

## Choose a day with a wheel

Choose a day in November.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ChooseDay extends StatefulWidget {
  const ChooseDay({super.key});
  @override
  State<ChooseDay> createState() => _ChooseDayState();
}

class _ChooseDayState extends State<ChooseDay> {
  int day = 12;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ApplianceKnob<int>(
            semanticLabel: 'Day in November',
            options: const [
              ApplianceKnobOption(value: 10, label: Text('10')),
              ApplianceKnobOption(value: 11, label: Text('11')),
              ApplianceKnobOption(value: 12, label: Text('12')),
              ApplianceKnobOption(value: 13, label: Text('13')),
              ApplianceKnobOption(value: 14, label: Text('14')),
            ],
            value: day,
            onChanged: (next) => setState(() => day = next),
          ),
          const SizedBox(height: 12),
          Text('November $day'),
        ],
      ),
    ),
  );
}
```
