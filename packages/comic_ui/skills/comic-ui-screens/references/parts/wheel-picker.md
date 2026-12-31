# Wheel picker: `ComicWheelPicker`

A wheel picker turns through a list of values, one step at a time.

**Use it** for a short list with an order people know, such as the days of the week.

**Use instead:**

- [`ComicSelect`](select.md) for a list without such an order.
- [`ComicRulerPicker`](ruler-picker.md) for a number in a long range.
- [`ComicTimePicker`](time-picker.md) for a time of day.

## How it is made

`ComicWheelPicker<T>(…)`

- `required String semanticLabel`: The name for a screen reader.
- `required List<T> values`: The values, in order.
- `required T value`: The chosen value, which must be one of `values`.
- `required String Function(T) labelOf`: The text of a value.
- `ValueChanged<T>? onChanged`: Called with the new value; null disables it.
- `double itemExtent = 44`: The height of a row.
- `int visible = 5`: How many rows it shows.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Has to be true: `visible > 0 && visible % 2 == 1`.

## Choose a day with a wheel

Choose a day in November.

```dart
import 'package:comic_ui/comic_ui.dart';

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
          ComicWheelPicker<int>(
            semanticLabel: 'Day in November',
            values: const [10, 11, 12, 13, 14],
            value: day,
            onChanged: (next) => setState(() => day = next),
            labelOf: (day) => '$day',
          ),
          const SizedBox(height: 12),
          Text('November $day'),
        ],
      ),
    ),
  );
}
```
