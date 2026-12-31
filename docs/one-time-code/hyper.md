# One-time code in HyperOS

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/hyper.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/hyper.md) for a code whose length can differ.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Enter a code

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HyperOtpField(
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
  const HyperApp(
    home: Center(child: EnterCode()),
  ),
);
```

## Parameters

- `length`: How many characters the code has.
- `controller`: The controller of the code; null creates one.
- `focusNode`: The focus node; null creates one.
- `onChanged`: Called with the code so far when it changes.
- `onCompleted`: Called with the code when it is complete.
- `labelText`: The label above it.
- `helperText`: The help text under it.
- `errorText`: The error text under it, in place of `helperText`.
- `obscureText`: Whether dots replace the characters.
- `enabled`: Whether it can be used.
- `autofocus`: Whether it takes the focus when it first appears.
- `semanticLabel`: The name for a screen reader, if there is no `labelText`.
- `style`: Its style, over `HyperThemeData.textFieldStyle`: the background, the outline of the box that is being filled, the text and the corners.

API: [HyperOtpField](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperOtpField-class.html)

## Shared behaviour

- **Keyboard and focus.** The code is one field. Type or paste all of it at once; Backspace takes the last character back.
- **Screen readers.** It is read as one field with one name, not as a field for every box.
- **Direction and type.** The boxes run from left to right in every language, as codes are read.
