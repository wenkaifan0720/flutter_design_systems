# Tree view: `PolariscopeTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`PolariscopeBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`PolariscopeAccordion`](accordion.md) for a single level.
- [`PolariscopeNavigationRail`](navigation-drawer.md) for the main places of an app.

## How it is made

`PolariscopeTree<T>(…)`

- `required PolariscopeTreeController<T> controller`: The items, and which of them are open and selected.
- `required String Function(T) labelOf`: The label of an item.
- `Widget? Function(T, {required bool expanded})? iconOf`: Builds the icon of an item; null for none.
- `ValueChanged<T>? onActivate`: Called when an item with nothing inside is pressed, and with Enter on any item.
- `String? semanticLabel`: The name for a screen reader.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = PolariscopeTreeController<String>(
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
      child: PolariscopeTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
