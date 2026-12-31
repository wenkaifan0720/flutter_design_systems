# Side sheet in Civic

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/civic.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/civic.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/civic.md) for a question that has to be answered.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Inspect a file

The focus moves into the sheet as it opens; Escape or Close shuts it and the focus goes back to File details.

```dart
import 'package:civic_ui/civic_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => CivicButton.secondary(
    expand: false,
    onPressed: () => showCivicSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (context) =>
          const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `context`: A context inside the app, below its navigator.
- `builder`: Builds the content of the sheet.
- `title`: The title of the sheet.
- `actions`: The buttons at the bottom of the sheet.
- `edge`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `width`: The width of the sheet.

API: [showCivicSideSheet](https://pub.dev/documentation/civic_ui/latest/civic_ui/showCivicSideSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
