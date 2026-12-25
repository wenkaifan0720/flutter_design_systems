# Password field in Retro Desktop

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code/retro_desktop.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/retro_desktop.md) for anything that need not be hidden.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Check your typing

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopPasswordField(
            labelText: 'Sample password',
            onChanged: (value) => setState(() => entered = value.isNotEmpty),
          ),
          const SizedBox(height: 12),
          Text(entered ? 'Sample entered' : 'Enter a sample word'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: CheckSecret()),
  ),
);
```

## Parameters

- `labelText`: Identifies the password even when the entry is concealed.
- `onChanged`: Updates the confirmation when the entry becomes empty or nonempty.

API: [RetroDesktopPasswordField](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopPasswordField-class.html)

## Shared behaviour

- **Keyboard and focus.** Type in the field, then use Tab to reach the reveal action. Activate it again to conceal the word.
- **Screen readers.** The field has a password label and the reveal control has its own action name. Read the confirmation below without repeating the sample word.
- **Direction and type.** The field and its reveal action share the available width. Try a narrow page with RTL and larger type.
