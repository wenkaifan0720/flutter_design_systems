# Chat bubble in Cupertino (Flutter)

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/cupertino.md) for a list of conversations.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/cupertino.md) for events that are not messages.
- [Arriving text](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/cupertino.md) for words that are still being written.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Read a conversation

Cupertino has no chat bubble.

## Shared behaviour

- **Keyboard and focus.** Each message opens its menu from the keyboard with Shift+F10 or the Menu key; Escape closes it.
- **Screen readers.** Each message is one sentence: who sent it, the words, the time, and for your own its status, such as "You, See you at six, 6:02 PM, Read". A message that was not sent offers Try again as an action. The row under an answer says which version shows, such as "Answer 2 of 3", each time it changes.
- **Direction and type.** In right-to-left text your messages sit on the left and others' on the right. At 200% text the bubbles grow and wrap; none is wider than about four fifths of the thread.
