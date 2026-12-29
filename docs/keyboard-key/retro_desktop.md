# Keyboard key in Retro Desktop

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Reset a counter

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;

class ResetCounter extends StatefulWidget {
  const ResetCounter({super.key});

  @override
  State<ResetCounter> createState() => _ResetCounterState();
}

class _ResetCounterState extends State<ResetCounter> {
  static const reset = SingleActivator(LogicalKeyboardKey.escape);
  int count = 0;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: CallbackShortcuts(
      bindings: {reset: () => setState(() => count = 0)},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopButton(
            Text('Count one'),
            onPressed: () => setState(() => count++),
          ),
          const SizedBox(height: 12),
          const Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [RetroDesktopKbd('Esc'), Text('Reset count')],
          ),
          const SizedBox(height: 12),
          Text('Count: $count'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ResetCounter()),
  ),
);
```

## Parameters

- `keys`: Escape key shown beside the reset command.

API: [RetroDesktopKbd](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopKbd-class.html)

## Shared behaviour

- **Keyboard and focus.** The label takes no focus. The shortcut itself is the app’s to set up.
- **Screen readers.** Put the name of the command beside the key, so that the two are read together.
- **Direction and type.** The key stands beside its command in reading order.
