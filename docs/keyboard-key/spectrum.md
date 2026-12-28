# Keyboard key in Adobe Spectrum

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Reset a counter

```dart
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumButton(
          onPressed: () => setState(() => count++),
          child: const Text('Count one'),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: const [
            SpectrumKbd(label: 'Esc'),
            Text('Reset count'),
          ],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: ResetCounter()),
  ),
);
```

## Parameters

API: [SpectrumKbd](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumKbd-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Count one and use Enter or Space to increment. The displayed key is a hint. Its Escape shortcut works while the button holds focus.
- **Screen readers.** Read the key label together with “Reset count”. The count appears after the hint.
- **Direction and type.** The key and its description follow reading order and can wrap at larger text sizes.
