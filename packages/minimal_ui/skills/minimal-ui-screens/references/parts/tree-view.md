# Tree view: `MinimalTreeView`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`MinimalBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`MinimalAccordion`](accordion.md) for a single level.
- [`MinimalNavigationDrawer`](navigation-drawer.md) for the main places of an app.

## How it is made

`MinimalTreeView<T>(…)`

- `required List<T> roots`: The items at the top.
- `required List<T> Function(T) childrenOf`: The items inside an item; an empty list when there are none.
- `required String Function(T) labelOf`: The label of an item.
- `Widget? Function(BuildContext, T, bool)? iconBuilder`: The icon of an item, which can be another one while it is open; null for none.
- `List<T> initiallyExpanded = const []`: The items that are open at first.
- `T? selected`: The selected item, for an app that selects one itself.
- `ValueChanged<T>? onSelected`: Called with the item that is selected.
- `ValueChanged<T>? onActivate`: Called with an item on Enter, or when one with nothing inside is pressed.
- `String? semanticLabel`: The name for a screen reader.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class BrowseFolders extends StatelessWidget {
  const BrowseFolders({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: MinimalTreeView<String>(
        semanticLabel: 'Folders',
        roots: const ['Files'],
        childrenOf: (folder) =>
            folder == 'Files' ? const ['Notes', 'Maps'] : const [],
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
