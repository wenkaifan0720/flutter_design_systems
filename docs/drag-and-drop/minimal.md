# Drag and drop in Minimal

People drag something to another place of the page, such as a file into a folder. A mouse, a finger, the keyboard and a screen reader can all do it.

**Use it** to sort and to arrange: files into folders, tasks onto people, cards between columns. Give the same step a button or a menu too, for people who don't think of dragging.

**Use instead:**

- [Reorderable list](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/minimal.md) for one list in its own order.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/minimal.md) for cards in columns.
- [Swipe actions](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/minimal.md) for one quick step on a row, such as Delete.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Put files into folders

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

void main() => runApp(
  const MinimalApp(
    home: Center(child: PutFilesAway()),
  ),
);
```

## Drag from a list into a tree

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

void main() => runApp(
  const MinimalApp(
    home: Center(child: SortAFolder()),
  ),
);
```

## What can be dragged already

These need no widget round their items. In a `RawDragArea` their items go to all other places of the page too, and the selected ones together.

- **[Board](../board/).** Cards go to another place or another column. Your app gets one `onMove` for each card.
- **[Reorderable list](../reorderable-list/).** Rows go to another place by their handle, and by a mouse from anywhere on them with `dragWithMouse`.
- **[Tree view](../tree-view/).** Items go into a folder or between two others with `onMove`. `onAccept` takes what comes from elsewhere.

These keep to themselves:

- **[Schedule](../schedule/).** People draw an event over free time with `onCreate`. With `onMove` they drag one to another time, or its edge to make it longer.
- **[Docked panels](../docked-panels/).** Tabs go to another group, to a side of a panel or to an edge.

## Files from another app

Flutter needs a plugin for that, such as [desktop_drop](https://pub.dev/packages/desktop_drop), which works on the web, on computers and on phones. Hand its steps on to the `RawDragArea`, and your folders are marked and take the files as they take anything else.

```dart
// What the folders get: MinimalDragTarget<Dropped>(...).
class Dropped {
  List<XFile> files = const [];
}

Dropped dropped = Dropped();
Drag? drag;

@override
Widget build(BuildContext context) => DropTarget(
  onDragEntered: (at) {
    dropped = Dropped();
    drag = RawDragArea.of(context).startDrag([dropped], at.globalPosition);
  },
  onDragUpdated: (at) =>
      drag?.update(DragUpdateDetails(globalPosition: at.globalPosition)),
  onDragExited: (_) => scheduleMicrotask(() {
    drag?.cancel();
    drag = null;
  }),
  onDragDone: (at) {
    dropped.files = at.files;
    drag?.end(DragEndDetails());
    drag = null;
  },
  child: widget.child,
);
```

Two things are easy to get wrong:

- **Nobody knows the files before they are let go of**, but a drag needs its things as it begins. So give it an object of your own and put the files into it at the end.
- **`onDragExited` also comes right before `onDragDone`.** Cancel the drag a moment later, as here. Cancelled at once, no file ever arrives.

Keep a button that opens the device's own window for choosing files, as the [file upload](../file-upload/) has one. Nobody can drag a file from another app with the keyboard.

## Parameters

- `data`: What the place gets.
- `label`: Its name, on the card that goes along and for a screen reader.
- `icon`: The icon on the card that goes along; null for none.
- `onPressed`: Called when it is pressed, such as to open or to select it.
- `shape`: The shape of the highlight and the focus ring, for a `child` with rounded corners.

API: [MinimalDraggable](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalDraggable-class.html)

## Parameters of MinimalDragTarget

- `label`: Its name, which a screen reader says as something comes there.
- `onAccept`: Called once with everything that was put there.
- `onWillAccept`: Whether it takes a drag; null takes each one with data of the type `T`.
- `onOpen`: Opens a closed folder: called when something has rested on it for half a second, and for the arrow key into it.
- `shape`: The shape of the mark, for a `child` with rounded corners.

API: [MinimalDragTarget](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalDragTarget-class.html)

## Parameters of RawDragArea

- `selected`: The `RawDraggable.data` of the things that are selected.
- `useRootOverlay`: Whether what is dragged is shown in the root overlay and not in the nearest one.

API: [RawDragArea](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/RawDragArea-class.html)

## Shared behaviour

- **Mouse.** It takes a thing as it moves. Escape puts it back.
- **Touch.** Hold a thing for a moment to pick it up. A swipe scrolls the page as always. What goes along stands above the finger, so that the name of the place can be read.
- **Keyboard and focus.** Tab goes to each thing. Enter or a click presses it, for example to select it. Space picks it up, the arrow keys go from place to place, Space or Enter puts it down and Escape puts it back. Places that refuse it are passed over. Then the focus is on the next thing.
- **Screen readers.** Each thing offers Pick up. Then a swipe goes from place to place, whose name is read, and a double tap puts it down.
- **Edges and closed folders.** Near an edge the page scrolls by itself. `onOpen` opens a closed folder when something has rested on it for half a second.
- **Several at once.** A place hears once of all that were put there. So one Undo can take them all back.
- **Motion.** What nobody takes glides back. With Reduce Motion it is there at once.
- **Direction and type.** In right-to-left text Left and Right change sides.
