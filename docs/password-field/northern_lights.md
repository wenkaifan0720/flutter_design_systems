# Password field in Northern Lights

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/northern_lights.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/northern_lights.md) for anything that need not be hidden.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Check your typing

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraPasswordField(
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
  const AuroraApp(
    home: Center(child: CheckSecret()),
  ),
);
```

## Parameters

- `controller`: The controller of the text. By default the field has its own.
- `focusNode`: The focus node of the field.
- `labelText`: The label above the field.
- `hintText`: The hint in an empty field.
- `helperText`: Help under the field.
- `errorText`: An error message under the field. The outline turns red.
- `onChanged`: Called with the text as it changes.
- `onSubmitted`: Called when the keyboard's action key is pressed.
- `enabled`: Whether the field can be used.
- `autofocus`: Whether it takes the focus when it appears.
- `hideOnBlur`: Whether to hide the password again when you leave the field.
- `textInputAction`: The action key on a phone's keyboard.
- `autofillHints`: What a password manager may fill in, such as `AutofillHints.newPassword`.

API: [AuroraPasswordField](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraPasswordField-class.html)

## Shared behaviour

- **Keyboard and focus.** Type in the field, then use Tab to reach the reveal action. Activate it again to conceal the word.
- **Screen readers.** The field has a password label and the reveal control has its own action name. Read the confirmation below without repeating the sample word.
- **Direction and type.** The field and its reveal action share the available width. Try a narrow page with RTL and larger type.
