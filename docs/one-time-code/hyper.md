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

- `length`: The number of characters in the code.
- `controller`: The controller of the code. By default the field has its own.
- `focusNode`: The focus node of the field.
- `onChanged`: Called with the code as it changes.
- `onCompleted`: Called with the code when every place is filled.
- `labelText`: The label above the field.
- `helperText`: Help under the field.
- `errorText`: An error message under the field, which gets a red outline.
- `obscureText`: Whether to hide the characters.
- `enabled`: Whether the field can be used.
- `autofocus`: Whether it takes the focus when it appears.
- `semanticLabel`: The name of the field, for a screen reader. By default the label.
- `style`: The feel for the boxes: `corners` is how round they are.

API: [HyperOtpField](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperOtpField-class.html)

## Shared behaviour

- **Keyboard and focus.** The code is one field. Type or paste all of it at once; Backspace takes the last character back.
- **Screen readers.** It is read as one field with one name, not as a field for every box.
- **Direction and type.** The boxes run from left to right in every language, as codes are read.
