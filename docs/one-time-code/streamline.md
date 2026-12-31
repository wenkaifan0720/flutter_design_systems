# One-time code in Streamline

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/streamline.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/streamline.md) for a code whose length can differ.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Enter a code

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineOtpField(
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
  const StreamlineApp(
    home: Center(child: EnterCode()),
  ),
);
```

## Parameters

- `length`: The number of digits.
- `controller`: The code; null creates a controller.
- `focusNode`: The focus node; null creates one.
- `onChanged`: Called when the code changes.
- `onCompleted`: Called with the complete code.
- `label`: The label above it.
- `helperText`: The help text under it.
- `errorText`: The error text under it, shown instead of `helperText`.
- `obscureText`: Whether the digits show as dots.
- `enabled`: Whether it can be used.
- `autofocus`: Whether it takes the focus when it first appears.
- `semanticLabel`: The name for a screen reader; null uses `label`.

API: [StreamlineOtpField](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineOtpField-class.html)

## Shared behaviour

- **Keyboard and focus.** The code is one field. Type or paste all of it at once; Backspace takes the last character back.
- **Screen readers.** It is read as one field with one name, not as a field for every box.
- **Direction and type.** The boxes run from left to right in every language, as codes are read.
