# Number field: `StudioStepper`

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [`StudioFader`](slider.md) when a rough value will do.
- [`StudioRulerPicker`](ruler-picker.md) for a value people look for on a scale, such as a weight.

## How it is made

`StudioStepper(…)`

- `required int value`: The number.
- `required ValueChanged<int>? onChanged`: Called with the new number; null disables it.
- `int min = 0`: The least number.
- `int max = 99`: The largest number.
- `int step = 1`: How much a button changes it.
- `String? semanticLabel`: The name for a screen reader.
- `String Function(int)? format`: Writes the number; null writes it in the user's language.
- `String? decreaseLabel`: The name of the button for less, for a screen reader; null uses `StudioLocalizations.stepperDecreaseLabel`, "Fewer".
- `String? increaseLabel`: The name of the button for more, for a screen reader; null uses `StudioLocalizations.stepperIncreaseLabel`, "More".
- `String? errorText`: The error text under it.
- `Widget? error`: A widget in place of `errorText`.

## Choose a quantity

Start with two copies. Add a copy, then lower the count to one and try to decrease it again.

```dart
import 'package:studio_ui/studio_ui.dart';

class CountCopies extends StatefulWidget {
  const CountCopies({super.key});

  @override
  State<CountCopies> createState() => _CountCopiesState();
}

class _CountCopiesState extends State<CountCopies> {
  int copies = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StudioStepper(
          semanticLabel: 'Copies',
          min: 1,
          max: 9,
          value: copies,
          onChanged: (value) => setState(() => copies = value),
        ),
        const SizedBox(height: 12),
        Text('Copies: $copies'),
      ],
    ),
  );
}
```
