# Colour picker: `RetroDesktopColorPicker`

A colour picker takes a colour and shows its hex code.

**Use it** for a colour people mix or match themselves, such as the colour of a label.

**Use instead:**

- [`RetroDesktopRadioGroup`](radio-group.md) for a few set colours.

## How it is made

`RetroDesktopColorPicker(…)`

- `RawColorController? controller`: Holds the colour.
- `Color? value`: The colour, without a `controller`; null starts with black.
- `ValueChanged<Color>? onChanged`: Called when the colour changes, but not when you give another `value`.
- `bool showAlpha = false`: Whether there is a slider for the opacity.
- `double areaHeight = 160`: The height of the area for the colour.

Has to be true: `controller == null || value == null`.

## Its pieces

`RawColorController(initial)`: Holds the colour of a picker, and keeps the hue when the colour is a grey.

- `Color initial = const Color(0xFF000000)`: A controller that starts with `initial`.

Used with it: [`RetroDesktopSurface`](page.md).

## Choose a colour

Change the hue, then the shade. The code below is the new colour in hexadecimal.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ChooseInk extends StatefulWidget {
  const ChooseInk({super.key});
  @override
  State<ChooseInk> createState() => _ChooseInkState();
}

class _ChooseInkState extends State<ChooseInk> {
  final color = RawColorController(const Color(0xff32628c));
  @override
  void dispose() {
    color.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RetroDesktopColorPicker(controller: color),
            const SizedBox(height: 12),
            ListenableBuilder(
              listenable: color,
              builder: (context, _) => Text(
                "Colour: #${(color.color.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase()}",
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
```
