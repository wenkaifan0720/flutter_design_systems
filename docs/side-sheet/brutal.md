# Side sheet in Brutalism

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/brutal.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/brutal.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/brutal.md) for a question that has to be answered.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Inspect a file

```dart
import 'package:brutal_ui/brutal_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => BrutalButton(
    child: Text('File details'),
    onPressed: () => showBrutalSideSheet<void>(
      context: context,
      title: 'File details',
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `title`: The title of the sheet.
- `builder`: Builds the content of the sheet.
- `width`: The width of the sheet.
- `fromStart`: Whether the sheet comes from the left, or from the right in a right-to-left language.

API: [showBrutalSideSheet](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/showBrutalSideSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
