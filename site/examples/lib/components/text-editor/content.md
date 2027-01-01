# Text editor

A text editor lets people write text with headings, lists and links.

**Use it** for notes, descriptions and articles that others read.

**Use instead:**

- [Text area](../text-area/) for text without formats.
- [Mentions](../mentions/) for a comment that only names people.

## Write a note

Press / for a heading or a list, and @ to name someone. At the start of a line, a hyphen and a space begin a list, and # and a space a heading. Select some text and press Link, or Ctrl+K (Command+K on a Mac).

The editor is [flutter_quill](https://pub.dev/packages/flutter_quill), a package by others, in the colours and type of the design system. Add it to your app and copy the code: it is yours to change.

## Save the note

```dart
final json = jsonEncode(note.document.toDelta().toJson());
final document = Document.fromJson(jsonDecode(json) as List<Object?>);
```

## Shared behaviour

- **Keyboard and focus.** The buttons are one Tab stop, and the text is the next. In the text Tab writes a tab or indents a list. Escape, then Tab goes on to the next control.
- **Mentions.** A name is one piece: one Backspace deletes it.
- **On a phone.** The buttons are below the text. Where the note fills the screen, they are right above the keyboard. The last one hides the keyboard.
- **Screen readers.** They read the note, but don't say which lines are headings. flutter_quill doesn't tell them yet.
- **Japanese on a Mac.** Phrases can come twice, which is [a known fault of flutter_quill](https://github.com/singerdmx/flutter-quill/issues/2178).
- **Direction and type.** The note begins at the reading start, and grows with larger text.
