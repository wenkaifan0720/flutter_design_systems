# Password field in HyperOS

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/hyper.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/hyper.md) for anything that need not be hidden.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Check your typing

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        HyperPasswordField(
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
  const HyperApp(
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
- `errorText`: An error message under the field, which gets a red outline.
- `onChanged`: Called with the text as it changes.
- `onSubmitted`: Called when the keyboard's action key is pressed.
- `enabled`: Whether the field can be used.
- `autofocus`: Whether it takes the focus when it appears.
- `hideOnBlur`: Whether to hide the password again when you leave the field.
- `textInputAction`: The action key on a phone's keyboard.
- `autofillHints`: What a password manager may fill in, such as `AutofillHints.newPassword`.
- `style`: The levers for this field: `corners` is how round it is, and `accent` colours the line round it while you type.

API: [HyperPasswordField](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperPasswordField-class.html)

## Shared behaviour

- **Keyboard and focus.** Type in the field, then use Tab to reach the reveal action. Activate it again to conceal the word.
- **Screen readers.** The field has a password label and the reveal control has its own action name. Read the confirmation below without repeating the sample word.
- **Direction and type.** The field and its reveal action share the available width. Try a narrow page with RTL and larger type.
