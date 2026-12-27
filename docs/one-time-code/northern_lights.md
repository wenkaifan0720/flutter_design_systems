# One-time code in Northern Lights

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/northern_lights.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/northern_lights.md) for a code whose length can differ.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Enter a code

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraOtpField(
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
  const AuroraApp(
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
- `errorText`: An error message under the field. The outline turns red.
- `obscureText`: Whether to hide the characters.
- `enabled`: Whether the field can be used.
- `autofocus`: Whether it takes the focus when it appears.
- `semanticLabel`: The name of the field, for a screen reader. By default the label.

API: [AuroraOtpField](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraOtpField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the code input. Type the digits together and use Backspace to edit.
- **Screen readers.** The input is named “Verification code”. Read the status beneath it to check how many digits are present.
- **Direction and type.** The code is a sequence with a fixed order. Compare its display in both directions, especially after enlarging the text.
