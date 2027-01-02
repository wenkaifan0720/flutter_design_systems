# Tree view: `MacOs9Tree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`MacOs9Breadcrumbs`](breadcrumbs.md) for the way back from one page.
- [`MacOs9Accordion`](accordion.md) for a single level.
- [`MacOs9NavigationDrawer`](navigation-drawer.md) for the main places of an app.

## How it is made

`MacOs9Tree<T>(…)`

- `required MacOs9TreeController<T> controller`: The items, and which of them are open and chosen.
- `required String Function(T) labelOf`: The text of an item.
- `ValueChanged<T>? onSelected`: Called with the item that was chosen last, also when it is pressed once more.
- `ValueChanged<T>? onActivate`: Called for an item without others in it, with a double click or Enter.
- `Widget? Function(T)? iconOf`: An icon before the text of an item, 16 pixels wide and high; null for none.
- `bool hasFrame = true`: Whether there is a line round it.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = MacOs9TreeController<String>(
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
      child: MacOs9Tree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
