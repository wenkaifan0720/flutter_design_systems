# Drag and drop

People drag something to another place of the page, such as a file into a folder. A mouse, a finger, the keyboard and a screen reader can all do it.

**Use it** to sort and to arrange: files into folders, tasks onto people, cards between columns. Give the same step a button or a menu too, for people who don't think of dragging.

**Use instead:**

- [Reorderable list](../reorderable-list/) for one list in its own order.
- [Board](../board/) for cards in columns.
- [Swipe actions](../swipe-actions/) for one quick step on a row, such as Delete.

## Put files into folders

Drag a file to a folder. Or press two files to select them, then drag one: both go. With the keyboard, Tab goes to a file, Space picks it up, the arrow keys choose the folder and Enter puts it there. Undo brings the files back.

Put a `RawDragArea` round all that belongs together, one widget round each thing and one round each place. A place takes what has data of its type.

## Drag from a list into a tree

Drag a file from the list to a folder, or from one folder to another. A file that rests on a closed folder opens it. The tree and the list have dragging of their own; the `RawDragArea` round both lets things go from one to the other.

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

## Shared behaviour

- **Mouse.** It takes a thing as it moves. Escape puts it back.
- **Touch.** Hold a thing for a moment to pick it up. A swipe scrolls the page as always. What goes along stands above the finger, so that the name of the place can be read.
- **Keyboard and focus.** Tab goes to each thing. Enter or a click presses it, for example to select it. Space picks it up, the arrow keys go from place to place, Space or Enter puts it down and Escape puts it back. Places that refuse it are passed over. Then the focus is on the next thing.
- **Screen readers.** Each thing offers Pick up. Then a swipe goes from place to place, whose name is read, and a double tap puts it down.
- **Edges and closed folders.** Near an edge the page scrolls by itself. `onOpen` opens a closed folder when something has rested on it for half a second.
- **Several at once.** A place hears once of all that were put there. So one Undo can take them all back.
- **Motion.** What nobody takes glides back. With Reduce Motion it is there at once.
- **Direction and type.** In right-to-left text Left and Right change sides.
