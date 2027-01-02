# Password field in Pixel

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/pixel_art.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/pixel_art.md) for anything that need not be hidden.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Check your typing

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class CheckSecret extends StatefulWidget {
  const CheckSecret({super.key});

  @override
  State<CheckSecret> createState() => _CheckSecretState();
}

class _CheckSecretState extends State<CheckSecret> {
  bool entered = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PixelPasswordField(
          labelText: 'Sample password',
          onChanged: (value) => setState(() => entered = value.isNotEmpty),
        ),
        const PixelGapY(6),
        PixelText(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: CheckSecret()),
  ),
);
```

## Parameters

- `labelText`: The label above it.
- `onChanged`: Called with the text when it changes.
- `helperText`: The help text under it.
- `errorText`: The error text under it.

API: [PixelPasswordField](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelPasswordField-class.html)

## Shared behaviour

- **Keyboard and focus.** The button that shows the password is a Tab stop after the field. The caret keeps its place as the words are shown and hidden. In Fluent on Windows they show only while the button or Alt and F8 are held, so the button is no Tab stop there, and it goes when the focus leaves the field.
- **Screen readers.** It is read as a password field, and its letters aren’t while they are hidden. The button is read by what it does.
- **Direction and type.** The button is at the reading end of the field.
