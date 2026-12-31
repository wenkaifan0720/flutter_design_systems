# Side sheet in Fluent

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/fluent2.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/fluent2.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/fluent2.md) for a question that has to be answered.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Inspect a file

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => Fluent2Button(
    onPressed: () => showFluent2Sheet<void>(
      context,
      builder: (_, close) => Fluent2Sheet(
        title: Text('File details'),
        onClose: close,
        child: const Text('Owner: Mara Chen\nLast edited: 14 June'),
      ),
    ),
    child: Text('File details'),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `title`: The title.
- `child`: The content.
- `onClose`: Called when the close button is pressed; when null, it closes the panel.

API: [Fluent2Sheet](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Sheet-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
