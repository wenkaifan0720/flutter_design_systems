# Password field in IBM Carbon

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/carbon.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/carbon.md) for anything that need not be hidden.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Check your typing

```dart
import 'package:carbon_ui/carbon_ui.dart';

class CheckSecret extends StatefulWidget {
  const CheckSecret({super.key});

  @override
  State<CheckSecret> createState() => _CheckSecretState();
}

class _CheckSecretState extends State<CheckSecret> {
  bool entered = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CarbonPasswordField(
          labelText: 'Sample password',
          onChanged: (value) => setState(() => entered = value.isNotEmpty),
        ),
        const SizedBox(height: 12),
        Text(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: CheckSecret()),
  ),
);
```

## Parameters

- `controller`: Controls the text; the field keeps its own when null.
- `focusNode`: Its focus node.
- `labelText`: The label above the field.
- `label`: What the field is, drawn over it in place of `labelText`.
- `hintText`: The hint shown while the field is empty.
- `hint`: Shown while it is empty, in place of `hintText`.
- `helperText`: Help under it.
- `helper`: Help under it, in place of `helperText`.
- `errorText`: What is wrong, under it.
- `error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `onChanged`: Called when the text changes.
- `onSubmitted`: Called when the reader submits.
- `validator`: Checks the text in a `RawForm`.
- `enabled`: Whether it takes input.
- `autofillHints`: What autofill may offer.
- `style`: Overrides, over `CarbonThemeData.textFieldStyle`, as `CarbonTextField.style` reads them: the eye at its end takes its icon colour and size.

API: [CarbonPasswordField](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonPasswordField-class.html)

## Shared behaviour

- **Keyboard and focus.** Type in the field, then use Tab to reach the reveal action. Activate it again to conceal the word.
- **Screen readers.** The field has a password label and the reveal control has its own action name. Read the confirmation below without repeating the sample word.
- **Direction and type.** The field and its reveal action share the available width. Try a narrow page with RTL and larger type.
