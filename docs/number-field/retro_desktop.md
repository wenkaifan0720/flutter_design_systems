# Number field in Retro Desktop

A number field takes a number, typed or changed in steps.

**Use it** for a quantity, such as the number of copies.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/retro_desktop.md) when a rough value will do.
- [Ruler picker](https://wenkaifan0720.github.io/flutter_design_systems/docs/ruler-picker/retro_desktop.md) for a value people look for on a scale, such as a weight.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/retro_desktop.md) for digits that are not an amount, such as a phone number.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Choose a quantity

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopNumberField(
            labelText: 'Copies',
            min: 1,
            max: 9,
            value: copies,
            onChanged: (value) => setState(() => copies = value),
          ),
          const SizedBox(height: 12),
          Text('Copies: $copies'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: CountCopies()),
  ),
);
```

## Parameters

- `labelText`: The label above it.
- `min`: The least number.
- `max`: The greatest number.
- `value`: The number.
- `onChanged`: Called with the new value; null disables it.

API: [RetroDesktopNumberField](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopNumberField-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the field is one Tab stop; in the others its buttons are stops too. Up and Down change the number by a step. In most design systems Page Up and Page Down change it by a larger one.
- **Screen readers.** It is read with its label and its number, which a screen reader can raise and lower.
- **Direction and type.** The number is written with the digits and signs of the reader’s language.
