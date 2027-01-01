# List row

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [Card](../card/) for an item with more content and actions of its own.
- [Grouped list](../grouped-list/) for rows that belong under one name.
- [Table](../table/) for comparing several facts of each item.

## Read a message

Press the message to mark it as read. Press it again to mark it as unread.

## Read beside the list

Choose a sender to read the message beside the list. With the keyboard, Tab goes to the chosen row, and Up, Down or the first letter of a name chooses another.

## Jump to a letter

Press a letter at the side, or slide a finger or the mouse along them: the list shows each letter’s names at once.

## Choose several rows

Press Edit, then draw along the circles with a finger or the mouse: each row they come to is chosen, and drawing back lets it go. A press turns one row over. On a touchscreen two fingers on the rows begin it without Edit. Done puts the circles away.

## Shared behaviour

- **Keyboard and focus.** A row is one Tab stop. A control at its end, such as a switch, is another.
- **Screen readers.** The words of the row are read together, then a control at its end with a name of its own.
- **Rows chosen by keys.** In a `RawListSelection` of ui_core the whole list is one Tab stop, at the chosen row. Up and Down choose the next row, and a typed letter a row that starts with it. With `arrowsSelect` off they only move, and Space or Enter chooses.
- **Direction and type.** What is at the start and at the end changes sides in right-to-left text. The row grows with larger text.
