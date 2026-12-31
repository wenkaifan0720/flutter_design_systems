# Resizable panels in Terminal

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [Side sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/side-sheet/terminal.md) for details that come and go.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/terminal.md) for one view at a time.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Resize the panes

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: TermSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: ResizePanes()),
  ),
);
```

## Parameters

- `first`: What is at the start, or at the top.
- `second`: What is at the end, or at the bottom.
- `fraction`: The share of `first`, if you keep it yourself; null leaves that to the view.
- `initialFraction`: The share of `first` that it begins with, for a view without `fraction`.
- `onChanged`: Called with the new share of `first`.
- `minFirst`: The least size of `first`, in logical pixels.
- `minSecond`: The least size of `second`, in logical pixels.

API: [TermSplitView](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermSplitView-class.html)

## Shared behaviour

- **Keyboard and focus.** The divider is a Tab stop. The arrow keys move it by a step. Enter folds the first pane away and brings it back.
- **Screen readers.** The divider is read as a slider, with a name and its value.
- **Direction and type.** The first pane stands at the reading start, on the right in right-to-left text.
