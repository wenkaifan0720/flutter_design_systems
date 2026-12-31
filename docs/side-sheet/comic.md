# Side sheet in Comic

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/comic.md) on a phone.
- [Resizable panels](https://wenkaifan0720.github.io/flutter_design_systems/docs/resizable-panels/comic.md) for two views that are always open.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/comic.md) for a question that has to be answered.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Inspect a file

```dart
import 'package:comic_ui/comic_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => ComicButton(
    child: Text('File details'),
    onPressed: () => showComicSheet<void>(
      context,
      builder: (_) => const ComicSheet(
        title: Text('File details'),
        child: Text('Owner: Mara Chen\nLast edited: 14 June'),
      ),
    ),
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: InspectFile()),
  ),
);
```

## Parameters

- `title`: The title.
- `child`: The content.
- `onClose`: Called when the close button is pressed; it closes the sheet when null.

API: [ComicSheet](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicSheet-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the panel as it opens, and back to where it was as it closes. Escape closes it.
- **Screen readers.** Give the panel a name or a heading, which is read as it opens. The page behind is left out until it closes.
- **Direction and type.** The panel comes from the reading end unless you choose the other side.
