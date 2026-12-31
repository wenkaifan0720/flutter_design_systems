# Tree view: `PixelTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`PixelBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`PixelAccordion`](accordion.md) for a single level.
- [`PixelNavigationRail`](navigation-drawer.md) for the main places of an app.

## How it is made

`PixelTree<T>(…)`

- `required PixelTreeController<T> controller`: The items, and which of them are open and selected.
- `required String Function(T) labelOf`: The label of an item.
- `Widget? Function(T, {required bool expanded})? iconOf`: Builds the icon of an item, given whether it is open; null for none.
- `ValueChanged<T>? onActivate`: Called when an item is opened with Enter, or when one with nothing inside is pressed.
- `String? semanticLabel`: The name for a screen reader.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = PixelTreeController<String>(
    roots: const ['Files'],
    childrenOf: (folder) =>
        folder == 'Files' ? const ['Notes', 'Maps'] : const [],
  );

  @override
  void dispose() {
    folders.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: PixelTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
