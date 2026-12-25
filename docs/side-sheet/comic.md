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

- `title`: Heading inside the sheet.
- `child`: Details shown below the heading.
- `onClose`: Handles the close button.

API: [ComicSheet](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicSheet-class.html)

## Shared behaviour

- **Keyboard and focus.** Activate the opener with Enter. Tab through the panel and dismiss it with its close action or Escape.
- **Screen readers.** Read the heading, owner and last edit inside the panel. After dismissal, check where focus returns.
- **Direction and type.** The panel opens from the reading end by default. Try the phone width with larger text to see how much room the details take.
