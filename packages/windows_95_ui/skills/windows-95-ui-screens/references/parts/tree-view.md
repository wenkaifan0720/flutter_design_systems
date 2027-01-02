# Tree view: `Win95Tree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`Win95Breadcrumbs`](breadcrumbs.md) for the way back from one page.
- [`Win95Accordion`](accordion.md) for a single level.
- [`Win95NavigationDrawer`](navigation-drawer.md) for the main places of an app.

## How it is made

`Win95Tree<T>(…)`

- `required Win95TreeController<T> controller`: The items, and which of them are open and chosen.
- `required String Function(T) labelOf`: The text of an item.
- `ValueChanged<T>? onSelected`: Called with an item as the user chooses it, also when it is chosen already.
- `ValueChanged<T>? onActivate`: Called for an item without items in it with a double click or Enter.
- `Widget? Function(T, {required bool expanded})? iconOf`: An icon before the text, 16 pixels wide and high; null for none.
- `bool Function(T)? isBold`: Whether an item has bold letters, such as a folder with something new; null for none.
- `int? Function(T)? countOf`: The number in brackets behind an item, such as how many are new in it; null for none.
- `bool alwaysShowsSelection = false`: Whether what is chosen stays visible, in grey, while something else has the focus, for a list that decides what stands beside it.
- `bool autofocus = false`: Whether it takes the focus when it first appears, on the chosen item: there it shows what is chosen.
- `String? semanticLabel`: The name for a screen reader.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = Win95TreeController<String>(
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
      child: Win95Tree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
