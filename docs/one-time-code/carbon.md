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

- `length`: How many figures.
- `controller`: Holds the figures; the field keeps its own when null.
- `focusNode`: Its focus node.
- `onChanged`: Called as the figures change.
- `onCompleted`: Called once every box holds a figure.
- `errorText`: What is wrong with the code, under the boxes, each drawn in the error colour; null: nothing.
- `error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `obscureText`: Whether the figures show as dots.
- `enabled`: Whether it takes input.
- `autofocus`: Whether it takes focus when it first appears.
- `semanticLabel`: What a screen reader calls it; null reads `RawWidgetsLocalizations.oneTimeCodeLabel`, "One-time code" in English, in the app's language.
- `style`: Overrides, over `CarbonThemeData.otpFieldStyle` (then `CarbonThemeData.textFieldStyle`), for each box's state (the one the next figure goes in focused): its fill, overlay, line, outline, shadows, padding and size (44 by 52 of its own), as `CarbonTextField.style` reads them, and the figure's text (`RawStyle.foregroundColor`, `RawStyle.textStyle`).

API: [CarbonOtpField](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonOtpField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the code input. Type the digits together and use Backspace to edit.
- **Screen readers.** The input is named “Verification code”. Read the status beneath it to check how many digits are present.
- **Direction and type.** The code is a sequence with a fixed order. Compare its display in both directions, especially after enlarging the text.
