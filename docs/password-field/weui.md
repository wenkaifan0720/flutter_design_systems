# Password field in WeUI

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/weui.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/weui.md) for anything that need not be hidden.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Check your typing

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WePasswordField(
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
  const WeApp(
    home: Center(child: CheckSecret()),
  ),
);
```

## Parameters

- `controller`: Its text; its own when null.
- `focusNode`: Its focus; its own when null.
- `labelText`: Its name, before what is in it.
- `hintText`: Words in the empty field.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `onChanged`: Called with the text as it changes.
- `onSubmitted`: Called with the text on Enter.
- `enabled`: Whether it can be used.
- `autofocus`: Whether it takes the focus when the page opens.
- `hideOnBlur`: Whether the letters are dots again when the field loses the focus.
- `textInputAction`: The key at the corner of the on-screen keyboard.
- `autofillHints`: What a password manager may fill in; take `AutofillHints.newPassword` where an account is made.
- `required`: Whether it has to be filled in.
- `semanticLabel`: Its name for a screen reader, where no `labelText` shows one.

API: [WePasswordField](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WePasswordField-class.html)

## Shared behaviour

- **Keyboard and focus.** Type in the field, then use Tab to reach the reveal action. Activate it again to conceal the word.
- **Screen readers.** The field has a password label and the reveal control has its own action name. Read the confirmation below without repeating the sample word.
- **Direction and type.** The field and its reveal action share the available width. Try a narrow page with RTL and larger type.
