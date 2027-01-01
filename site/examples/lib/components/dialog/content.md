# Dialog

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](../popover/) for a note about one thing on the screen.
- [Bottom sheet](../bottom-sheet/) for a short task or a few details, above all on a phone.
- [Toast or snackbar](../toast/) to say that something is done.

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

## Stop asking

Choose Delete photo, tick Don’t ask again and choose Delete. The next photo goes without a question. With a Mac’s sizes, as in a browser on a computer, the question mark in the corner opens help and the alert stays open.

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
