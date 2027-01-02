# Text editor in Material 3 Expressive

A text editor lets people write text with headings, lists and links.

**Use it** for notes, descriptions and articles that others read.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/material_expressive.md) for text without formats.
- [Mentions](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/material_expressive.md) for a comment that only names people.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Write a note

Not in Material 3 Expressive: only Minimal has an example so far. A text area takes text without formats.

## Shared behaviour

- **Keyboard and focus.** The buttons are one Tab stop, and the text is the next. In the text Tab writes a tab or indents a list. Escape, then Tab goes on to the next control.
- **Mentions.** A name is one piece: one Backspace deletes it.
- **On a phone.** The buttons are below the text. Where the note fills the screen, they are right above the keyboard. The last one hides the keyboard.
- **Screen readers.** They read the note, but don't say which lines are headings. flutter_quill doesn't tell them yet.
- **Japanese on a Mac.** Phrases can come twice, which is [a known fault of flutter_quill](https://github.com/singerdmx/flutter-quill/issues/2178).
- **Direction and type.** The note begins at the reading start, and grows with larger text.
