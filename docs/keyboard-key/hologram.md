# Keyboard key in Hologram

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Reset a counter

`HologramKbd.shortcut` sets a whole shortcut's keys in a row, said as one shortcut.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:flutter/services.dart';

class ResetCounter extends StatefulWidget {
  const ResetCounter({super.key});

  @override
  State<ResetCounter> createState() => _ResetCounterState();
}

class _ResetCounterState extends State<ResetCounter> {
  static const reset = SingleActivator(LogicalKeyboardKey.escape);
  int count = 0;

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {reset: () => setState(() => count = 0)},
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HologramButton(
          onPressed: () => setState(() => count++),
          child: const Text('Count one'),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            HologramKbd.shortcut(context, reset),
            const Text('Reset count'),
          ],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: ResetCounter()),
  ),
);
```

## Parameters

- `label`: The key's words.
- `semanticLabel`: What a screen reader says in place of the label.
- `style`: Overrides, over `HologramThemeData.kbdStyle`.

API: [HologramKbd](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramKbd-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Count one and use Enter or Space to increment. The displayed key is a hint. Its Escape shortcut works while the button holds focus.
- **Screen readers.** Read the key label together with “Reset count”. The count appears after the hint.
- **Direction and type.** The key and its description follow reading order and can wrap at larger text sizes.
