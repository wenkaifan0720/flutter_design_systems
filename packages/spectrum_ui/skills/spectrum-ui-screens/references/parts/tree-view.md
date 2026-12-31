# Tree view: `SpectrumTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`SpectrumBreadcrumbs`](breadcrumbs.md) for the way back from one page.
- [`SpectrumAccordion`](accordion.md) for a single level.
- [`SpectrumSideNavigation`](navigation-drawer.md) for the main places of an app.

## How it is made

`SpectrumTree<T>(…)`

- `required SpectrumTreeController<T> controller`: The items, and which of them are open and selected.
- `required String Function(T) labelOf`: The label of an item.
- `Widget? Function(T, {required bool expanded})? iconOf`: The icon of an item; null for none.
- `ValueChanged<T>? onActivate`: Called when an item without items inside it is pressed, and for any item with Enter.
- `String? semanticLabel`: The name for a screen reader.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = SpectrumTreeController<String>(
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
      child: SpectrumTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
