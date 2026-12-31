# One-time code in IBM Carbon

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/carbon.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/carbon.md) for a code whose length can differ.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Enter a code

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonOtpField(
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
  const CarbonApp(
    home: Center(child: EnterCode()),
  ),
);
```

## Parameters

- `length`: How many digits the code has.
- `controller`: The controller; null creates one.
- `focusNode`: The focus node; null creates one.
- `onChanged`: Called with the digits typed so far.
- `onCompleted`: Called with the code once every box is filled.
- `errorText`: The error text under it; the boxes get a red border.
- `error`: The error text under it, in place of `errorText`.
- `obscureText`: Whether the digits are hidden, as a password is.
- `enabled`: Whether it can be used.
- `autofocus`: Whether it takes the focus when it first appears.
- `semanticLabel`: The name for a screen reader; `RawWidgetsLocalizations.oneTimeCodeLabel` when null.
- `style`: The style of a box, over `CarbonThemeData.otpFieldStyle` and `CarbonThemeData.textFieldStyle`.

API: [CarbonOtpField](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonOtpField-class.html)

## Shared behaviour

- **Keyboard and focus.** The code is one field. Type or paste all of it at once; Backspace takes the last character back.
- **Screen readers.** It is read as one field with one name, not as a field for every box.
- **Direction and type.** The boxes run from left to right in every language, as codes are read.
