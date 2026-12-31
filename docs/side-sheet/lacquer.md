# Side sheet in Art Deco

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/lacquer.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/lacquer.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/lacquer.md) for a question that has to be answered.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Inspect a file

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => LacquerButton(
    onPressed: () => showLacquerSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `context`: A context inside the app, below its navigator.
- `builder`: Builds the content of the sheet.
- `title`: The title of the sheet.
- `footer`: The buttons at the bottom of the sheet.
- `edge`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `width`: The width of the sheet.

API: [showLacquerSideSheet](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/showLacquerSideSheet.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
