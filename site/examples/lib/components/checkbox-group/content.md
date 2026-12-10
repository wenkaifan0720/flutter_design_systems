# Checkbox group

A checkbox group asks one question with several independent answers. Its legend names the question for every box, its help says what to choose, and its error explains what to fix for the set. Use a radio group when only one answer applies.

## Choose alerts

Orders starts checked. Check All alerts to check every box, then clear it to clear them all; while only some boxes are checked it shows a mixed state. Clear every box and the group asks you to choose at least one.

## Shared behaviour

- **Keyboard and focus.** Each box is its own Tab stop, the select-all box first; Space checks or clears the focused box. Arrow keys do not move between boxes.
- **Screen readers.** The group reads its legend, then its help or error, and is marked invalid while the error shows. Each box reads its label and checked state; the select-all box reads mixed while only some boxes are checked.
- **Direction and type.** Boxes sit at the start of their labels and move to the right in right-to-left text. At 200% text long labels wrap beside their box.
