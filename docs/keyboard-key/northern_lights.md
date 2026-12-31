# Keyboard key in Northern Lights

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Reset a counter

```dart
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraButton(
          onPressed: () => setState(() => count++),
          child: const Text('Count one'),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [const AuroraKbd('Esc'), const Text('Reset count')],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}

void main() => runApp(
  const AuroraApp(
    home: Center(child: ResetCounter()),
  ),
);
```

## Parameters

- `label`: What is on the key.
- `semanticLabel`: The name for a screen reader, if `label` is a symbol.

API: [AuroraKbd](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraKbd-class.html)

## Shared behaviour

- **Keyboard and focus.** The label takes no focus. The shortcut itself is the app’s to set up.
- **Screen readers.** Put the name of the command beside the key, so that the two are read together.
- **Direction and type.** The key stands beside its command in reading order.
