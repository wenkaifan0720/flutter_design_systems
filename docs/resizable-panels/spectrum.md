# Resizable panels in Adobe Spectrum

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/spectrum.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/spectrum.md) for one view at a time.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Resize the panes

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: SpectrumSplitView(
        semanticLabel: 'Files and notes',
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: The pane at the start or at the top.
- `second`: The other pane.
- `axis`: Whether the panes are side by side or below each other.
- `fraction`: The share of the first pane, from 0 to 1; when null, the widget keeps it itself.
- `initialFraction`: The share of the first pane at the beginning, when `fraction` is null.
- `onChanged`: Called with the new share while the line is moved.
- `minFirst`: The least width or height of the first pane.
- `minSecond`: The least width or height of the second pane.
- `semanticLabel`: The name of the line for a screen reader.

API: [SpectrumSplitView](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
