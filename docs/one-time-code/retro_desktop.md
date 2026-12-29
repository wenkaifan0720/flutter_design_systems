# One-time code in Retro Desktop

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/retro_desktop.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/retro_desktop.md) for a code whose length can differ.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Enter a code

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class EnterCode extends StatefulWidget {
  const EnterCode({super.key});

  @override
  State<EnterCode> createState() => _EnterCodeState();
}

class _EnterCodeState extends State<EnterCode> {
  int digits = 0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopInputOtp(
            labelText: 'Verification code',
            length: 4,
            onChanged: (value) => setState(() => digits = value.length),
          ),
          const SizedBox(height: 12),
          Text(digits == 4 ? 'Code complete' : 'Digits entered: $digits of 4'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: EnterCode()),
  ),
);
```

## Parameters

- `labelText`: Names the single code entry.
- `length`: Number of digits expected.
- `onChanged`: Receives the whole value after each edit.

API: [RetroDesktopInputOtp](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopInputOtp-class.html)

## Shared behaviour

- **Keyboard and focus.** The code is one field. Type or paste all of it at once; Backspace takes the last character back.
- **Screen readers.** It is read as one field with one name, not as a field for every box.
- **Direction and type.** The boxes run from left to right in every language, as codes are read.
