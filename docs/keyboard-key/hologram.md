# Keyboard key in Hologram

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Reset a counter

`HologramKbd.shortcut` shows all keys of a shortcut in a row, and a screen reader reads them as one.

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

- `label`: The name of the key.
- `semanticLabel`: What a screen reader says instead of the label.
- `style`: Its style, over `HologramThemeData.kbdStyle`.

API: [HologramKbd](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramKbd-class.html)

## Shared behaviour

- **Keyboard and focus.** The label takes no focus. The shortcut itself is the app’s to set up.
- **Screen readers.** Put the name of the command beside the key, so that the two are read together.
- **Direction and type.** The key is beside its command in reading order.
