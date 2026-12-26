# Password field in Liquid Glass

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/liquid_glass.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/liquid_glass.md) for anything that need not be hidden.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Check your typing

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassPasswordField(
          semanticLabel: 'Sample password',
          hintText: 'Password',
          onChanged: (value) => setState(() => entered = value.isNotEmpty),
        ),
        const SizedBox(height: 12),
        Text(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: CheckSecret()),
  ),
);
```

## Parameters

- `onChanged`: Called on every change of the password.
- `onSubmitted`: Called by the keyboard's action key.
- `hintText`: Words shown while it is empty.
- `hideOnBlur`: Whether a password that shows hides again when the field is left.
- `error`: What was wrong with the password: the field empties and says so under it until a character is typed.
- `autofillHints`: What the platform's autofill may put in it.
- `semanticLabel`: What a screen reader calls the field.

API: [GlassPasswordField](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassPasswordField-class.html)

## Shared behaviour

- **Keyboard and focus.** Type in the field, then use Tab to reach the reveal action. Activate it again to conceal the word.
- **Screen readers.** The field has a password label and the reveal control has its own action name. Read the confirmation below without repeating the sample word.
- **Direction and type.** The field and its reveal action share the available width. Try a narrow page with RTL and larger type.
