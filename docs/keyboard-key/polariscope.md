# Keyboard key in Polariscope

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Reset a counter

```dart
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeButton(
          onPressed: () => setState(() => count++),
          child: const Text('Count one'),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [const PolariscopeKbd('Esc'), const Text('Reset count')],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: ResetCounter()),
  ),
);
```

## Parameters

- `label`: The name of the key.
- `semanticLabel`: The name for a screen reader, as "Control"; null uses `label`.
- `style`: Its style, over `PolariscopeThemeData.kbdStyle`.

API: [PolariscopeKbd](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeKbd-class.html)

## Shared behaviour

- **Keyboard and focus.** The label takes no focus. The shortcut itself is the app’s to set up.
- **Screen readers.** Put the name of the command beside the key, so that the two are read together.
- **Direction and type.** The key stands beside its command in reading order.
