# Drag and drop: `MinimalDraggable`

People drag something to another place of the page, such as a file into a folder. A mouse, a finger, the keyboard and a screen reader can all do it.

**Use it** to sort and to arrange: files into folders, tasks onto people, cards between columns. Give the same step a button or a menu too, for people who don't think of dragging.

**Use instead:**

- [`MinimalReorderableListView`](reorderable-list.md) for one list in its own order.
- [`MinimalBoard`](board.md) for cards in columns.
- [`MinimalSwipeActions`](swipe-actions.md) for one quick step on a row, such as Delete.

## How it is made

`MinimalDraggable<T>(…)`

- `required T data`: What the place gets.
- `required String label`: Its name, on the card that goes along and for a screen reader.
- `Widget? icon`: The icon on the card that goes along; null for none.
- `VoidCallback? onPressed`: Called when it is pressed, such as to open or to select it.
- `OutlinedBorder? shape`: The shape of the highlight and the focus ring, for a `child` with rounded corners.
- `FocusNode? focusNode`: The focus node; null creates one.
- `required Widget child`: What it looks like in its place.

## Its pieces

`MinimalDragTarget<T>(…)`: A place where a `MinimalDraggable` can be put, such as a folder or a bin.

- `required String label`: Its name, which a screen reader says as something comes there.
- `required ValueChanged<RawDrag<T>> onAccept`: Called once with everything that was put there.
- `bool Function(RawDrag<T>)? onWillAccept`: Whether it takes a drag; null takes each one with data of the type `T`.
- `VoidCallback? onOpen`: Opens a closed folder: called when something has rested on it for half a second, and for the arrow key into it.
- `OutlinedBorder? shape`: The shape of the mark, for a `child` with rounded corners.
- `required Widget child`: What it looks like.

Used with it: [`MinimalCard`](card.md), [`MinimalListTile`](list-row.md), [`MinimalReorderableListView`](reorderable-list.md), [`MinimalTreeView`](tree-view.md).

## Put files into folders

Drag a file to a folder. Or press two files to select them, then drag one: both go. With the keyboard, Tab goes to a file, Space picks it up, the arrow keys choose the folder and Enter puts it there. Undo brings the files back.

Put a `RawDragArea` round all that belongs together, one widget round each thing and one round each place. A place takes what has data of its type.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

class PutFilesAway extends StatefulWidget {
  const PutFilesAway({super.key});
  @override
  State<PutFilesAway> createState() => _PutFilesAwayState();
}

class _PutFilesAwayState extends State<PutFilesAway> {
  final folders = {'Bills': 2, 'House': 5, 'Travel': 0};
  List<String> files = ['Invoice 31.pdf', 'Invoice 32.pdf', 'Tickets.pdf'];
  Set<String> selected = {};

  void put(List<String> moved, String folder) {
    final before = files;
    setState(() {
      files = [...files]..removeWhere(moved.contains);
      selected = selected.difference({...moved});
      folders[folder] = folders[folder]! + moved.length;
    });
    showMinimalSnackBar(
      context,
      'Put in $folder',
      actionLabel: 'Undo',
      onAction: () => setState(() {
        files = before;
        folders[folder] = folders[folder]! - moved.length;
      }),
    );
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: RawDragArea(
      // Drag one of them, and all go along.
      selected: selected,
      child: SingleChildScrollView(
        child: Column(
          spacing: 16,
          children: [
            MinimalCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final MapEntry(key: folder, value: count)
                      in folders.entries)
                    MinimalDragTarget<String>(
                      label: folder,
                      onAccept: (drag) => put(drag.items, folder),
                      child: MinimalListTile(
                        icon: const Icon(LucideIcons.folder),
                        title: Text(folder),
                        meta: Text('$count'),
                      ),
                    ),
                ],
              ),
            ),
            if (files.isNotEmpty)
              MinimalCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final file in files)
                      MinimalDraggable<String>(
                        data: file,
                        label: file,
                        icon: const Icon(LucideIcons.file),
                        onPressed: () => setState(() {
                          selected = selected.contains(file)
                              ? selected.difference({file})
                              : {...selected, file};
                        }),
                        child: MinimalListTile(
                          icon: const Icon(LucideIcons.file),
                          title: Text(file),
                          selected: selected.contains(file),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
```

## Drag from a list into a tree

Drag a file from the list to a folder, or from one folder to another. A file that rests on a closed folder opens it. The tree and the list have dragging of their own; the `RawDragArea` round both lets things go from one to the other.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

class SortAFolder extends StatefulWidget {
  const SortAFolder({super.key});
  @override
  State<SortAFolder> createState() => _SortAFolderState();
}

class _SortAFolderState extends State<SortAFolder> {
  final folders = {
    'Bills': ['Invoice 30.pdf'],
    'House': ['Plan.png'],
    'Travel': <String>[],
  };
  final downloads = ['Invoice 31.pdf', 'Tickets.pdf', 'Garden.jpg'];

  bool isFolder(String? name) => folders.containsKey(name);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: RawDragArea(
      child: SingleChildScrollView(
        child: Column(
          spacing: 16,
          children: [
            MinimalCard(
              padding: const EdgeInsets.all(4),
              child: MinimalTreeView<String>(
                semanticLabel: 'Folders',
                roots: [...folders.keys],
                childrenOf: (name) => folders[name] ?? const [],
                labelOf: (name) => name,
                initiallyExpanded: const ['Bills'],
                iconBuilder: (context, name, open) => Icon(
                  isFolder(name) ? LucideIcons.folder : LucideIcons.file,
                ),
                // From one folder to another.
                canMove: (move) =>
                    isFolder(move.parent) && !isFolder(move.node),
                onMove: (move) => setState(() {
                  folders[move.fromParent]!.removeAt(move.fromIndex);
                  folders[move.parent]!.insert(move.index, move.node);
                }),
                // From the list below.
                onWillAccept: (name, drag) => isFolder(name),
                onAccept: (folder, drag) => setState(() {
                  downloads.removeWhere(drag.items.contains);
                  folders[folder]!.addAll(drag.items.cast());
                }),
              ),
            ),
            if (downloads.isNotEmpty)
              MinimalCard(
                padding: EdgeInsets.zero,
                child: MinimalReorderableListView<String>(
                  items: downloads,
                  labelOf: (file) => file,
                  dragWithMouse: true,
                  onReorder: (from, to) => setState(
                    () => downloads.insert(to, downloads.removeAt(from)),
                  ),
                  itemBuilder: (context, file) => Text(file),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
```
