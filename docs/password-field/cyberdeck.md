# Password field in Cyberdeck

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/cyberdeck.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/cyberdeck.md) for anything that need not be hidden.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Check your typing

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckPasswordField(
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
  const CyberdeckApp(
    home: Center(child: CheckSecret()),
  ),
);
```

## Parameters

- `controller`: Text controller.
- `revealController`: Optional reveal state controller.
- `focusNode`: Optional focus node.
- `labelText`: Field label.
- `hintText`: Placeholder hint.
- `helperText`: Optional helper copy.
- `errorText`: Optional validation error message.
- `onChanged`: Called when text changes.
- `onSubmitted`: Called when submitted.
- `enabled`: Whether input is enabled.
- `autofocus`: Whether to take focus immediately.
- `style`: Overrides, over `CyberdeckThemeData.textFieldStyle`.

API: [CyberdeckPasswordField](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckPasswordField-class.html)

## Shared behaviour

- **Keyboard and focus.** Type in the field, then use Tab to reach the reveal action. Activate it again to conceal the word.
- **Screen readers.** The field has a password label and the reveal control has its own action name. Read the confirmation below without repeating the sample word.
- **Direction and type.** The field and its reveal action share the available width. Try a narrow page with RTL and larger type.
