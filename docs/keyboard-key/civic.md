# Keyboard key in Civic

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Reset a counter

```dart
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/services.dart';

class ResetCounter extends StatefulWidget {
  const ResetCounter({super.key});
  @override
  State<ResetCounter> createState() => _ResetCounterState();
}

class _ResetCounterState extends State<ResetCounter> {
  int count = 0;

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.escape): () =>
          setState(() => count = 0),
    },
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        CivicButton.secondary(
          expand: false,
          onPressed: () => setState(() => count++),
          child: const Text('Count one'),
        ),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'Count: $count. Press '),
              const WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: CivicKbd('Esc', semanticLabel: 'Escape'),
              ),
              const TextSpan(text: ' to reset it.'),
            ],
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ResetCounter()),
  ),
);
```

## Parameters

- `label`: The key’s name, as it is printed on the key.
- `semanticLabel`: Says the key for a screen reader where its print says less (“Escape” for Esc).

API: [CivicKbd](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicKbd-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Count one and use Enter or Space to increment. The displayed key is a hint. Its Escape shortcut works while the button holds focus.
- **Screen readers.** Read the key label together with “Reset count”. The count appears after the hint.
- **Direction and type.** The key and its description follow reading order and can wrap at larger text sizes.
