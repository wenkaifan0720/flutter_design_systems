# Drag and drop in Material 3 Expressive

People drag something to another place of the page, such as a file into a folder. A mouse, a finger, the keyboard and a screen reader can all do it.

**Use it** to sort and to arrange: files into folders, tasks onto people, cards between columns. Give the same step a button or a menu too, for people who don't think of dragging.

**Use instead:**

- [Reorderable list](https://wenkaifan0720.github.io/flutter_design_systems/docs/reorderable-list/material_expressive.md) for one list in its own order.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/material_expressive.md) for cards in columns.
- [Swipe actions](https://wenkaifan0720.github.io/flutter_design_systems/docs/swipe-actions/material_expressive.md) for one quick step on a row, such as Delete.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Put files into folders

Not in Material 3 Expressive: only Minimal has the two widgets so far. RawDraggable and RawDragTarget of ui_core do the dragging; draw the focus, the mark and what goes along with your design system's colours.

## Shared behaviour

- **Mouse.** It takes a thing as it moves. Escape puts it back.
- **Touch.** Hold a thing for a moment to pick it up. A swipe scrolls the page as always. What goes along stands above the finger, so that the name of the place can be read.
- **Keyboard and focus.** Tab goes to each thing. Enter or a click presses it, for example to select it. Space picks it up, the arrow keys go from place to place, Space or Enter puts it down and Escape puts it back. Places that refuse it are passed over. Then the focus is on the next thing.
- **Screen readers.** Each thing offers Pick up. Then a swipe goes from place to place, whose name is read, and a double tap puts it down.
- **Edges and closed folders.** Near an edge the page scrolls by itself. `onOpen` opens a closed folder when something has rested on it for half a second.
- **Several at once.** A place hears once of all that were put there. So one Undo can take them all back.
- **Motion.** What nobody takes glides back. With Reduce Motion it is there at once.
- **Direction and type.** In right-to-left text Left and Right change sides.
