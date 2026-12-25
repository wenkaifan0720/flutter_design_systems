# One-time code in Comic

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/comic.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/comic.md) for a code whose length can differ.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Enter a code

```dart
import 'package:comic_ui/comic_ui.dart';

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
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ComicInputOtp(
          labelText: 'Verification code',
          length: 4,
          onChanged: (value) => setState(() => digits = value.length),
        ),
        const SizedBox(height: 12),
        Text(digits == 4 ? 'Code complete' : 'Digits entered: $digits of 4'),
      ],
    ),
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: EnterCode()),
  ),
);
```

## Parameters

- `labelText`: Names the single code entry.
- `length`: Number of digits expected.
- `onChanged`: Receives the whole value after each edit.

API: [ComicInputOtp](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicInputOtp-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the code input. Type the digits together and use Backspace to edit.
- **Screen readers.** The input is named “Verification code”. Read the status beneath it to check how many digits are present.
- **Direction and type.** The code is a sequence with a fixed order. Compare its display in both directions, especially after enlarging the text.
