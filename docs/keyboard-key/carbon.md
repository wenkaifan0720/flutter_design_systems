# Keyboard key in IBM Carbon

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Reset a counter

```dart
import 'package:carbon_ui/carbon_ui.dart';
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
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {reset: () => setState(() => count = 0)},
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CarbonButton(
          onPressed: () => setState(() => count++),
          child: const Text('Count one'),
        ),
        const SizedBox(height: 12),
        const Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [CarbonKbd(Text('Esc')), Text('Reset count')],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: ResetCounter()),
  ),
);
```

## Parameters

- `label`: What is printed on the cap (a `Text` takes the small body text style with tabular figures).
- `semanticLabel`: What a screen reader says for it; null, `label`.
- `style`: Overrides, over `CarbonThemeData.kbdStyle`: the cap's fill (`RawStyle.backgroundColor`), its line (`RawStyle.side`, else `RawStyle.sideColor`), its outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`), `RawStyle.shadows`, its padding (`RawStyle.padding`), its size (26 square at least of its own) and its figure (`RawStyle.foregroundColor`, `RawStyle.textStyle`).

API: [CarbonKbd](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonKbd-class.html)

## Shared behaviour

- **Keyboard and focus.** The label takes no focus. The shortcut itself is the app’s to set up.
- **Screen readers.** Put the name of the command beside the key, so that the two are read together.
- **Direction and type.** The key stands beside its command in reading order.
