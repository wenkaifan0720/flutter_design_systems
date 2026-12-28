# One-time code in Ant Design

A one-time code field takes a code of a known length, with a place for each character.

**Use it** for a code from a message or an app that confirms who is signing in.

**Use instead:**

- [Password field](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/ant.md) for a secret people keep.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/ant.md) for a code whose length can differ.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Enter a code

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntOtp(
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
  const AntApp(
    home: Center(child: EnterCode()),
  ),
);
```

## Parameters

- `length`: How many characters the code has.
- `controller`: Its text; its own when null.
- `onChanged`: Called with the code so far as it changes.
- `onCompleted`: Called with the code once it is whole.
- `labelText`: Its name, over it.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `obscureText`: Whether dots stand for the characters.
- `enabled`: Whether it can be used.
- `semanticLabel`: What a screen reader calls it, where no `labelText` shows a name.

API: [AntOtp](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntOtp-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the code input. Type the digits together and use Backspace to edit.
- **Screen readers.** The input is named “Verification code”. Read the status beneath it to check how many digits are present.
- **Direction and type.** The code is a sequence with a fixed order. Compare its display in both directions, especially after enlarging the text.
