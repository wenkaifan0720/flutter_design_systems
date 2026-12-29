# Side sheet in Ant Design

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/ant.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/ant.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/ant.md) for a question that has to be answered.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Inspect a file

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => AntButton(
    onPressed: () => showAntDrawer<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `context`: The context of the page it opens over.
- `builder`: Builds what is in it.
- `title`: Its name, at the top.
- `extra`: What stands at the end of the title: a button.
- `footer`: What stands at its foot and does not scroll.
- `edge`: The edge of the window it comes from.
- `width`: How wide it is on a computer.
- `barrierDismissible`: Whether a press outside closes it.

API: [showAntDrawer](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/showAntDrawer.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
