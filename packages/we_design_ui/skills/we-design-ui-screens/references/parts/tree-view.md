# Tree view: `WeTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`WeBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`WeAccordion`](accordion.md) for a single level.
- [`WeNavigationRail`](navigation-drawer.md) for the main places of an app.

## How it is made

`WeTree<T>(…)`

- `required WeTreeController<T> controller`: The items, and which of them are open and selected.
- `required String Function(T) labelOf`: The label of an item.
- `Widget? Function(T, {required bool expanded})? iconOf`: Returns the icon of an item, such as an open folder when it is `expanded`; null for none.
- `ValueChanged<T>? onActivate`: Called when an item is opened: with Enter, or with a press on one without rows in it.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`WeListGroup`](grouped-list.md).

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = WeTreeController<String>(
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
      child: WeListGroup(
        children: [
          WeTree<String>(
            semanticLabel: 'Folders',
            controller: folders,
            labelOf: (folder) => folder,
          ),
        ],
      ),
    ),
  );
}
```
