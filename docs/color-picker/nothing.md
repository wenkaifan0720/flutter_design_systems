# Color picker in Nothing OS

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/nothing.md) for a few set colours.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Choose a colour

```dart
import 'package:nothing_ui/nothing_ui.dart';

class ChooseInk extends StatefulWidget {
  const ChooseInk({super.key});
  @override
  State<ChooseInk> createState() => _ChooseInkState();
}

class _ChooseInkState extends State<ChooseInk> {
  Color color = const Color(0xff32628c);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: SingleChildScrollView(
      // The picker writes the chosen colour's hex beside its swatch.
      child: NothingColorPicker(
        value: color,
        onChanged: (next) => setState(() => color = next),
      ),
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: ChooseInk()),
  ),
);
```

## Parameters

- `value`: The current colour.
- `onChanged`: Called with the new colour as it changes.
- `showAlpha`: Whether to show a strip for the opacity.

API: [NothingColorPicker](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingColorPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Each control is a Tab stop. The arrow keys move it by a step, with Shift by ten.
- **Screen readers.** Each control is read with its name and its value.
- **Direction and type.** The hexadecimal code is written from left to right in every language.
