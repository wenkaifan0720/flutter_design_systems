# Tree view: `FrostedTreeView`

A tree lets readers explore a hierarchy without leaving the current view. Use short, distinct names so a reader can follow the path back to a parent.

## How it is made

`FrostedTreeView<T>(…)`

- `required RawTreeController<T> controller`: Holds the tree, its expanded branches and its selection.
- `required String Function(T) labelOf`: Returns a readable name for an item.
- `Widget? Function(T)? leadingOf`: Supplies the leading icon or widget for a tree node.
- `ValueChanged<T>? onActivate`: Runs when the reader opens a row or node.
- `String? semanticLabel`: The label exposed to a screen reader.

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});
  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = RawTreeController<String>(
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
      child: FrostedTreeView<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
