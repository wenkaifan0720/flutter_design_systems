# One-time code in Sketch

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/sketch.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/sketch.md) for a code whose length can differ.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Enter a code

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchOtpField(
          semanticLabel: 'Verification code',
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
  const SketchApp(
    home: Center(child: EnterCode()),
  ),
);
```

## Parameters

- `length`: How many figures.
- `controller`: Holds the figures; the field keeps its own when null.
- `focusNode`: Its focus node.
- `onChanged`: Called as the figures change.
- `onCompleted`: Called once every box holds a figure.
- `error`: The error widget to display for an invalid code.
- `obscureText`: Whether the figures show as dots.
- `enabled`: Whether it takes input.
- `autofocus`: Whether it takes focus when it first appears.
- `semanticLabel`: What a screen reader calls it; "One-time code" when null.

API: [SketchOtpField](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchOtpField-class.html)

## Shared behaviour

- **Keyboard and focus.** The code is one field. Type or paste all of it at once; Backspace takes the last character back.
- **Screen readers.** It is read as one field with one name, not as a field for every box.
- **Direction and type.** The boxes run from left to right in every language, as codes are read.
