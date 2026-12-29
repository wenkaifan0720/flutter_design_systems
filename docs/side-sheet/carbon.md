# Side sheet in IBM Carbon

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/carbon.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/carbon.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/carbon.md) for a question that has to be answered.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Inspect a file

```dart
import 'package:carbon_ui/carbon_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => CarbonButton(
    onPressed: () => showCarbonSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `context`: The context the sheet opens over.
- `builder`: Builds the content inside the sheet.
- `title`: Heading at the top of the panel.
- `footer`: Keys along the panel’s foot, the main one last.
- `edge`: Places the panel at the reading start or end (`CarbonSheetEdge`).
- `width`: Requested width of the open panel.

API: [showCarbonSideSheet](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/showCarbonSideSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
